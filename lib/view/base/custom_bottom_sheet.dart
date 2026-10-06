import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';

class CustomBottomSheet extends StatelessWidget {
  final String image;
  final String? title;
  final bool isProfile;
  final Function? onTap;
  const CustomBottomSheet({Key? key,  required this.image, required this.title, this.isProfile = false, this.onTap,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorResources.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        side: BorderSide(color: ColorResources.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap as void Function()?,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.space4, vertical: Dimensions.space8),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 44, maxHeight: 44),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        padding: EdgeInsets.all(isProfile ? 0 : 9),
                        decoration: BoxDecoration(
                          color: ColorResources.primaryTint(context),
                          shape: isProfile ? BoxShape.circle : BoxShape.rectangle,
                          borderRadius: isProfile ? null : BorderRadius.circular(Dimensions.radiusDefault),
                        ),
                        child: isProfile?
                            ClipOval(child: CustomImage(image: image, width: 44, height: 44)):
                        Image.asset(image),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Dimensions.space4),

                Text(title!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ubuntuLabel.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall + 1,
                    color: ColorResources.textPrimary(context),
                    height: 1.2,
                  )
                ),]),
        ),
      ),
    );
  }
}
