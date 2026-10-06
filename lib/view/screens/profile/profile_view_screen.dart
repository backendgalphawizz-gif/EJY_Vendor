import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/image_url_helper.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/widget/theme_changer_widget.dart';

class ProfileScreenView extends StatefulWidget {
  const ProfileScreenView({Key? key}) : super(key: key);

  @override
  ProfileScreenViewState createState() => ProfileScreenViewState();
}

class ProfileScreenViewState extends State<ProfileScreenView> {
  @override
  void initState() {
    super.initState();
    if (Provider.of<ProfileProvider>(context, listen: false).userInfoModel ==
        null) {
      Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
          isBackButtonExist: true, title: getTranslated('my_profile', context)),
      body: Consumer<ProfileProvider>(
        builder: (context, profile, child) {
          if (profile.userInfoModel == null) {
            return const AppLoading();
          }

          final user = profile.userInfoModel!;
          final imageUrl = ImageUrlHelper.resolve(
            user.image,
            Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.sellerImageUrl,
          ) ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.space16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(Dimensions.space20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            ColorResources.brandPrimary,
                            ColorResources.brandPrimaryDark,
                          ],
                        ),
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusLarge),
                        boxShadow: ThemeShadow.raised(context),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: Theme.of(context).highlightColor,
                              border:
                                  Border.all(color: Colors.white, width: 3),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: CustomImage(
                                width: 68,
                                height: 68,
                                image: imageUrl,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: Dimensions.space16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${user.fName ?? ''} ${user.lName ?? ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: ubuntuHeading.copyWith(
                                      color: Colors.white, fontSize: 19),
                                ),
                                const SizedBox(height: Dimensions.space4),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined,
                                        size: 14, color: Colors.white70),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        user.phone ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: ubuntuBody.copyWith(
                                            color: Colors.white
                                                .withOpacity(.9),
                                            fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: Colors.white.withOpacity(.18),
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) => const ProfileScreen())),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(Icons.edit_outlined,
                                    size: 20, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Dimensions.space16),
                    InfoItem(
                        icon: Images.totalEarnIcon,
                        title: 'withdrawable_balance',
                        amount: (user.wallet?.totalEarning ?? 0).toString(),
                        isMoney: true),
                    const SizedBox(height: Dimensions.space16),
                    const ThemeChanger(),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: Dimensions.space24,
                          bottom: Dimensions.space16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(getTranslated('app_version', context)!,
                              style: ubuntuCaption.copyWith(
                                  color:
                                      ColorResources.textSecondary(context))),
                          Padding(
                            padding: const EdgeInsets.only(
                                left: Dimensions.fontSizeExtraSmall),
                            child: Text(AppConstants.appVersion,
                                style: ubuntuCaption.copyWith(
                                    color: ColorResources.textSecondary(
                                        context))),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class InfoItem extends StatelessWidget {
  final String? icon;
  final String? title;
  final String? amount;
  final bool isMoney;
  const InfoItem(
      {Key? key, this.icon, this.title, this.amount, this.isMoney = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.space16),
      decoration: BoxDecoration(
        color: ColorResources.surface(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: ColorResources.border(context)),
        boxShadow: ThemeShadow.card(context),
      ),
      child: Row(
        children: [
          Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(Dimensions.space12),
              decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusDefault)),
              child: Image.asset(icon!, color: Colors.white)),
          const SizedBox(width: Dimensions.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated(title, context)!,
                  style: ubuntuCaption.copyWith(
                      color: ColorResources.textSecondary(context)),
                ),
                const SizedBox(height: Dimensions.space4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: !isMoney
                      ? Text(
                          amount!,
                          style: ubuntuHeading.copyWith(
                              color: ColorResources.textPrimary(context)),
                        )
                      : Text(
                          PriceConverter.convertPrice(
                              context, double.tryParse(amount ?? '0') ?? 0),
                          style: ubuntuHeading.copyWith(
                              color: ColorResources.textPrimary(context)),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
