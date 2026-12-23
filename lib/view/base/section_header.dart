import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    Key? key,
    required this.title,
    this.icon,
    this.actionText,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: Dimensions.space12),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Theme.of(context).primaryColor),
            const SizedBox(width: Dimensions.space8),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ubuntuTitle.copyWith(
                  fontSize: Dimensions.fontSizeDefault + 1,
                  color: ColorResources.textPrimary(context)),
            ),
          ),
          if (actionText != null && onAction != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.space4, vertical: Dimensions.space4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionText!,
                      style: ubuntuLabel.copyWith(
                          fontSize: Dimensions.fontSizeSmall + 1,
                          color: Theme.of(context).primaryColor),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 18, color: Theme.of(context).primaryColor),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
