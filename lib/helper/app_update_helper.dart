import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sixvalley_vendor_app/view/base/force_update_dialog.dart';

class AppUpdateHelper {
  static const String androidPackageId = 'com.ejyvendor';
  static const String iosBundleId = 'com.sixamtech.sixValley-seller';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageId';

  static bool _isDialogShowing = false;
  static bool _isChecking = false;

  static Future<void> checkForUpdate(BuildContext context) async {
    if (_isDialogShowing || _isChecking || kIsWeb) return;
    _isChecking = true;
    try {
      String? storeUrl;
      if (Platform.isAndroid) {
        if (await _isAndroidUpdateAvailable()) storeUrl = playStoreUrl;
      } else if (Platform.isIOS) {
        storeUrl = await _getIosUpdateUrl();
      }
      if (storeUrl == null || !context.mounted || _isDialogShowing) return;

      _isDialogShowing = true;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ForceUpdateDialog(storeUrl: storeUrl!),
      );
      _isDialogShowing = false;
    } catch (e) {
      debugPrint('App update check failed: $e');
    } finally {
      _isChecking = false;
    }
  }

  static Future<bool> _isAndroidUpdateAvailable() async {
    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate()
          .timeout(const Duration(seconds: 10));
      return info.updateAvailability == UpdateAvailability.updateAvailable ||
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;
    } catch (e) {
      // Throws on builds not installed from Play Store (debug / sideloaded).
      debugPrint('Play in-app update check failed: $e');
      return false;
    }
  }

  static Future<String?> _getIosUpdateUrl() async {
    try {
      final response = await Dio().get(
        'https://itunes.apple.com/lookup',
        queryParameters: {
          'bundleId': iosBundleId,
          'country': 'in',
          't': DateTime.now().millisecondsSinceEpoch,
        },
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      // iTunes responds with text/javascript, so decode the body manually.
      final data = jsonDecode(response.data as String) as Map<String, dynamic>;
      final results = data['results'] as List?;
      if (results == null || results.isEmpty) return null;

      final String? storeVersion = results.first['version'];
      final String? trackViewUrl = results.first['trackViewUrl'];
      if (storeVersion == null || trackViewUrl == null) return null;

      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return isVersionGreater(storeVersion, packageInfo.version)
          ? trackViewUrl
          : null;
    } catch (e) {
      debugPrint('App Store update check failed: $e');
      return null;
    }
  }

  static bool isVersionGreater(String storeVersion, String currentVersion) {
    final List<int> store = _parse(storeVersion);
    final List<int> current = _parse(currentVersion);
    final int length =
        store.length > current.length ? store.length : current.length;
    for (int i = 0; i < length; i++) {
      final int s = i < store.length ? store[i] : 0;
      final int c = i < current.length ? current[i] : 0;
      if (s != c) return s > c;
    }
    return false;
  }

  static List<int> _parse(String version) => version
      .split('+')
      .first
      .split('.')
      .map((part) => int.tryParse(part.trim()) ?? 0)
      .toList();
}
