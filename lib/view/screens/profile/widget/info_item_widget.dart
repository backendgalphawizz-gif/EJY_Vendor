import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class InfoItem extends StatelessWidget {
  final String? icon;
  final String? title;
  final String? amount;
  final bool isMoney;
  const InfoItem({Key? key, this.icon, this.title, this.amount, this.isMoney = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextStyle valueStyle = ubuntuTitle.copyWith(color: ColorResources.textPrimary(context));
    return Padding(
      padding: const EdgeInsets.only(right: Dimensions.paddingSizeExtraSmall),
      child: Container(height: 120,
        padding: const EdgeInsets.all(Dimensions.space8),
        decoration: BoxDecoration(
          color: ColorResources.surface(context),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: ColorResources.border(context)),
          boxShadow: ThemeShadow.card(context),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(width: Dimensions.iconSizeExtraLarge,
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium)
                ),
                child: Image.asset(icon!)),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: !isMoney? Text(amount!, style: valueStyle):
                Text(PriceConverter.convertPrice(
                    context, double.tryParse(amount ?? '0') ?? 0),
                  style: valueStyle),
              ),
            ),

            Text(getTranslated(title, context)!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ubuntuCaption.copyWith(color: ColorResources.textSecondary(context)),),
          ],),
      ),
    );
  }
}
