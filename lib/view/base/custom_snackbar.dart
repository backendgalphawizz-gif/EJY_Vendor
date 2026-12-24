import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

void showCustomSnackBar(String? message, BuildContext? context,
    {bool isError = true,
    bool isToaster = true,
    Duration duration = const Duration(seconds: 2)}) {
  if (message == null || message.isEmpty) return;

  final Color background =
      isError ? ColorResources.danger : ColorResources.success;

  // A snack bar is drawn behind an open bottom sheet or dialog, so use a toast there.
  final bool onPopup = context != null &&
      context.mounted &&
      ModalRoute.of(context) is PopupRoute;

  if (context != null && context.mounted && !onPopup) {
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
          duration: duration,
        ),
      );
      return;
    }
  }

  Fluttertoast.showToast(
    msg: message,
    toastLength: onPopup ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 2,
    backgroundColor: background,
    textColor: Colors.white,
    fontSize: 15.0,
  );
}
