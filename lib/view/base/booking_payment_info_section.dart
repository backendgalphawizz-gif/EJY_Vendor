import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/booking_payment_helper.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/status_chip.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class BookingPaymentInfoSection extends StatelessWidget {
  final Data booking;
  final bool compact;

  const BookingPaymentInfoSection({
    Key? key,
    required this.booking,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final method = BookingPaymentHelper.method(booking);
    if (method.isEmpty) return const SizedBox.shrink();

    late final String badge;
    late final Color color;
    final lines = <String>[];

    if (BookingPaymentHelper.isCash(booking)) {
      badge = 'Cash';
      color = ColorResources.warning;
      lines.add(
        'Collect ${BookingPaymentHelper.rupee(BookingPaymentHelper.cashPart(booking))} in cash from customer',
      );
      final wallet = BookingPaymentHelper.walletAmount(booking);
      if (wallet > 0) {
        lines.add(
          'Customer paid ${BookingPaymentHelper.rupee(wallet)} from wallet. This will be added to your wallet after completion.',
        );
      }
    } else if (BookingPaymentHelper.isOnline(booking)) {
      final paid = booking.isPaid == 1;
      badge = paid ? 'Paid online' : 'Payment pending';
      color = paid ? ColorResources.success : ColorResources.warning;
      lines.add(
        paid
            ? 'Your earnings will be added to your wallet when you mark this booking Completed.'
            : 'Payment not confirmed yet. Your earnings will be added to your wallet only after the payment is confirmed and the booking is Completed.',
      );
    } else if (BookingPaymentHelper.isFullWallet(booking)) {
      badge = 'Paid from wallet';
      color = ColorResources.success;
      lines.add(
        'Your earnings will be added to your wallet when you mark this booking Completed.',
      );
    } else {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: compact ? Dimensions.space8 : Dimensions.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusChip(label: badge, color: color),
          const SizedBox(height: Dimensions.space8),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: ubuntuCaption.copyWith(
                  color: ColorResources.textSecondary(context),
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
