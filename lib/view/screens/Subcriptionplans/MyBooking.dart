import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/helper/booking_payment_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_refresh_notifier.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_update_helper.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/view/base/booking_payment_info_section.dart';
import 'package:sixvalley_vendor_app/view/base/insufficient_wallet_bottom_sheet.dart';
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

class _BookingStatusTab {
  const _BookingStatusTab(this.label, this.statusCode);

  final String label;
  final int? statusCode;
}

class _MyBookingPageState extends State<MyBookingPage>
    with WidgetsBindingObserver {
  static const List<_BookingStatusTab> _statusTabs = [
    _BookingStatusTab('All', null),
    _BookingStatusTab('Pending', BookingStatusHelper.pending),
    _BookingStatusTab('Confirmed', BookingStatusHelper.confirmed),
    _BookingStatusTab('On The Way', BookingStatusHelper.onTheWay),
    _BookingStatusTab('Started', BookingStatusHelper.started),
    _BookingStatusTab('Completed', BookingStatusHelper.completed),
    _BookingStatusTab('Cancelled', BookingStatusHelper.cancelled),
  ];

  MyBookingModel? bookingServiceList;
  bool isLoading = true;
  bool _loadError = false;
  int _selectedTabIndex = 0;
  StreamSubscription<void>? _bookingRefreshSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getBookingHistory();
    _bookingRefreshSub = BookingRefreshNotifier.stream.listen((_) {
      if (!mounted) return;
      getBookingHistory(silent: bookingServiceList != null);
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotificationCount();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotificationCount();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      getBookingHistory(silent: bookingServiceList != null);
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotificationCount();
    }
  }

  @override
  void dispose() {
    _bookingRefreshSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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

  Future<void> getBookingHistory({bool silent = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? "";

    try {
      if (mounted) {
        setState(() {
          if (!silent) isLoading = true;
          _loadError = false;
        });
      }
      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final query = <String, String>{
        'limit': '100',
        'offset': '1',
      };
      final statusFilter = _statusTabs[_selectedTabIndex].statusCode;
      if (statusFilter != null) {
        query['status'] = statusFilter.toString();
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/v3/seller/services/my_booking')
            .replace(queryParameters: query),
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

  Future<bool> _updateBookingFromList({
    required int status,
    required Data bookingData,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? '';
    final bookingId = bookingData.id;
    if (bookingId == null) return false;

    try {
      final result = await BookingStatusUpdateHelper.update(
        token: token,
        bookingId: bookingId,
        status: status,
        current: bookingData,
      );
      if (!mounted) return false;

      if (result.tooEarly) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              status == BookingStatusHelper.started
                  ? 'Too early to start'
                  : 'Too early',
            ),
            content: Text(result.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        await getBookingHistory();
        return false;
      }

      if (result.insufficientWallet && result.walletInfo != null) {
        await InsufficientWalletBottomSheet.show(
          context,
          message: result.message,
          info: result.walletInfo!,
          onFunded: () async {
            if (!mounted) return;
            await Provider.of<ProfileProvider>(context, listen: false)
                .getSellerInfo();
            if (!mounted) return;
            // The vendor already confirmed this action; finish it now.
            await _updateBookingFromList(
                status: status, bookingData: bookingData);
          },
        );
        return false;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );

      if (result.success) {
        if (status == BookingStatusHelper.completed) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getSellerInfo();
        }
        await getBookingHistory();
        return true;
      }
      return false;
    } catch (e) {
      log('Exception occurred: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to update booking: $e')),
        );
      }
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

  Widget _statusChip(Data? booking) {
    return StatusChip.booking(
      booking?.status,
      statusLabel: booking?.statusLabel,
    );
  }

  Widget _buildStatusTabs() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.space16),
        itemCount: _statusTabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: Dimensions.space8),
        itemBuilder: (context, index) {
          final selected = index == _selectedTabIndex;
          return FilterChip(
            label: Text(_statusTabs[index].label),
            selected: selected,
            onSelected: (_) {
              if (_selectedTabIndex == index) return;
              setState(() => _selectedTabIndex = index);
              getBookingHistory();
            },
            selectedColor: Theme.of(context).primaryColor.withOpacity(0.15),
            checkmarkColor: Theme.of(context).primaryColor,
            labelStyle: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: selected
                  ? Theme.of(context).primaryColor
                  : ColorResources.textSecondary(context),
            ),
          );
        },
      ),
    );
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
    final next = booking?.nextStatuses ?? const <int>[];
    final canAccept = next.contains(BookingStatusHelper.confirmed);
    final canReject = next.contains(BookingStatusHelper.cancelled);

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
              bookingData: booking,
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
                      _statusChip(booking),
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
                            if ((booking?.relativeScheduleLabel ?? '')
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
                                      booking!.relativeScheduleLabel,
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
                            if (booking?.startsInLabel != null) ...[
                              const SizedBox(height: 8),
                              StatusChip(
                                label: booking!.startsInLabel!,
                                color: ColorResources.info,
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
                      booking == null
                          ? ''
                          : BookingPaymentHelper.rupee(
                              BookingPaymentHelper.totalAmount(booking))),
                  _infoTile(Icons.location_on_outlined, 'Address',
                      booking?.googleAddress ?? ''),
                  _infoTile(Icons.history, 'Booked On',
                      booking?.formattedBookedOn ?? ''),
                  if (booking != null)
                    BookingPaymentInfoSection(booking: booking, compact: true),
                  if (booking != null &&
                      BookingPaymentHelper.isCash(booking) &&
                      canAccept)
                    Padding(
                      padding: const EdgeInsets.only(top: Dimensions.space8),
                      child: Text(
                        BookingPaymentHelper.cashAcceptNote,
                        style: ubuntuCaption.copyWith(
                          color: ColorResources.textSecondary(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (canAccept || canReject)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    Dimensions.space16,
                    Dimensions.space4,
                    Dimensions.space16,
                    Dimensions.space16),
                child: Row(
                  children: [
                    if (canReject)
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ColorResources.danger,
                            side: BorderSide(
                                color: ColorResources.danger.withOpacity(.6)),
                            minimumSize: const Size.fromHeight(
                                Dimensions.buttonHeightSmall + 4),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            showConfirmationDialog(
                              context: context,
                              title: BookingStatusHelper.confirmTitleFor(
                                BookingStatusHelper.cancelled,
                                currentStatus: booking?.status ?? 0,
                              ),
                              message: BookingStatusHelper.confirmMessageFor(
                                BookingStatusHelper.cancelled,
                              ),
                              onConfirm: () {
                                if (booking == null) return;
                                _updateBookingFromList(
                                  status: BookingStatusHelper.cancelled,
                                  bookingData: booking,
                                );
                              },
                            );
                          },
                          label: Text(
                            BookingStatusHelper.actionLabelFor(
                              BookingStatusHelper.cancelled,
                              currentStatus: booking?.status ?? 0,
                            ),
                            style: robotoMedium,
                          ),
                        ),
                      ),
                    if (canAccept && canReject)
                      const SizedBox(width: Dimensions.space12),
                    if (canAccept)
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                                Dimensions.buttonHeightSmall + 4),
                          ),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          onPressed: () {
                            showConfirmationDialog(
                              context: context,
                              title: BookingStatusHelper.confirmTitleFor(
                                BookingStatusHelper.confirmed,
                                currentStatus: booking?.status ?? 0,
                              ),
                              message: BookingStatusHelper.confirmMessageFor(
                                BookingStatusHelper.confirmed,
                              ),
                              onConfirm: () {
                                if (booking == null) return;
                                _updateBookingFromList(
                                  status: BookingStatusHelper.confirmed,
                                  bookingData: booking,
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
            : CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: Dimensions.space24),
                    sliver: SliverList(
                      delegate: (() {
                        final hasError =
                            bookingServiceList == null && _loadError;
                        final isEmpty = bookingServiceList == null ||
                            bookingServiceList!.data.isEmpty;
                        final bookingCount =
                            (!hasError && !isEmpty)
                                ? bookingServiceList!.data.length
                                : 0;
                        final extraCount = (hasError || isEmpty) ? 1 : 0;
                        return SliverChildBuilderDelegate(
                          (context, index) {
                            if (index == 0) return _buildServiceStatsSummary();
                            if (index == 1) {
                              return const SizedBox(height: Dimensions.space8);
                            }
                            if (index == 2) return _buildStatusTabs();
                            if (index == 3) {
                              return const SizedBox(height: Dimensions.space8);
                            }
                            if (hasError) return _buildErrorStateContent();
                            if (isEmpty) return _buildEmptyStateContent();
                            final bookingIndex = index - 4;
                            return _buildBookingCard(
                              bookingServiceList!.data[bookingIndex],
                              bookingIndex,
                            );
                          },
                          childCount: 4 + bookingCount + extraCount,
                        );
                      })(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
