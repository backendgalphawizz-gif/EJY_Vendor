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
  const CustomButton(
      {Key? key,
      this.onTap,
      required this.btnTxt,
      this.backgroundColor,
      this.isColor = false,
      this.fontColor,
      this.borderRadius})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap == null ? null : () => onTap!(),
      child: Container(
        width: double.infinity,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(borderRadius != null
                ? borderRadius!
                : Dimensions.paddingSizeExtraSmall)),
        child: Text(btnTxt!,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Colors.white,
            )),
      ),
    );
  }
}
