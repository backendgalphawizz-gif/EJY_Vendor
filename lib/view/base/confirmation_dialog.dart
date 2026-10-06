
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/shipping_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

import 'custom_button.dart';
class ConfirmationDialog extends StatelessWidget {
  final String icon;
  final String? title;
  final String? description;
  final Function onYesPressed;
  final bool isLogOut;
  final bool refund;
  final Color? color;
  final TextEditingController? note;
  const ConfirmationDialog({Key? key, required this.icon, this.title, this.description, required this.onYesPressed, this.isLogOut = false, this.refund = false, this.note, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      insetPadding: const EdgeInsets.all(Dimensions.space24),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500), child: Padding(
        padding: const EdgeInsets.fromLTRB(Dimensions.space24, Dimensions.space24, Dimensions.space24, Dimensions.space20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Container(
              padding: const EdgeInsets.all(Dimensions.space16),
              decoration: BoxDecoration(
                color: (color ?? ColorResources.danger).withOpacity(.10),
                shape: BoxShape.circle,
              ),
              child: Image.asset(icon, width: 40, height: 40),
            ),
            const SizedBox(height: Dimensions.space16),

            title != null ? Text(
              title!, textAlign: TextAlign.center,
              style: ubuntuTitle.copyWith(fontSize: Dimensions.fontSizeExtraLargeTwenty - 2, color: color ?? ColorResources.danger),
            ) : const SizedBox(),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.space12),
              child: Column(
                children: [
                  Text(description??'', style: ubuntuBody.copyWith(fontSize: Dimensions.fontSizeDefault + 1, color: ColorResources.textSecondary(context)), textAlign: TextAlign.center),
                  refund?
                  Padding(
                    padding: const EdgeInsets.only(top: Dimensions.space12),
                    child: TextFormField(
                      controller: note,
                      decoration: InputDecoration(
                        hintText: getTranslated('note', context),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(Dimensions.space12),
                      ),
                      textAlign: TextAlign.center,

                    ),
                  ):const SizedBox()
                ],
              ),
            ),
            const SizedBox(height: Dimensions.space8),

          Consumer<ShippingProvider>(builder: (context, shippingProvider, child) {
            return !shippingProvider.isLoading ? Row(children: [
              Expanded(child: CustomButton(
                btnTxt: getTranslated('no',context),
                isOutlined: true,
                backgroundColor: ColorResources.textSecondary(context),
                onTap: () => Navigator.pop(context),
              )),
              const SizedBox(width: Dimensions.space12),
              Expanded(child: CustomButton(
                btnTxt: getTranslated('yes',context),
                onTap: () =>  onYesPressed(),
              )),

            ]) : const Center(child: CircularProgressIndicator());
          }),
        ])),
      ),
    ));
  }
}
