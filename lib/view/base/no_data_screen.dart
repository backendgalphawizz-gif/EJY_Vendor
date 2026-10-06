import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class NoDataScreen extends StatelessWidget {
  final String? title;
  final Color? color;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;

  /// Literal (untranslated) title; takes precedence over [title].
  final String? message;
  const NoDataScreen(
      {Key? key,
      this.title,
      this.color,
      this.subtitle,
      this.icon,
      this.action,
      this.message})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String message = this.message ?? (title != null
        ? (getTranslated(title, context) ??
            getTranslated('nothing_found', context) ??
            'Nothing found')
        : (getTranslated('nothing_found', context) ?? 'Nothing found'));

    return Padding(
      padding: const EdgeInsets.all(Dimensions.space24),
      child: Center(
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                padding: const EdgeInsets.all(Dimensions.space24),
                decoration: BoxDecoration(
                  color: ColorResources.primaryTint(context),
                  shape: BoxShape.circle,
                ),
                child: icon != null
                    ? Icon(icon,
                        size: 48, color: Theme.of(context).primaryColor)
                    : Image.asset(Images.noOrderFound),
              ),
              const SizedBox(height: Dimensions.space16),
              Text(
                message,
                style: ubuntuTitle.copyWith(
                    color: color ?? ColorResources.textPrimary(context)),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: Dimensions.space8),
                Text(
                  subtitle!,
                  style: ubuntuBody.copyWith(
                      color: color?.withOpacity(.8) ??
                          ColorResources.textSecondary(context)),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: Dimensions.space16),
                action!,
              ],
            ]),
      ),
    );
  }
}
