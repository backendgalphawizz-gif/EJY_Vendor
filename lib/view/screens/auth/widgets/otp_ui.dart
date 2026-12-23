import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class OtpHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? highlight;

  const OtpHeader({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.highlight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: ColorResources.primaryTint(context),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 36, color: Theme.of(context).primaryColor),
        ),
        const SizedBox(height: Dimensions.space20),
        Text(
          title,
          textAlign: TextAlign.center,
          style:
              ubuntuHeading.copyWith(color: ColorResources.textPrimary(context)),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: Dimensions.space8),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: ubuntuBody.copyWith(
                color: ColorResources.textSecondary(context)),
          ),
        ],
        if (highlight != null && highlight!.isNotEmpty) ...[
          const SizedBox(height: Dimensions.space8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.space12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorResources.surfaceVariant(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusPill),
            ),
            child: Text(
              highlight!,
              style: robotoMedium.copyWith(
                  color: ColorResources.textPrimary(context), letterSpacing: .5),
            ),
          ),
        ],
      ],
    );
  }
}

/// Builds the shared PIN box style; field width adapts to [maxWidth] so the
/// four boxes never overflow on narrow phones.
PinTheme otpPinTheme(
  BuildContext context, {
  required double maxWidth,
  int length = 4,
  Color? activeColor,
}) {
  final double fieldWidth =
      math.min(60, (maxWidth - (length - 1) * Dimensions.space12) / length);
  return PinTheme(
    shape: PinCodeFieldShape.box,
    fieldHeight: math.min(60, fieldWidth + 4),
    fieldWidth: fieldWidth,
    borderWidth: 1.2,
    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
    selectedColor: Theme.of(context).primaryColor,
    selectedFillColor: ColorResources.surface(context),
    inactiveFillColor: ColorResources.surfaceVariant(context),
    inactiveColor: ColorResources.border(context),
    activeColor: activeColor ?? Theme.of(context).primaryColor,
    activeFillColor: ColorResources.surface(context),
    errorBorderColor: Theme.of(context).colorScheme.error,
  );
}

class OtpErrorBanner extends StatelessWidget {
  final String message;

  const OtpErrorBanner({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color error = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.space12),
      decoration: BoxDecoration(
        color: error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: error.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall + 1, color: error),
            ),
          ),
        ],
      ),
    );
  }
}
