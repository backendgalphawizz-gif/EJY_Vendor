import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';

class ApiMessageHelper {
  static String? extractMessage(dynamic data) {
    if (data == null) return null;
    if (data is String && data.trim().isNotEmpty) return data.trim();
    if (data is Map) {
      final message = data['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString().trim();
      }
      for (final entry in data.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (value is String &&
            value.trim().isNotEmpty &&
            (key.contains('-') || key.startsWith('auth'))) {
          return value.trim();
        }
      }
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map && first['message'] != null) {
          return first['message'].toString().trim();
        }
      }
    }
    return null;
  }

  static String? fromApiResponse(ApiResponse response) {
    if (response.error != null) {
      if (response.error is String) {
        final value = response.error.toString().trim();
        return value.isEmpty ? null : value;
      }
      if (response.error is ErrorResponse) {
        final errors = (response.error as ErrorResponse).errors;
        if (errors != null && errors.isNotEmpty) {
          return errors.first.message;
        }
      }
    }
    return extractMessage(response.response?.data);
  }
}
