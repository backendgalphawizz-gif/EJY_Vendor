import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/MyBookingDetails.dart';
import 'package:sixvalley_vendor_app/view/screens/notification/notification_app_bar_action.dart';
import '../Service/MyBookingModel.dart';

class MyBookingPage extends StatefulWidget {
  const MyBookingPage({Key? key}) : super(key: key);

  @override
  State<MyBookingPage> createState() => _MyBookingPageState();
}

class _MyBookingPageState extends State<MyBookingPage> {
  MyBookingModel? bookingServiceList;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getBookingHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotificationCount();
    });
  }

  Future<void> _refresh() async {
    await Future.delayed(Duration(milliseconds: 10));
    return getBookingHistory();
  }

  Future<void> showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> getBookingHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? "";

    try {
      if (mounted) setState(() => isLoading = true);
      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/v3/seller/services/my_booking'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final model = MyBookingModel.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          if (mounted) {
            setState(() {
              bookingServiceList = model;
              isLoading = false;
            });
          }
          log('MyBooking loaded: ${model.data.length} booking(s)');
        } else {
          log('MyBooking unexpected response type: ${decoded.runtimeType}');
          if (mounted) setState(() => isLoading = false);
        }
      } else {
        log('MyBooking error ${response.statusCode}: ${response.reasonPhrase}');
        log('MyBooking body: ${response.body}');
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e, stack) {
      log('MyBooking exception: $e\n$stack');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<bool> acceptReject(
      {required String status,
      required String? id,
      required Data? bookingData}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? "";

    try {
      final headers = {'Authorization': 'Bearer $token'};
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://eyjtent.com/api/v3/seller/services/update_booking_status'),
      );

      request.fields.addAll({'booking_id': id ?? '', 'status': status});
      request.headers.addAll(headers);

      final response = await request.send();
      if (response.statusCode == 200) {
        log(await response.stream.bytesToString());

        Data? bData = bookingData!;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingDetailsScreen(
              bookingData: bData,
              status: int.parse(status),
            ),
          ),
        );
        await getBookingHistory();
        return true;
      } else {
        log('Error: ${response.reasonPhrase}');
        return false;
      }
    } catch (e) {
      log('Exception occurred: $e');
      return false;
    }
  }

  int get _totalServicesCount => bookingServiceList?.data.length ?? 0;

  int get _cancelledServicesCount =>
      bookingServiceList?.data
          .where((booking) => BookingStatusHelper.isCancelled(booking.status))
          .length ??
      0;

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              count.toString(),
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeOverlarge,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceStatsSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeExtraSmall,
      ),
      child: Row(
        children: [
          _buildStatCard(
            title: 'Total Services',
            count: _totalServicesCount,
            icon: Icons.medical_services_outlined,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          _buildStatCard(
            title: 'Cancelled Services',
            count: _cancelledServicesCount,
            icon: Icons.cancel_outlined,
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateContent() {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.12),
        Icon(Icons.event_busy_outlined,
            size: 72, color: Theme.of(context).hintColor.withOpacity(0.5)),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        Text(
          'No booking found',
          textAlign: TextAlign.center,
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).hintColor,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeExtraLarge),
          child: Text(
            'Your service bookings will appear here once customers book your services.',
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),
      ],
    );
  }

  Widget _statusChip(int? status) {
    final style = BookingStatusHelper.styleFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        style.label,
        style: robotoMedium.copyWith(color: style.color, fontSize: 12),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).primaryColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).hintColor)),
                Text(value,
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceImage(Data? booking) {
    final imageBase = Provider.of<SplashProvider>(context, listen: false)
        .baseUrls
        ?.productImageUrl;
    final imageUrl = Data.resolveImageUrl(
      booking?.primaryServiceImagePath,
      imageBase,
    );
    final imageSize =
        (MediaQuery.of(context).size.width * 0.22).clamp(72.0, 92.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: imageSize,
        height: imageSize,
        child: imageUrl != null
            ? CustomImage(
                image: imageUrl,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.cover,
                placeholder: Images.placeholderImage,
              )
            : Container(
                color: Theme.of(context).primaryColor.withOpacity(0.08),
                child: Icon(
                  Icons.medical_services_outlined,
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                  size: 32,
                ),
              ),
      ),
    );
  }

  Widget _buildBookingCard(Data? booking, int index) {
    final isPending = BookingStatusHelper.isPending(booking?.status);

    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingDetailsScreen(
              bookingData: bookingServiceList?.data[index],
              status: booking?.status ?? 0,
            ),
          ),
        );
        getBookingHistory();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeExtraSmall),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.05),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'Booking ID: ${booking?.displayBookingId ?? 'N/A'}',
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _statusChip(booking?.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildServiceImage(booking),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking?.displayServiceName ?? 'Service',
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 16,
                                  color: Theme.of(context).hintColor,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    booking?.patientName ?? 'Customer',
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if ((booking?.formattedSchedule ?? '')
                                .isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      booking!.formattedSchedule,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Theme.of(context).hintColor,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                children: [
                  _infoTile(Icons.phone_outlined, 'Mobile',
                      booking?.patientMobile ?? ''),
                  _infoTile(Icons.email_outlined, 'Email',
                      booking?.patientEmail ?? ''),
                  _infoTile(Icons.payments_outlined, 'Amount',
                      booking?.paidAmount?.toString() ?? ''),
                  _infoTile(Icons.location_on_outlined, 'Address',
                      booking?.googleAddress ?? ''),
                  _infoTile(Icons.history, 'Booked On',
                      booking?.formattedBookedOn ?? ''),
                ],
              ),
            ),
            if (isPending)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    Dimensions.paddingSizeDefault,
                    0,
                    Dimensions.paddingSizeDefault,
                    Dimensions.paddingSizeDefault),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          showConfirmationDialog(
                            context: context,
                            title: 'Accept Booking',
                            message:
                                'Are you sure you want to accept this booking?',
                            onConfirm: () async {
                              await acceptReject(
                                status: '1',
                                id: booking?.id.toString(),
                                bookingData: bookingServiceList?.data[index],
                              );
                            },
                          );
                        },
                        child: Text('Accept', style: robotoMedium),
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          showConfirmationDialog(
                            context: context,
                            title: 'Cancel Booking',
                            message:
                                'Are you sure you want to cancel this booking?',
                            onConfirm: () => acceptReject(
                              status: '4',
                              id: booking?.id.toString(),
                              bookingData: bookingServiceList?.data[index],
                            ),
                          );
                        },
                        child: Text('Cancel', style: robotoMedium),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
        title: 'My Service',
        isBackButtonExist: false,
        headerLogo: Images.ejyHeader,
        trailing: const NotificationAppBarAction(),
      ),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refresh,
        child: isLoading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : ListView(
                padding: const EdgeInsets.only(
                  bottom: Dimensions.paddingSizeDefault,
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  _buildServiceStatsSummary(),
                  if (bookingServiceList == null ||
                      bookingServiceList!.data.isEmpty)
                    _buildEmptyStateContent()
                  else
                    ...List.generate(
                      bookingServiceList!.data.length,
                      (index) => _buildBookingCard(
                        bookingServiceList!.data[index],
                        index,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
