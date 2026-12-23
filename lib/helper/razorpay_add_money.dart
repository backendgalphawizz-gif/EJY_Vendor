import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

class RazorpayAddMoney {
  static Future<bool> checkout(BuildContext context, double rupees) async {
    if (rupees <= 0) return false;
    final completer = Completer<bool>();
    final razorpay = Razorpay();
    final paise = (rupees * 100).round();

    void finish(bool ok) {
      if (!completer.isCompleted) completer.complete(ok);
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
        (PaymentSuccessResponse response) async {
      try {
        if (!context.mounted) {
          finish(false);
          return;
        }
        await Provider.of<TransactionProvider>(context, listen: false)
            .addMoney(context, response.paymentId, paise);
        if (context.mounted) {
          await Provider.of<ProfileProvider>(context, listen: false)
              .getSellerInfo();
        }
        finish(true);
      } catch (_) {
        finish(false);
      }
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (_) => finish(false));
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});

    try {
      razorpay.open({
        'key': AppConstants.razorpayTestKey,
        'amount': paise,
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
