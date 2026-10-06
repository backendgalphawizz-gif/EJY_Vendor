import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class RegisterSuccessfulWidget extends StatelessWidget {
  const RegisterSuccessfulWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.symmetric(
            horizontal: Dimensions.space24, vertical: Dimensions.space24),
        shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.all(Radius.circular(Dimensions.radiusLarge))),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Stack(children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Dimensions.space24,
                  Dimensions.space32, Dimensions.space24, Dimensions.space24),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      padding: const EdgeInsets.all(Dimensions.space16),
                      decoration: BoxDecoration(
                        color: ColorResources.success.withOpacity(.12),
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(Images.successIcon),
                    ),
                    const SizedBox(height: Dimensions.space20),
                    Text(
                      getTranslated('shop_register_message1', context)!,
                      textAlign: TextAlign.center,
                      style: ubuntuTitle.copyWith(
                          color: ColorResources.textPrimary(context)),
                    ),
                    const SizedBox(height: Dimensions.space8),
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: '${getTranslated('been_sent', context)!} '),
                        TextSpan(
                            text: getTranslated('successfully', context)!,
                            style: robotoMedium.copyWith(
                                color: ColorResources.success)),
                        TextSpan(
                            text: ' ${getTranslated('to_admin', context)!}'),
                      ]),
                      textAlign: TextAlign.center,
                      style: robotoRegular.copyWith(
                          color: ColorResources.textPrimary(context)),
                    ),
                    const SizedBox(height: Dimensions.space12),
                    Text(
                      getTranslated('shop_register_message2', context)!,
                      style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          height: 1.4,
                          color: ColorResources.textSecondary(context)),
                      textAlign: TextAlign.center,
                    ),
                  ]),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                      builder: (BuildContext context) => const AuthScreen()));
                },
                icon: Icon(Icons.close_rounded,
                    color: ColorResources.textSecondary(context)),
              ),
            ),
          ]),
        ));
  }
}
