import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';

class PickedLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final String area;
  final String zipCode;

  const PickedLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.city = '',
    this.state = '',
    this.area = '',
    this.zipCode = '',
  });
}

class _PlaceSuggestion {
  final String title;
  final String subtitle;
  final String? placeId;
  final LatLng? position;

  const _PlaceSuggestion({
    required this.title,
    this.subtitle = '',
    this.placeId,
    this.position,
  });
}

/// Map based location picker. Search suggestions come from Google Places
/// Autocomplete (falling back to the device geocoder if Places is
/// unavailable); the pinned address is resolved with the device geocoder.
class LocationPickerScreen extends StatefulWidget {
  final LatLng? initialPosition;
  const LocationPickerScreen({Key? key, this.initialPosition})
      : super(key: key);

  static Future<PickedLocation?> open(BuildContext context,
      {double? latitude, double? longitude}) {
    LatLng? initial;
    if (latitude != null &&
        longitude != null &&
        !(latitude == 0 && longitude == 0)) {
      initial = LatLng(latitude, longitude);
    }
    return Navigator.push<PickedLocation>(
      context,
      MaterialPageRoute(
          builder: (_) => LocationPickerScreen(initialPosition: initial)),
    );
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const LatLng _defaultPosition = LatLng(22.719568, 75.857727);

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  GoogleMapController? _mapController;
  late LatLng _target;
  Placemark? _placemark;
  bool _resolving = false;
  bool _searching = false;
  bool _locating = false;
  int _resolveId = 0;

  Timer? _debounce;
  int _suggestId = 0;
  List<_PlaceSuggestion> _suggestions = [];
  bool _placesUnavailable = false;
  String _sessionToken = '';

  @override
  void initState() {
    super.initState();
    _target = widget.initialPosition ?? _defaultPosition;
    _sessionToken = _newSessionToken();
    if (widget.initialPosition == null) {
      _goToCurrentLocation();
    } else {
      _resolveAddress(_target);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  String _newSessionToken() {
    final random = Random();
    return List.generate(32, (_) => random.nextInt(16).toRadixString(16))
        .join();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      ++_suggestId;
      setState(() {
        _suggestions = [];
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _fetchSuggestions(query);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    final int id = ++_suggestId;
    setState(() => _searching = true);
    List<_PlaceSuggestion> results = [];
    if (!_placesUnavailable) {
      results = await _placesAutocomplete(query);
    }
    if (_placesUnavailable && results.isEmpty) {
      results = await _geocoderSuggestions(query);
    }
    if (!mounted || id != _suggestId) return;
    setState(() {
      _suggestions = results;
      _searching = false;
    });
  }

  Future<List<_PlaceSuggestion>> _placesAutocomplete(String query) async {
    try {
      final uri = Uri.https(
          'maps.googleapis.com', '/maps/api/place/autocomplete/json', {
        'input': query,
        'key': AppConstants.googleMapKey,
        'components': 'country:in',
        'sessiontoken': _sessionToken,
        'location': '${_target.latitude},${_target.longitude}',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return [];
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['status'];
      if (status == 'REQUEST_DENIED' || status == 'OVER_QUERY_LIMIT') {
        _placesUnavailable = true;
        return [];
      }
      if (status != 'OK') return [];
      return (body['predictions'] as List).map((p) {
        final formatting = p['structured_formatting'] ?? {};
        return _PlaceSuggestion(
          title: formatting['main_text'] ?? p['description'] ?? '',
          subtitle: formatting['secondary_text'] ?? '',
          placeId: p['place_id'],
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<_PlaceSuggestion>> _geocoderSuggestions(String query) async {
    try {
      final locations = await locationFromAddress(query);
      final results = <_PlaceSuggestion>[];
      for (final location in locations.take(5)) {
        final position = LatLng(location.latitude, location.longitude);
        String title = query;
        String subtitle = '';
        try {
          final marks = await placemarkFromCoordinates(
              location.latitude, location.longitude);
          if (marks.isNotEmpty) {
            final m = marks.first;
            title = [m.subLocality, m.locality, m.name].firstWhere(
                (v) => v != null && v.trim().isNotEmpty,
                orElse: () => query)!;
            subtitle = _formatAddress(m);
          }
        } catch (_) {}
        results.add(_PlaceSuggestion(
            title: title, subtitle: subtitle, position: position));
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  Future<void> _selectSuggestion(_PlaceSuggestion suggestion) async {
    _debounce?.cancel();
    ++_suggestId;
    _searchFocus.unfocus();
    _searchController.text = suggestion.subtitle.isNotEmpty
        ? '${suggestion.title}, ${suggestion.subtitle}'
        : suggestion.title;
    setState(() {
      _suggestions = [];
      _searching = suggestion.position == null;
    });

    LatLng? position = suggestion.position;
    if (position == null && suggestion.placeId != null) {
      position = await _placeDetails(suggestion.placeId!);
      _sessionToken = _newSessionToken();
    }
    if (!mounted) return;
    setState(() => _searching = false);
    if (position == null) {
      _search(_searchController.text);
    } else {
      _moveTo(position);
    }
  }

  Future<LatLng?> _placeDetails(String placeId) async {
    try {
      final uri =
          Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
        'place_id': placeId,
        'fields': 'geometry',
        'key': AppConstants.googleMapKey,
        'sessiontoken': _sessionToken,
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final location = body['result']?['geometry']?['location'];
      if (location == null) return null;
      return LatLng((location['lat'] as num).toDouble(),
          (location['lng'] as num).toDouble());
    } catch (_) {
      return null;
    }
  }

  Future<void> _resolveAddress(LatLng position) async {
    final int id = ++_resolveId;
    setState(() => _resolving = true);
    Placemark? placemark;
    try {
      final placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) placemark = placemarks.first;
    } catch (_) {}
    if (!mounted || id != _resolveId) return;
    setState(() {
      _placemark = placemark;
      _resolving = false;
    });
  }

  Future<void> _goToCurrentLocation() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showMessage('Please turn on location (GPS)');
        await Geolocator.openLocationSettings();
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _showMessage('Allow location permission from app settings');
        await Geolocator.openAppSettings();
        return;
      }
      if (permission == LocationPermission.denied) {
        _showMessage('Location permission denied');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high));
      _moveTo(LatLng(position.latitude, position.longitude));
    } catch (_) {
      _showMessage('Unable to get current location');
      _resolveAddress(_target);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _search(String query) async {
    query = query.trim();
    if (query.isEmpty) return;
    if (_suggestions.isNotEmpty) {
      _selectSuggestion(_suggestions.first);
      return;
    }
    _debounce?.cancel();
    ++_suggestId;
    FocusScope.of(context).unfocus();
    setState(() => _searching = true);
    try {
      final locations = await locationFromAddress(query);
      if (locations.isEmpty) {
        _showMessage('No location found for "$query"');
      } else {
        _moveTo(LatLng(locations.first.latitude, locations.first.longitude));
      }
    } catch (_) {
      _showMessage('No location found for "$query"');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _moveTo(LatLng position) {
    if (!mounted) return;
    _target = position;
    if (_mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(target: position, zoom: 17)));
    } else {
      _resolveAddress(position);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatAddress(Placemark p) {
    final parts = <String>[];
    for (final value in [
      p.name,
      p.street,
      p.subLocality,
      p.locality,
      p.subAdministrativeArea,
      p.administrativeArea,
      p.postalCode,
      p.country,
    ]) {
      final v = value?.trim() ?? '';
      if (v.isEmpty || parts.any((e) => e.contains(v))) continue;
      parts.add(v);
    }
    return parts.join(', ');
  }

  String get _fallbackAddress =>
      '${_target.latitude.toStringAsFixed(6)}, ${_target.longitude.toStringAsFixed(6)}';

  void _confirm() {
    final p = _placemark;
    Navigator.pop(
      context,
      PickedLocation(
        latitude: _target.latitude,
        longitude: _target.longitude,
        address: p != null ? _formatAddress(p) : _fallbackAddress,
        city: p?.locality ?? p?.subAdministrativeArea ?? '',
        state: p?.administrativeArea ?? '',
        area: (p?.subLocality?.isNotEmpty ?? false)
            ? p!.subLocality!
            : (p?.thoroughfare ?? ''),
        zipCode: p?.postalCode ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final address = _placemark != null ? _formatAddress(_placemark!) : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        backgroundColor: Theme.of(context).cardColor,
        foregroundColor: ColorResources.textPrimary(context),
        elevation: 0.5,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _target, zoom: 16),
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (controller) => _mapController = controller,
            onCameraMove: (position) => _target = position.target,
            onCameraIdle: () => _resolveAddress(_target),
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: Icon(Icons.location_on, color: primary, size: 48),
              ),
            ),
          ),
          Positioned(
            top: Dimensions.space12,
            left: Dimensions.space12,
            right: Dimensions.space12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  color: Theme.of(context).cardColor,
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    textInputAction: TextInputAction.search,
                    onChanged: _onSearchChanged,
                    onSubmitted: _search,
                    style: robotoRegular.copyWith(
                        color: ColorResources.textPrimary(context)),
                    decoration: InputDecoration(
                      hintText: 'Search area, street, city...',
                      hintStyle: robotoRegular.copyWith(
                          color: Theme.of(context).hintColor),
                      prefixIcon: Icon(Icons.search, color: primary),
                      suffixIcon: _searching
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2)),
                            )
                          : IconButton(
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: () => _search(_searchController.text),
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                if (_suggestions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: Dimensions.space8),
                    constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.4),
                    child: Material(
                      elevation: 3,
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
                      color: Theme.of(context).cardColor,
                      clipBehavior: Clip.antiAlias,
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final s = _suggestions[index];
                          return ListTile(
                            dense: true,
                            leading: Icon(Icons.location_on_outlined,
                                color: primary),
                            title: Text(
                              s.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(
                                  fontSize: 15,
                                  color: ColorResources.textPrimary(context)),
                            ),
                            subtitle: s.subtitle.isEmpty
                                ? null
                                : Text(
                                    s.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoRegular.copyWith(
                                        fontSize: 12,
                                        color: Theme.of(context).hintColor),
                                  ),
                            onTap: () => _selectSuggestion(s),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            right: Dimensions.space12,
            bottom: 170,
            child: FloatingActionButton(
              heroTag: 'location_picker_my_location',
              mini: true,
              backgroundColor: Theme.of(context).cardColor,
              onPressed: _locating ? null : _goToCurrentLocation,
              child: _locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(Icons.my_location, color: primary),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                  Dimensions.space16, Dimensions.space16, Dimensions.space20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.location_on_outlined, color: primary),
                        const SizedBox(width: Dimensions.space8),
                        Expanded(
                          child: _resolving
                              ? Text('Fetching address...',
                                  style: robotoRegular.copyWith(
                                      color: Theme.of(context).hintColor))
                              : Text(
                                  address.isNotEmpty
                                      ? address
                                      : _fallbackAddress,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: robotoRegular.copyWith(
                                      fontSize: 15,
                                      color:
                                          ColorResources.textPrimary(context)),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.space16),
                    CustomButton(
                      btnTxt: 'Confirm Location',
                      onTap: _resolving ? null : _confirm,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
