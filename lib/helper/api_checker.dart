import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';
import 'package:sixvalley_vendor_app/helper/account_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/api_message_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class ApiChecker {
  static void checkApi(ApiResponse apiResponse) {
    final context = Get.context;
    if (context == null) return;

    final errorMessage = _resolveErrorMessage(context, apiResponse);
    final statusCode = apiResponse.response?.statusCode;
    final isUnauthorized = apiResponse.error
            .toString()
            .contains('Failed to load data - status code: 401') ||
        statusCode == 401 ||
        statusCode == 403;
    final isInactive = !isUnauthorized &&
        AccountStatusHelper.isInactiveAccountMessage(errorMessage);

    if (isUnauthorized || isInactive) {
      final displayMessage = (isInactive ||
              AccountStatusHelper.isInactiveAccountMessage(errorMessage))
          ? AccountStatusHelper.resolveInactiveMessage(
              apiMessage: errorMessage,
              fallback: getTranslated('account_inactive_message', context) ??
                  'Your vendor account is inactive. Please contact the administrator for assistance.',
            )
          : (errorMessage != null && errorMessage.isNotEmpty
              ? errorMessage
              : 'Session expired. Please login again.');
      showCustomSnackBar(displayMessage, context);
      Provider.of<AuthProvider>(context, listen: false)
          .clearSharedData()
          .whenComplete(() {
        if (Get.context == null) return;
        Navigator.of(Get.context!).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()),
          (route) => false,
        );
      });
      return;
    }

    if (errorMessage != null && errorMessage.isNotEmpty) {
      if (kDebugMode) {
        print(errorMessage);
      }
      showCustomSnackBar(errorMessage, context);
    }
  }

  static String? _resolveErrorMessage(
      BuildContext context, ApiResponse apiResponse) {
    final fromHelper = ApiMessageHelper.fromApiResponse(apiResponse);
    if (fromHelper != null && fromHelper.isNotEmpty) return fromHelper;

    if (apiResponse.error is String) {
      return apiResponse.error.toString();
    }
    if (apiResponse.error is ErrorResponse) {
      final errors = (apiResponse.error as ErrorResponse).errors;
      if (errors != null && errors.isNotEmpty) {
        return errors.first.message;
      }
    }
    return null;
  }
}
