import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

class RazorpayAddMoney {
  /// Must be the account the server verifies payments with, so it comes from config.
  static String key(BuildContext context) {
    final serverKey = Provider.of<SplashProvider>(context, listen: false)
        .configModel
        ?.razorpayKey
        ?.trim();
    return serverKey != null && serverKey.isNotEmpty
        ? serverKey
        : AppConstants.razorpayTestKey;
  }

  /// Returns true only when the server has credited the wallet.
  static Future<bool> checkout(BuildContext context, double rupees) async {
    final paise = (rupees * 100).round();
    if (paise <= 0) return false;

    // Read everything now: the sheet or dialog that opened checkout is often
    // closed by the time the payment comes back.
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final razorpayKey = key(context);

    final completer = Completer<bool>();
    final razorpay = Razorpay();

    void finish(bool ok) {
      if (completer.isCompleted) return;
      completer.complete(ok);
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
        (PaymentSuccessResponse response) async {
      var credited = false;
      try {
        final paymentId = response.paymentId ?? '';
        final error =
            await transactionProvider.addMoney(paymentId, paise / 100);
        credited = error == null;
        Fluttertoast.showToast(
          msg: error == null
              ? 'Money added to your wallet'
              : error.contains(paymentId)
                  ? error
                  : '$error (Payment ID: $paymentId)',
          toastLength: Toast.LENGTH_LONG,
        );
        await profileProvider.getSellerInfo();
      } catch (e) {
        debugPrint('Add money failed: $e');
      } finally {
        finish(credited);
      }
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (_) {
      Fluttertoast.showToast(msg: 'Payment was not completed');
      finish(false);
    });

    try {
      razorpay.open({
        'key': razorpayKey,
        'amount': paise,
        'currency': 'INR',
        'name': AppConstants.razorpayMerchantName,
        'image': AppConstants.razorpayLogoUrl,
        'description': AppConstants.razorpayMerchantName,
      });
    } catch (_) {
      finish(false);
    }

    return completer.future;
  }
}
