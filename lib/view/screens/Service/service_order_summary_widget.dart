import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/service_order_summary_helper.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class ServiceOrderSummaryWidget extends StatelessWidget {
  const ServiceOrderSummaryWidget({
    Key? key,
    required this.summary,
    this.showCoupon = true,
  }) : super(key: key);

  final ServiceOrderSummary summary;
  final bool showCoupon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Order Summary',
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        _summaryRow(
          context,
          'Sub Total :',
          ServiceOrderSummaryHelper.formatRupee(summary.subTotal),
        ),
        _summaryRow(
          context,
          'Discount:',
          ServiceOrderSummaryHelper.formatRupee(summary.discount),
        ),
        _summaryRow(
          context,
          summary.taxLabel,
          ServiceOrderSummaryHelper.formatRupee(summary.tax),
        ),
        if (showCoupon)
          _summaryRow(
            context,
            'Coupon & Voucher',
            ServiceOrderSummaryHelper.formatRupee(summary.couponAmount),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Divider(color: Colors.grey.withOpacity(0.2), height: 1),
        ),
        _summaryRow(
          context,
          'Total Payable:',
          ServiceOrderSummaryHelper.formatRupee(summary.totalPayable),
          isBold: true,
        ),
      ],
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: (isBold ? robotoMedium : robotoRegular).copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: isBold ? null : Theme.of(context).hintColor,
            ),
          ),
          Text(
            value,
            style: (isBold ? robotoMedium : robotoRegular).copyWith(
              fontSize: isBold
                  ? Dimensions.fontSizeLarge
                  : Dimensions.fontSizeDefault,
              color: isBold ? Theme.of(context).primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }
}
