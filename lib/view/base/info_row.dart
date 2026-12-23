import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class InfoRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final int maxLines;
  final Color? valueColor;
  final bool emphasize;

  const InfoRow({
    Key? key,
    this.icon,
    required this.label,
    required this.value,
    this.maxLines = 3,
    this.valueColor,
    this.emphasize = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.space8 - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: ColorResources.surfaceVariant(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              ),
              child: Icon(icon,
                  size: 16, color: ColorResources.textSecondary(context)),
            ),
            const SizedBox(width: Dimensions.space12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: ubuntuCaption.copyWith(
                      color: ColorResources.textSecondary(context)),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: (emphasize ? robotoMedium : robotoRegular).copyWith(
                    color: valueColor ?? ColorResources.textPrimary(context),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
