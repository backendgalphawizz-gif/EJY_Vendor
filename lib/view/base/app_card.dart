import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  final bool showBorder;
  final bool showShadow;

  const AppCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(Dimensions.space16),
    this.margin,
    this.onTap,
    this.radius = Dimensions.radiusDefault,
    this.color,
    this.showBorder = true,
    this.showShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow ? ThemeShadow.card(context) : null,
      ),
      child: Material(
        color: color ?? ColorResources.surface(context),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: showBorder
              ? BorderSide(color: ColorResources.border(context))
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}
