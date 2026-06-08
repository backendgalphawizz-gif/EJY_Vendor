import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

void showCustomSnackBar(String? message, BuildContext? context,
    {bool isError = true, bool isToaster = true}) {
  if (message == null || message.isEmpty) return;

  if (context != null) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      final bottomInset = MediaQuery.of(context).viewPadding.bottom;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 72),
          backgroundColor: isError ? Colors.red : Colors.green,
          content: Text(
            message,
            style: robotoRegular.copyWith(color: Colors.white),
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
    backgroundColor: isError ? Colors.red : Colors.green,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}
