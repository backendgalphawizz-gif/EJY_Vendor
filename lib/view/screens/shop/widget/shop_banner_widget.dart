import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';

class ShopBannerWidget extends StatelessWidget {
  final ShopProvider? resProvider;
  final bool fromBottom;
  const ShopBannerWidget({Key? key, this.resProvider, this.fromBottom = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3,
      child: ClipRRect(
        borderRadius: fromBottom
            ? BorderRadius.circular(Dimensions.radiusDefault)
            : const BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusLarge),
                topRight: Radius.circular(Dimensions.radiusLarge)),
        child: fromBottom? CustomImage(image: '${Provider.of<SplashProvider>(context,listen: false).
        baseUrls!.shopImageUrl}/banner/${resProvider!.shopModel?.bottomBanner}'):
          CustomImage(image: '${Provider.of<SplashProvider>(context,listen: false).
      baseUrls!.shopImageUrl}/banner/${resProvider!.shopModel?.banner}'),
      ),
    );
  }
}
