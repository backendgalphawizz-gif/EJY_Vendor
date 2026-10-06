import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';

class MyDialog extends StatelessWidget {
  final bool isFailed;
  final double rotateAngle;
  final IconData icon;
  final String? title;
  final String? description;
  const MyDialog({Key? key, this.isFailed = false, this.rotateAngle = 0, required this.icon, required this.title, required this.description}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color accent = isFailed ? ColorResources.danger : Theme.of(context).primaryColor;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Dimensions.space24, Dimensions.space32, Dimensions.space24, Dimensions.space24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 76,
              width: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: accent.withOpacity(.12), shape: BoxShape.circle),
              child: Transform.rotate(angle: rotateAngle, child: Icon(icon, size: 34, color: accent)),
            ),
            const SizedBox(height: Dimensions.space20),
            Text(title!, textAlign: TextAlign.center, style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context))),
            const SizedBox(height: Dimensions.space8),
            Text(description!, textAlign: TextAlign.center, style: ubuntuBody.copyWith(color: ColorResources.textSecondary(context), height: 1.4)),
            const SizedBox(height: Dimensions.space24),
            CustomButton(btnTxt: getTranslated('ok', context), onTap: () => Navigator.pop(context)),
          ]),
        ),
      ),
    );
  }
}
