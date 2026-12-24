import 'dart:async';
import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/helper/booking_fetch_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_payment_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_update_helper.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/view/base/booking_payment_info_section.dart';
import 'package:sixvalley_vendor_app/view/base/booking_status_timeline.dart';
import 'package:sixvalley_vendor_app/view/base/insufficient_wallet_bottom_sheet.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/info_row.dart';
import 'package:sixvalley_vendor_app/view/base/status_chip.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_order_summary_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/widget.dart';
import '../../../provider/splash_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../Service/RescheduleModel.dart';

class BookingDetailsScreen extends StatefulWidget {
  final Data? bookingData;

  const BookingDetailsScreen({Key? key, required this.bookingData})
      : super(key: key);

  @override
  _BookingDetailsScreenState createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _isLoading = false;
  Data? _booking;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _booking = widget.bookingData;
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _refreshBooking();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshBooking() async {
    final id = _booking?.id?.toString() ?? _booking?.bookingId;
    if (id == null || id.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? '';
      final fresh = await BookingFetchHelper.findById(
        token: token,
        bookingId: id,
      );
      if (!mounted || fresh == null) return;
      setState(() => _booking = fresh);
    } catch (_) {}
  }

  int get _effectiveStatus =>
      BookingStatusHelper.normalizeCode(_booking?.status);

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    try {
      return DateFormat('dd/MM/yy hh:mm a').format(dateTime.toLocal());
    } catch (_) {
      return 'N/A';
    }
  }

  List<String> _resolveServiceImageUrls() {
    final imageBase = Provider.of<SplashProvider>(context, listen: false)
        .baseUrls
        ?.productImageUrl;
    return _booking?.resolvedServiceImageUrls(imageBase) ?? [];
  }

  Widget _statusChip() {
    return StatusChip.booking(
      _booking?.status,
      statusLabel: _booking?.statusLabel,
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: ColorResources.surface(context),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      boxShadow: ThemeShadow.card(context),
      border: Border.all(color: ColorResources.border(context)),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Dimensions.space16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                Dimensions.space16, Dimensions.space16, Dimensions.space16, 0),
            child: _sectionTitle(title, icon),
          ),
          Padding(
            padding: const EdgeInsets.all(Dimensions.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: ColorResources.primaryTint(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
          ),
          child: Icon(icon, size: 16, color: Theme.of(context).primaryColor),
        ),
        const SizedBox(width: Dimensions.space8),
        Expanded(
          child: Text(
            title,
            style: ubuntuTitle.copyWith(
                fontSize: 15, color: ColorResources.textPrimary(context)),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return const SizedBox.shrink();
    return InfoRow(icon: icon, label: label, value: text, maxLines: 6);
  }

  String _formatPaymentMethod(String? method) {
    if (method == null || method.trim().isEmpty) return 'N/A';
    return method
        .trim()
        .replaceAll('_', ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  Widget _buildOrderSummarySection(Data? booking) {
    final summary = booking?.orderSummary;
    if (summary == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceOrderSummaryWidget(summary: summary),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.space12,
            vertical: Dimensions.space12,
          ),
          decoration: BoxDecoration(
            color: ColorResources.surfaceVariant(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: ColorResources.border(context)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: ColorResources.primaryTint(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                ),
                child: Icon(
                  Icons.payment,
                  size: 18,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(width: Dimensions.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Method',
                      style: ubuntuCaption.copyWith(
                        color: ColorResources.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatPaymentMethod(booking?.paymentMethod),
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: ColorResources.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (booking?.isPaid == 1)
                const StatusChip(
                  label: 'Paid',
                  color: ColorResources.success,
                  icon: Icons.check_circle_rounded,
                ),
            ],
          ),
        ),
        if (booking?.adminCommission != null)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: _infoRow(
              Icons.percent_outlined,
              'Commission',
              BookingPaymentHelper.rupee(booking!.adminCommission!),
            ),
          ),
        if (booking?.transactionId != null &&
            booking!.transactionId!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: _infoRow(Icons.tag, 'Transaction ID', booking.transactionId),
          ),
        if (booking != null) BookingPaymentInfoSection(booking: booking),
      ],
    );
  }

  Widget _buildUnifiedBookingCard(Data? booking) {
    return Container(
      width: double.infinity,
      decoration: _cardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.space16),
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
                      fontSize: Dimensions.fontSizeDefault,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: Dimensions.space8),
                _statusChip(),
              ],
            ),
            const SizedBox(height: Dimensions.space12),
            Text(
              booking?.displayServiceName ?? 'Service',
              style: ubuntuHeading.copyWith(
                color: ColorResources.textPrimary(context),
              ),
            ),
            _divider(),
            _sectionTitle(
                'Customer & Booking Details', Icons.person_outline_rounded),
            const SizedBox(height: Dimensions.space8),
            _infoRow(
                Icons.person_outline, 'Customer Name', booking?.patientName),
            _infoRow(Icons.phone_outlined, 'Mobile', booking?.patientMobile),
            _infoRow(Icons.email_outlined, 'Email', booking?.patientEmail),
            if (booking?.alternateMobile != null &&
                booking!.alternateMobile!.trim().isNotEmpty)
              _infoRow(
                Icons.phone_android_outlined,
                'Alternate Mobile',
                booking.alternateMobile,
              ),
            if (booking?.patientAge != null)
              _infoRow(
                  Icons.cake_outlined, 'Age', booking?.patientAge.toString()),
            if (booking?.patientGender != null)
              _infoRow(Icons.wc_outlined, 'Gender',
                  booking?.patientGender.toString()),
            _infoRow(
                Icons.location_on_outlined, 'Address', booking?.googleAddress),
            _infoRow(Icons.location_city_outlined, 'City', booking?.city),
            _infoRow(Icons.map_outlined, 'State', booking?.state),
            if (booking?.pincode != null)
              _infoRow(
                  Icons.pin_outlined, 'Pincode', booking?.pincode.toString()),
            if (booking?.landmark != null &&
                booking!.landmark.toString().trim().isNotEmpty)
              _infoRow(
                Icons.signpost_outlined,
                'Landmark',
                booking.landmark.toString(),
              ),
            _divider(),
            _sectionTitle('Schedule', Icons.event_outlined),
            const SizedBox(height: Dimensions.space8),
            _infoRow(Icons.access_time, 'Booking Time',
                booking?.relativeScheduleLabel),
            if (booking?.startsInLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: Dimensions.space8),
                child: StatusChip(
                  label: booking!.startsInLabel!,
                  color: ColorResources.info,
                ),
              ),
            // _infoRow(Icons.schedule, 'Time Slot', booking?.formattedTimeSlot),
            // _infoRow(
            //   Icons.event,
            //   'Booking Date',
            //   booking?.bookingDatetime != null
            //       ? DateFormat('dd/MM/yy')
            //           .format(booking!.bookingDatetime!.toLocal())
            //       : null,
            // ),
            // _infoRow(Icons.history, 'Booked On', booking?.formattedBookedOn),
            if (booking?.complaint != null &&
                booking!.complaint!.trim().isNotEmpty) ...[
              _divider(),
              _sectionTitle('Complaint / Notes', Icons.notes_rounded),
              const SizedBox(height: Dimensions.space12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Dimensions.space12),
                decoration: BoxDecoration(
                  color: ColorResources.surfaceVariant(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                ),
                child: Text(
                  booking.complaint!,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    height: 1.5,
                    color: ColorResources.textPrimary(context),
                  ),
                ),
              ),
            ],
            _divider(),
            _buildOrderSummarySection(booking),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.space16),
      child: Divider(color: ColorResources.border(context), height: 1),
    );
  }

  Widget _buildImageCarousel(List<String> imageUrls) {
    if (imageUrls.isEmpty) {
      return Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorResources.primaryTint(context),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 48,
              color: Theme.of(context).primaryColor.withOpacity(0.5),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: Dimensions.space16),
              child: Text(
                _booking?.displayServiceName ?? 'Service Booking',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(
                  color: ColorResources.textSecondary(context),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 200,
          autoPlay: imageUrls.length > 1,
          enlargeCenterPage: true,
          viewportFraction: 1,
        ),
        items: imageUrls.map((url) {
          return CustomImage(
            image: url,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            placeholder: Images.placeholderImage,
          );
        }).toList(),
      ),
    );
  }

  Future<void> _showConfirmDialog({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(
            Dimensions.space24, Dimensions.space24, Dimensions.space24, 0),
        contentPadding: const EdgeInsets.fromLTRB(Dimensions.space24,
            Dimensions.space12, Dimensions.space24, Dimensions.space8),
        actionsPadding: const EdgeInsets.fromLTRB(
            Dimensions.space16, 0, Dimensions.space16, Dimensions.space16),
        title: Text(title,
            style: ubuntuTitle.copyWith(
                color: ColorResources.textPrimary(context))),
        content: Text(message,
            style: ubuntuBody.copyWith(
                color: ColorResources.textSecondary(context))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
                foregroundColor: ColorResources.textSecondary(context)),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required int statusCode,
    required bool isPrimary,
    required VoidCallback onTap,
    LockedBookingStatus? lock,
  }) {
    const Size buttonSize = Size.fromHeight(Dimensions.buttonHeight);
    final label = BookingStatusHelper.actionLabelFor(
      statusCode,
      currentStatus: _effectiveStatus,
    );
    final isCancel = statusCode == BookingStatusHelper.cancelled;
    final locked = lock != null;
    final caption = lock?.availableAtDisplay;
    void onLockedTap() {
      final text = lock?.message ??
          (caption == null
              ? 'This action is not available yet.'
              : 'Available from $caption');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }

    Widget button;
    if (isPrimary && !isCancel) {
      button = SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: buttonSize,
            backgroundColor: locked ? ColorResources.hintTextColor : null,
            foregroundColor: locked ? Colors.white : null,
          ),
          onPressed: locked ? onLockedTap : onTap,
          child: Text(label, style: robotoMedium),
        ),
      );
    } else {
      button = SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: buttonSize,
            foregroundColor: locked
                ? ColorResources.hintTextColor
                : (isCancel
                    ? ColorResources.danger
                    : Theme.of(context).primaryColor),
            side: BorderSide(
              color: locked
                  ? ColorResources.hintTextColor
                  : (isCancel
                      ? ColorResources.danger.withOpacity(.6)
                      : ColorResources.border(context)),
            ),
          ),
          onPressed: locked ? onLockedTap : onTap,
          child: Text(label, style: robotoMedium),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        button,
        if (locked && caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Available from $caption',
              textAlign: TextAlign.center,
              style: ubuntuCaption.copyWith(
                color: ColorResources.textSecondary(context),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final BoxDecoration barDecoration = BoxDecoration(
      color: ColorResources.surface(context),
      border: Border(top: BorderSide(color: ColorResources.border(context))),
    );
    final next = BookingStatusHelper.actionableStatuses(
      _booking?.nextStatuses ?? const <int>[],
      _effectiveStatus,
    );

    if (_isLoading) {
      return Container(
        decoration: barDecoration,
        padding: const EdgeInsets.all(Dimensions.space16),
        child: const SafeArea(
          top: false,
          child: AppLoading(padding: EdgeInsets.all(Dimensions.space8)),
        ),
      );
    }

    if (next.isEmpty) return const SizedBox.shrink();

    final primary = BookingStatusHelper.primaryNextStatus(next);
    final ordered =
        BookingStatusHelper.sortActionsForDisplay(next, _effectiveStatus);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.space16,
        Dimensions.space12,
        Dimensions.space16,
        Dimensions.space12,
      ),
      decoration: barDecoration,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_booking != null &&
                BookingPaymentHelper.isCash(_booking!) &&
                next.contains(BookingStatusHelper.confirmed))
              Padding(
                padding: const EdgeInsets.only(bottom: Dimensions.space8),
                child: Text(
                  BookingPaymentHelper.cashAcceptNote,
                  style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context),
                  ),
                ),
              ),
            for (final code in ordered) ...[
              _actionButton(
                statusCode: code,
                isPrimary: code == primary,
                lock: _booking?.lockFor(code),
                onTap: () => _showConfirmDialog(
                  title: BookingStatusHelper.confirmTitleFor(
                    code,
                    currentStatus: _effectiveStatus,
                  ),
                  message:
                      code == BookingStatusHelper.completed && _booking != null
                          ? BookingPaymentHelper.completeConfirm(_booking!)
                          : BookingStatusHelper.confirmMessageFor(code),
                  onConfirm: () => _updateBookingStatus(status: code),
                ),
              ),
              if (code != ordered.last)
                const SizedBox(height: Dimensions.space8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimelineSection() {
    if (_booking == null) return const SizedBox.shrink();
    return _sectionCard(
      title: 'Service Progress',
      icon: Icons.timeline_rounded,
      children: [
        BookingStatusTimeline(booking: _booking!),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = _booking;

    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
        title: 'Booking Details',
        isBackButtonExist: true,
      ),
      bottomNavigationBar: _buildActionButtons(),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refreshBooking,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Dimensions.space16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageCarousel(_resolveServiceImageUrls()),
                  const SizedBox(height: Dimensions.space16),
                  _buildUnifiedBookingCard(booking),
                  const SizedBox(height: Dimensions.space8),
                  _buildStatusTimelineSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  DateTime? selectedDate;
  List<String> timeSlots = [];
  String? selectedTimeSlot;
  bool isLoading = false;

  Future<RescheduleModel?> fetchTimeSlots(DateTime date) async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? "";
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/get_timeslots',
        ),
      );
      request.fields.addAll({
        'service_id': _booking!.serviceId.toString(),
        'date': formattedDate,
      });

      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        print(result);
        final rescheduleModel = RescheduleModel.fromJson(json.decode(result));

        showDialog(
          context: context,
          builder: (context) {
            return timeSlotListPopup(rescheduleModel);
          },
        );
        setState(() {
          isLoading = false;
        });
        print("Success: ${rescheduleModel.toString()}");
        return rescheduleModel;
      } else {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Something went wrong')));
        }
        return null;
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $error')));
      }
      return null;
    }
  }

  void showDatePickerPopup() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
        selectedTimeSlot = null;
        timeSlots = [];
      });

      await fetchTimeSlots(pickedDate);
    }
  }

  Widget timeSlotListPopup(RescheduleModel? rescheduleModel) {
    return rescheduleModel == null
        ? SimpleDialog(
            children: [
              Center(
                child: text('No Time Slot Available'),
              ),
            ],
          )
        : SimpleDialog(
            children: [
              Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: text(
                    'Please Select Time Slot',
                    textColor: ColorResources.textPrimary(context),
                    fontSize: 18.0,
                  )),
              Divider(
                color: ColorResources.border(context),
              ),
              _isLoading == true
                  ? CircularProgressIndicator()
                  : Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      width: MediaQuery.of(context).size.width * 0.6,
                      decoration: BoxDecoration(
                          color: ColorResources.surface(context),
                          borderRadius: BorderRadius.circular(15)),
                      child: ListView.builder(
                        itemCount: rescheduleModel!.data.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              _rescheduleBooking(
                                bookingdate: selectedDate ?? DateTime.now(),
                                id: _booking!.id.toString(),
                                slotid: rescheduleModel.data[index].slotId
                                    .toString(),
                              );
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: ColorResources.primaryTint(context),
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusMedium),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  text('From:',
                                      textColor:
                                          ColorResources.textPrimary(context)),
                                  text(
                                      rescheduleModel!.data[index].fromTime ??
                                          '',
                                      textColor:
                                          ColorResources.textPrimary(context)),
                                  SizedBox(
                                    width: 20,
                                  ),
                                  text('To:',
                                      textColor:
                                          ColorResources.textPrimary(context)),
                                  text(
                                      rescheduleModel!.data[index].toTime ?? '',
                                      textColor:
                                          ColorResources.textPrimary(context))
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
            ],
          );
  }

  Future<void> _rescheduleBooking({
    required DateTime bookingdate,
    required String slotid,
    required String id,
  }) async {
    setState(() => _isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";
      final formattedDate = DateFormat('yyyy-MM-dd').format(bookingdate);
      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/reschedule_service',
        ),
      );

      request.fields.addAll({
        'booking_date': formattedDate,
        'slot_id': slotid,
        'booking_id': id,
      });

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        if (kDebugMode) {
          print("Reschedule Success: $result");
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reschedule Success')));
          await _refreshBooking();
        }
      } else {
        var errorMessage = await response.stream.bytesToString();
        if (kDebugMode) {
          print("Error: $errorMessage");
        }
        _showError(
            "Failed to reschedule booking. Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Exception: $e");
      }
      _showError("An error occurred: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateBookingStatus({required int status}) async {
    final bookingId = _booking?.id;
    if (bookingId == null) return;
    if (status == BookingStatusHelper.completed &&
        !BookingStatusHelper.isStarted(_effectiveStatus)) {
      _showError('Start the service before marking it complete.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? '';

      final result = await BookingStatusUpdateHelper.update(
        token: token,
        bookingId: bookingId,
        status: status,
        current: _booking,
      );

      if (!mounted) return;

      if (result.tooEarly) {
        if (result.booking != null) {
          setState(() => _booking = result.booking);
        }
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
        return;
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
            await _updateBookingStatus(status: status);
          },
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );

      if (result.success && result.booking != null) {
        setState(() => _booking = result.booking);
        if (status == BookingStatusHelper.completed) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getSellerInfo();
        }
      }
    } catch (e) {
      _showError('An error occurred: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
