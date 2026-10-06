import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/service_order_summary_helper.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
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
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorResources.surfaceVariant(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: ColorResources.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                Dimensions.space12, Dimensions.space16, Dimensions.space8),
            child: Row(
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 18, color: Theme.of(context).primaryColor),
                const SizedBox(width: Dimensions.space8),
                Text(
                  'Order Summary',
                  style: ubuntuTitle.copyWith(
                    color: ColorResources.textPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Dimensions.space16, 0,
                Dimensions.space16, Dimensions.space12),
            child: Column(
              children: [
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
                    vertical: Dimensions.space8,
                  ),
                  child: Divider(
                      color: ColorResources.border(context), height: 1),
                ),
                _summaryRow(
                  context,
                  'Total Payable:',
                  ServiceOrderSummaryHelper.formatRupee(summary.totalPayable),
                  isBold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.space4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: (isBold ? robotoMedium : robotoRegular).copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: isBold
                    ? ColorResources.textPrimary(context)
                    : ColorResources.textSecondary(context),
              ),
            ),
          ),
          const SizedBox(width: Dimensions.space8),
          Text(
            value,
            style: (isBold ? robotoMedium : robotoRegular).copyWith(
              fontSize: isBold
                  ? Dimensions.fontSizeLarge
                  : Dimensions.fontSizeDefault,
              color: isBold
                  ? Theme.of(context).primaryColor
                  : ColorResources.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }
}
