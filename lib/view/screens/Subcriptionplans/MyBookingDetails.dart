import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_order_summary_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/widget.dart';
import '../../../provider/splash_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../Service/RescheduleModel.dart';
import 'app_token_data.dart';

class BookingDetailsScreen extends StatefulWidget {
  final Data? bookingData;
  final int status;

  const BookingDetailsScreen(
      {Key? key, required this.bookingData, required this.status})
      : super(key: key);

  @override
  _BookingDetailsScreenState createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _isLoading = false;
  int? _updatedStatus;

  int get _effectiveStatus {
    if (_updatedStatus != null) return _updatedStatus!;
    return BookingStatusHelper.normalizeCode(
      widget.bookingData?.status ?? widget.status,
    );
  }

  bool get _isTerminalStatus =>
      BookingStatusHelper.isTerminal(_effectiveStatus);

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
    return widget.bookingData?.resolvedServiceImageUrls(imageBase) ?? [];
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

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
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
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).primaryColor),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(
                  title,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return const SizedBox.shrink();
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
                Text(
                  label,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                Text(
                  text,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).primaryColor.withOpacity(0.15),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.payment,
                size: 20,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Method',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    Text(
                      _formatPaymentMethod(booking?.paymentMethod),
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                  ],
                ),
              ),
              if (booking?.isPaid == 1)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Paid',
                    style: robotoMedium.copyWith(
                      color: Colors.green,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (booking?.transactionId != null &&
            booking!.transactionId!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: _infoRow(Icons.tag, 'Transaction ID', booking.transactionId),
          ),
      ],
    );
  }

  Widget _buildUnifiedBookingCard(Data? booking) {
    return Container(
      width: double.infinity,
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
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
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
                      fontSize: Dimensions.fontSizeLarge,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                _statusChip(_effectiveStatus),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              booking?.displayServiceName ?? 'Service',
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeExtraLarge,
              ),
            ),
            _divider(),
            Text(
              'Customer & Booking Details',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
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
            Text(
              'Schedule',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            _infoRow(
                Icons.access_time, 'Booking Time', booking?.formattedSchedule),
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
              Text(
                'Complaint / Notes',
                style:
                    robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: 6),
              Text(
                booking.complaint!,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  height: 1.5,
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
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      child: Divider(color: Colors.grey.withOpacity(0.2), height: 1),
    );
  }

  Widget _buildImageCarousel(List<String> imageUrls) {
    if (imageUrls.isEmpty) {
      return Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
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
            Text(
              widget.bookingData?.displayServiceName ?? 'Service Booking',
              style: robotoMedium.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(title, style: robotoMedium),
        content: Text(message, style: robotoRegular),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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

  Widget _buildActionButtons(Data? booking) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isTerminalStatus) return const SizedBox.shrink();

    final status = _effectiveStatus;
    final isPending = BookingStatusHelper.isPending(status);
    final isConfirmed = BookingStatusHelper.isConfirmed(status);

    if (!isPending && !isConfirmed) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: isPending
            ? Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _showConfirmDialog(
                        title: 'Accept Booking',
                        message:
                            'Are you sure you want to accept this booking?',
                        onConfirm: () => _updateBookingStatus(
                          status: '1',
                          id: booking?.id.toString(),
                        ),
                      ),
                      child: Text(
                        'Accept',
                        style: robotoMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showConfirmDialog(
                        title: 'Cancel Booking',
                        message:
                            'Are you sure you want to cancel this booking?',
                        onConfirm: () => _updateBookingStatus(
                          status: '4',
                          id: booking?.id.toString(),
                        ),
                      ),
                      child: Text('Cancel', style: robotoMedium),
                    ),
                  ),
                ],
              )
            : SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showConfirmDialog(
                    title: 'Complete Booking',
                    message: 'Mark this booking as completed?',
                    onConfirm: () => _updateBookingStatus(
                      status: '2',
                      id: booking?.id.toString(),
                    ),
                  ),
                  child: Text(
                    'Mark as Complete',
                    style: robotoMedium,
                  ),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingData;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: CustomAppBar(
        title: 'Booking Details',
        isBackButtonExist: true,
      ),
      bottomNavigationBar: _buildActionButtons(booking),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageCarousel(_resolveServiceImageUrls()),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            _buildUnifiedBookingCard(booking),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ],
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
          'https://eyjtent.com/api/v3/seller/services/get_timeslots',
        ),
      );
      request.fields.addAll({
        'service_id': widget.bookingData!.serviceId.toString(),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Something went wrong')));
        return null;
      }
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $error')));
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
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: text(
                    'Please Select Time Slot',
                    textColor: Colors.black,
                    fontSize: 20.0,
                  )),
              Divider(
                color: Colors.black,
              ),
              _isLoading == true
                  ? CircularProgressIndicator()
                  : Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      width: MediaQuery.of(context).size.width * 0.6,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15)),
                      child: ListView.builder(
                        itemCount: rescheduleModel!.data.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              _rescheduleBooking(
                                bookingdate: selectedDate ?? DateTime.now(),
                                id: widget.bookingData!.id.toString(),
                                slotid: rescheduleModel.data[index].slotId
                                    .toString(),
                              );
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              color: Colors.blue.shade100,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  text('From:', textColor: Colors.black),
                                  text(
                                      rescheduleModel!.data[index].fromTime ??
                                          '',
                                      textColor: Colors.black),
                                  SizedBox(
                                    width: 20,
                                  ),
                                  text('To:', textColor: Colors.black),
                                  text(
                                      rescheduleModel!.data[index].toTime ?? '',
                                      textColor: Colors.black)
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
          'https://eyjtent.com/api/v3/seller/services/reschedule_service',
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
        print("Reschedule Success: $result");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Reschedule Success')));
      } else {
        var errorMessage = await response.stream.bytesToString();
        print("Error: $errorMessage");
        _showError(
            "Failed to reschedule booking. Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      print("Exception: $e");
      _showError("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateBookingStatus(
      {required String status, String? id}) async {
    setState(() => _isLoading = true);

    try {
      var userId = await MyToken.getUserID();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      var headers = {'Authorization': 'Bearer $token'};
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://eyjtent.com/api/v3/seller/services/update_booking_status',
        ),
      );
      request.fields.addAll({'booking_id': id ?? '', 'status': status});
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var reslut = await response.stream.bytesToString();
        print(reslut);
        if (mounted) {
          setState(() => _updatedStatus = int.tryParse(status));
          Navigator.pop(context);
        }
      } else {
        _showError("Failed to update booking status.");
      }
    } catch (e) {
      _showError("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
