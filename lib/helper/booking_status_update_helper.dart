import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class CashAcceptWalletInfo {
  final double commission;
  final double reservedForOtherBookings;
  final double minimumWalletBalance;
  final double requiredBalance;
  final double walletBalance;
  final double shortfall;

  const CashAcceptWalletInfo({
    required this.commission,
    required this.reservedForOtherBookings,
    required this.minimumWalletBalance,
    required this.requiredBalance,
    required this.walletBalance,
    required this.shortfall,
  });

  factory CashAcceptWalletInfo.fromJson(Map<String, dynamic> json) {
    double read(String key) {
      final value = json[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return CashAcceptWalletInfo(
      commission: read('commission'),
      reservedForOtherBookings: read('reserved_for_other_bookings'),
      minimumWalletBalance: read('minimum_wallet_balance'),
      requiredBalance: read('required_balance'),
      walletBalance: read('wallet_balance'),
      shortfall: read('shortfall'),
    );
  }
}

class BookingStatusUpdateResult {
  final bool success;
  final String message;
  final Data? booking;
  final bool insufficientWallet;
  final bool tooEarly;
  final CashAcceptWalletInfo? walletInfo;

  const BookingStatusUpdateResult({
    required this.success,
    required this.message,
    this.booking,
    this.insufficientWallet = false,
    this.tooEarly = false,
    this.walletInfo,
  });
}

class BookingStatusUpdateHelper {
  static Future<BookingStatusUpdateResult> update({
    required String token,
    required int bookingId,
    required int status,
    Data? current,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.baseUrl}/api/v3/seller/services/update_booking_status',
    );
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['booking_id'] = bookingId.toString()
      ..fields['status'] = status.toString();

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(body);
      if (raw is Map) {
        decoded = Map<String, dynamic>.from(raw);
      }
    } catch (_) {}

    if (decoded == null) {
      return BookingStatusUpdateResult(
        success: false,
        message: streamed.statusCode == 200
            ? 'Unable to read server response.'
            : 'Failed to update booking status.',
      );
    }

    final bool ok = decoded['status'] == true || decoded['status'] == 1;
    final String message = decoded['message']?.toString() ??
        (ok ? 'Booking updated.' : 'Failed to update booking status.');

    Map<String, dynamic>? data;
    if (decoded['data'] is Map) {
      data = Map<String, dynamic>.from(decoded['data'] as Map);
    }

    final insufficient = data?['insufficient_wallet'] == true ||
        data?['insufficient_wallet'] == 1;
    final tooEarly =
        data?['too_early'] == true || data?['too_early'] == 1;

    CashAcceptWalletInfo? walletInfo;
    if (data?['wallet'] is Map) {
      walletInfo = CashAcceptWalletInfo.fromJson(
        Map<String, dynamic>.from(data!['wallet'] as Map),
      );
    }

    Data? updatedBooking;
    if (data != null && current != null) {
      updatedBooking = current.copyWithBookingFlow(data);
    } else if (data != null && ok) {
      updatedBooking = Data.fromJson(data);
    }

    return BookingStatusUpdateResult(
      success: ok,
      message: message,
      booking: updatedBooking,
      insufficientWallet: insufficient,
      tooEarly: tooEarly,
      walletInfo: walletInfo,
    );
  }
}
