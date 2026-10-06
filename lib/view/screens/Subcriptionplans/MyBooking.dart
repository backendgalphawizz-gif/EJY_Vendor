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
import 'package:sixvalley_vendor_app/view/base/app_error_state.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/info_row.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/status_chip.dart';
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
  bool _loadError = false;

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
          titlePadding: const EdgeInsets.fromLTRB(
              Dimensions.space24, Dimensions.space24, Dimensions.space24, 0),
          contentPadding: const EdgeInsets.fromLTRB(Dimensions.space24,
              Dimensions.space12, Dimensions.space24, Dimensions.space8),
          actionsPadding: const EdgeInsets.fromLTRB(Dimensions.space16, 0,
              Dimensions.space16, Dimensions.space16),
          title: Text(title,
              style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context))),
          content: Text(message,
              style: ubuntuBody.copyWith(
                  color: ColorResources.textSecondary(context))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                  foregroundColor: ColorResources.textSecondary(context)),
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
      if (mounted) {
        setState(() {
          isLoading = true;
          _loadError = false;
        });
      }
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
          if (mounted) {
            setState(() {
              isLoading = false;
              _loadError = true;
            });
          }
        }
      } else {
        log('MyBooking error ${response.statusCode}: ${response.reasonPhrase}');
        log('MyBooking body: ${response.body}');
        if (mounted) {
          setState(() {
            isLoading = false;
            _loadError = true;
          });
        }
      }
    } catch (e, stack) {
      log('MyBooking exception: $e\n$stack');
      if (mounted) {
        setState(() {
          isLoading = false;
          _loadError = true;
        });
      }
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
        padding: const EdgeInsets.all(Dimensions.space16),
        decoration: BoxDecoration(
          color: ColorResources.surface(context),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          boxShadow: ThemeShadow.card(context),
          border: Border.all(color: ColorResources.border(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: Dimensions.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      count.toString(),
                      style: ubuntuHeading.copyWith(
                        color: ColorResources.textPrimary(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ubuntuCaption.copyWith(
                      color: ColorResources.textSecondary(context),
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

  Widget _buildServiceStatsSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.space16,
        Dimensions.space16,
        Dimensions.space16,
        Dimensions.space8,
      ),
      child: Row(
        children: [
          _buildStatCard(
            title: 'Total Services',
            count: _totalServicesCount,
            icon: Icons.medical_services_outlined,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: Dimensions.space12),
          _buildStatCard(
            title: 'Cancelled Services',
            count: _cancelledServicesCount,
            icon: Icons.cancel_outlined,
            color: ColorResources.danger,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateContent() {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.06),
      child: const NoDataScreen(
        message: 'No booking found',
        icon: Icons.event_busy_outlined,
        subtitle:
            'Your service bookings will appear here once customers book your services.',
      ),
    );
  }

  Widget _buildErrorStateContent() {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.06),
      child: AppErrorState(
        title: 'Unable to load bookings',
        message: 'Please check your connection and try again.',
        onRetry: getBookingHistory,
      ),
    );
  }

  Widget _statusChip(int? status) {
    return StatusChip.booking(status);
  }

  Widget _infoTile(IconData icon, String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return InfoRow(icon: icon, label: label, value: value);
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

    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.space16, vertical: Dimensions.space8 - 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: ThemeShadow.card(context),
      ),
      child: Material(
        color: ColorResources.surface(context),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          side: BorderSide(color: ColorResources.border(context)),
        ),
        child: InkWell(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.space16),
              decoration: BoxDecoration(
                color: ColorResources.primaryTint(context).withOpacity(.5),
                border: Border(
                    bottom: BorderSide(color: ColorResources.border(context))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.confirmation_number_outlined,
                          size: 16, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Booking ID: ${booking?.displayBookingId ?? 'N/A'}',
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall + 1,
                            color: Theme.of(context).primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: Dimensions.space8),
                      _statusChip(booking?.status),
                    ],
                  ),
                  const SizedBox(height: Dimensions.space12),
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
                              style: ubuntuTitle.copyWith(
                                color: ColorResources.textPrimary(context),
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
                                  color: ColorResources.textSecondary(context),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    booking?.patientName ?? 'Customer',
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: ColorResources.textPrimary(context),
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
                                        color: ColorResources.textSecondary(context),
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
              padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                  Dimensions.space12, Dimensions.space16, Dimensions.space8),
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
                    Dimensions.space16,
                    Dimensions.space4,
                    Dimensions.space16,
                    Dimensions.space16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorResources.danger,
                          side: BorderSide(
                              color: ColorResources.danger.withOpacity(.6)),
                          minimumSize:
                              const Size.fromHeight(Dimensions.buttonHeightSmall + 4),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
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
                        label: Text('Cancel', style: robotoMedium),
                      ),
                    ),
                    const SizedBox(width: Dimensions.space12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize:
                              const Size.fromHeight(Dimensions.buttonHeightSmall + 4),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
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
                        label: Text('Accept', style: robotoMedium),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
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
                  AppLoading(message: 'Loading bookings...'),
                ],
              )
            : ListView(
                padding: const EdgeInsets.only(
                  bottom: Dimensions.space24,
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  _buildServiceStatsSummary(),
                  if (bookingServiceList == null && _loadError)
                    _buildErrorStateContent()
                  else if (bookingServiceList == null ||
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
