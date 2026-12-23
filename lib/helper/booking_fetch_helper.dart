import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class BookingFetchHelper {
  static Future<Data?> findById({
    required String token,
    required String bookingId,
  }) async {
    final needle = bookingId.trim();
    if (needle.isEmpty) return null;

    for (var page = 1; page <= 5; page++) {
      final uri = Uri.parse(
        '${AppConstants.baseUrl}/api/v3/seller/services/my_booking',
      ).replace(queryParameters: {
        'limit': '50',
        'offset': '$page',
      });
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
      });
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return null;
      final model = MyBookingModel.fromJson(Map<String, dynamic>.from(decoded));
      for (final booking in model.data) {
        if (booking.id?.toString() == needle ||
            booking.bookingId?.trim() == needle) {
          return booking;
        }
      }
      if (model.data.length < 50) break;
    }
    return null;
  }
}
