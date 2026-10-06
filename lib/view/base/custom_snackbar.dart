import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

void showCustomSnackBar(String? message, BuildContext? context,
    {bool isError = true, bool isToaster = true}) {
  if (message == null || message.isEmpty) return;

  final Color background =
      isError ? ColorResources.danger : ColorResources.success;

  if (context != null) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      final bottomInset = MediaQuery.of(context).viewPadding.bottom;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 72),
          backgroundColor: background,
          elevation: 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: Dimensions.space12),
              Expanded(
                child: Text(
                  message,
                  style: robotoRegular.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
  }

  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 2,
    backgroundColor: background,
    textColor: Colors.white,
    fontSize: 15.0,
  );
}
