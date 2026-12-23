import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/booking_payment_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_update_helper.dart';
import 'package:sixvalley_vendor_app/helper/razorpay_add_money.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/screens/wallettransaction/walletdialog.dart';

class InsufficientWalletBottomSheet extends StatelessWidget {
  final String message;
  final CashAcceptWalletInfo info;
  final Future<void> Function()? onFunded;

  const InsufficientWalletBottomSheet({
    Key? key,
    required this.message,
    required this.info,
    this.onFunded,
  }) : super(key: key);

  static Future<void> show(
    BuildContext context, {
    required String message,
    required CashAcceptWalletInfo info,
    Future<void> Function()? onFunded,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InsufficientWalletBottomSheet(
        message: message,
        info: info,
        onFunded: onFunded,
      ),
    );
  }

  Future<void> _addMoney(BuildContext context) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AddMoneyDialog(initialAmount: info.shortfall),
    );
    if (amount == null || amount <= 0 || !context.mounted) return;

    Navigator.of(context).pop();
    final paid = await RazorpayAddMoney.checkout(context, amount);
    if (paid) {
      await onFunded?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: ColorResources.surface(context),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Dimensions.radiusLarge),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(
          Dimensions.space20,
          Dimensions.space16,
          Dimensions.space20,
          Dimensions.space20,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add money to accept this booking',
                style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context),
                ),
              ),
              const SizedBox(height: Dimensions.space12),
              Text(
                message,
                style: ubuntuBody.copyWith(
                  color: ColorResources.textSecondary(context),
                ),
              ),
              const SizedBox(height: Dimensions.space16),
              _row(
                context,
                'Commission for this booking',
                info.commission,
              ),
              if (info.reservedForOtherBookings > 0)
                _row(
                  context,
                  'Reserved for your other cash bookings',
                  info.reservedForOtherBookings,
                ),
              if (info.minimumWalletBalance > 0)
                _row(
                  context,
                  'Minimum wallet balance',
                  info.minimumWalletBalance,
                ),
              _row(context, 'Your wallet balance', info.walletBalance),
              Padding(
                padding: const EdgeInsets.only(top: Dimensions.space8),
                child: Text(
                  'Add at least: ${BookingPaymentHelper.rupee(info.shortfall)}',
                  style: ubuntuTitle.copyWith(
                    color: ColorResources.textPrimary(context),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.space20),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'Cancel',
                      isOutlined: true,
                      backgroundColor: ColorResources.textSecondary(context),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: Dimensions.space12),
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'Add Money',
                      onTap: () => _addMoney(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, double amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.space8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: ubuntuBody.copyWith(
                color: ColorResources.textSecondary(context),
              ),
            ),
          ),
          Text(
            BookingPaymentHelper.rupee(amount),
            style: robotoMedium.copyWith(
              color: ColorResources.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }
}
