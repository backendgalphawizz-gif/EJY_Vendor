import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class CustomButton extends StatelessWidget {
  final Function? onTap;
  final String? btnTxt;
  final bool isColor;
  final Color? backgroundColor;
  final Color? fontColor;
  final double? borderRadius;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final double height;
  const CustomButton(
      {Key? key,
      this.onTap,
      required this.btnTxt,
      this.backgroundColor,
      this.isColor = false,
      this.fontColor,
      this.borderRadius,
      this.isLoading = false,
      this.isOutlined = false,
      this.icon,
      this.height = Dimensions.buttonHeight})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final Color baseColor = backgroundColor ?? primary;
    final bool enabled = onTap != null && !isLoading;
    final Color fillColor = isOutlined ? Colors.transparent : baseColor;
    final Color textColor =
        fontColor ?? (isOutlined ? baseColor : Colors.white);
    final BorderRadius radius =
        BorderRadius.circular(borderRadius ?? Dimensions.radiusDefault);

    return Material(
        color: fillColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isOutlined
              ? BorderSide(color: baseColor, width: 1.2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? () => onTap!() : null,
          child: Container(
            width: double.infinity,
            height: height,
            alignment: Alignment.center,
            padding:
                const EdgeInsets.symmetric(horizontal: Dimensions.space12),
            child: isLoading
                ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(textColor)),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: textColor),
                        const SizedBox(width: Dimensions.space8),
                      ],
                      Flexible(
                        child: Text(btnTxt!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: textColor,
                              letterSpacing: 0.2,
                            )),
                      ),
                    ],
                  ),
          ),
        ),
    );
  }
}
