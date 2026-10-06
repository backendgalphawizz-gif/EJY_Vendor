import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class UtilityWidget {
  static AnimatedContainer lodingButton({required buttonLogin, btntext}) {
    return AnimatedContainer(
      width: 40,
      height: Dimensions.buttonHeight,
      decoration: BoxDecoration(
        color: ColorResources.brandPrimary,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Center(
        child: buttonLogin
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(
                btntext ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(
                  color: Colors.white,
                  fontSize: Dimensions.fontSizeDefault,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}
