import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class AppLoading extends StatelessWidget {
  final String? message;
  final double size;
  final EdgeInsetsGeometry padding;

  const AppLoading({
    Key? key,
    this.message,
    this.size = 28,
    this.padding = const EdgeInsets.all(Dimensions.space24),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: Dimensions.space12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
