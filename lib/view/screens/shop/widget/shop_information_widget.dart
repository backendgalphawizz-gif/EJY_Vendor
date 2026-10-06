import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/custom_loader.dart';



class ShopInformationWidget extends StatelessWidget {
  final ShopProvider? resProvider;
  const ShopInformationWidget({Key? key, this.resProvider}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double imageSize = 88;
    return resProvider!.shopModel != null?
    Padding(padding: const EdgeInsets.fromLTRB(Dimensions.space16, 0, Dimensions.space16, Dimensions.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment :CrossAxisAlignment.start, children: [
            Container(
              transform: Matrix4.translationValues(0, -36, 0),
              width: imageSize, height: imageSize,
              decoration: BoxDecoration(
                color: ColorResources.surface(context),
                boxShadow: ThemeShadow.raised(context),
                border: Border.all(color: ColorResources.surface(context), width: 3),
                borderRadius: const BorderRadius.all(Radius.circular(Dimensions.radiusDefault + 2)),
              ),

              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(Dimensions.radiusDefault)),
                child: CustomImage(image: '${Provider.of<SplashProvider>(context,listen: false).
                baseUrls!.shopImageUrl}/${resProvider!.shopModel?.image}'),
              ),
            ),

            const SizedBox(width: Dimensions.space16),

            Expanded(child: Padding(
              padding: const EdgeInsets.only(top: Dimensions.space12),
              child: Text(resProvider!.shopModel?.name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context), fontSize: 17),),
            ),),
          ],),

          Transform.translate(
            offset: const Offset(0, -20),
            child: Column(
              children: [
                _infoLine(context, Images.shopAddress, resProvider!.shopModel?.address ?? ''),
                const SizedBox(height: Dimensions.space8),
                _infoLine(context, Images.shopPhone, resProvider!.shopModel?.contact ?? ''),
              ],
            ),
          ),

          Row(
            children: [
              _stat(
                context,
                icon: Image.asset(Images.star),
                value: resProvider!.shopModel?.ratting?.toDouble().toStringAsFixed(1) ?? '',
                label: getTranslated('ratting', context) ?? 'Rating',
              ),
              const SizedBox(width: Dimensions.space8),
              _stat(
                context,
                icon: Image.asset(Images.shopReview),
                value: NumberFormat.compact().format(resProvider!.shopModel?.rattingCount),
                label: getTranslated('reviews', context)!,
              ),
              const SizedBox(width: Dimensions.space8),
              Consumer<ShopProvider>(
                  builder: (context, shop, _) {
                    return _stat(
                      context,
                      icon: Image.asset(Images.shopProduct),
                      value: shop.serviceCount.toString(),
                      label: getTranslated('services', context)!,
                    );
                  }),
            ],
          ),
        ],
      ),
    ):const CustomLoader();
  }

  Widget _infoLine(BuildContext context, String icon, String text) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 18, height: 18, child: Image.asset(icon)),
        const SizedBox(width: Dimensions.space8),
        Expanded(
          child: Text(text,
            style: robotoRegular.copyWith(color: ColorResources.textSecondary(context)), maxLines: 2,
            overflow: TextOverflow.ellipsis,),
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, {required Widget icon, required String value, required String label}) {
    final Widget tile = Container(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.space12, horizontal: Dimensions.space8),
      decoration: BoxDecoration(
        color: ColorResources.surfaceVariant(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(
        children: [
          SizedBox(width: 16, height: 16, child: icon),
          const SizedBox(height: Dimensions.space4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context))),
          ),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ubuntuCaption.copyWith(color: ColorResources.textSecondary(context))),
        ],
      ),
    );
    return Expanded(child: tile);
  }
}
