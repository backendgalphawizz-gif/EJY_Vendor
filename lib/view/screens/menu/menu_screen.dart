import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_bottom_sheet.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/app_token_data.dart';
import 'package:sixvalley_vendor_app/view/screens/addProduct/add_product_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/inbox_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/coupon/widget/coupon_list_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/nav_bar_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/delivery/delivery_man_setup.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/widget/sign_out_confirmation_dialog.dart';
import 'package:sixvalley_vendor_app/view/screens/more/seller_page_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/product/product_list_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_view_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/review/product_review_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/settings/setting_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/shop/shop_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/wallet_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/bank_info/bank_info_view.dart';

import '../Service/manage_Service.dart';
import '../kyc/kycscreen.dart';
import 'widget/menu_config_items.dart';
import 'widget/menu_notification_item.dart';

class MenuBottomSheet extends StatefulWidget {
  const MenuBottomSheet({Key? key}) : super(key: key);

  @override
  State<MenuBottomSheet> createState() => _MenuBottomSheetState();
}

class _MenuBottomSheetState extends State<MenuBottomSheet> {
  String userType = '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final splash = Provider.of<SplashProvider>(context, listen: false);
      if (splash.configModel == null) {
        await splash.initConfig();
        if (mounted) setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: MyToken.getUserType(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            userType = snapshot.data.toString();
            List<CustomBottomSheet> activateMenu = userType == 'goods'
                ? [
                    CustomBottomSheet(
                        image: Provider.of<ProfileProvider>(context,
                                        listen: false)
                                    .userInfoModel ==
                                null
                            ? "https://placehold.co/600x400"
                            : '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/'
                                '${Provider.of<ProfileProvider>(context, listen: false).userInfoModel!.image}',
                        isProfile: true,
                        title: getTranslated('profile', context),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ProfileScreenView()))),

                    CustomBottomSheet(
                        image: Images.myShop,
                        title: getTranslated('my_shop', context),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ShopScreen()))),
                    // CustomBottomSheet(
                    //     image: Images.kyc,
                    //     title: "KYC",
                    //     onTap: () => Navigator.push(
                    //         context, MaterialPageRoute(builder: (_) => KYCScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.addProduct,
                    //     title: getTranslated('add_product', context),
                    //     onTap: () => Navigator.push(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (_) => const AddProductScreen()))),
                    // CustomBottomSheet(
                    //     image: Images.addProduct,
                    //     title: getTranslated('Manage_Services', context),
                    //     onTap: () => Navigator.push(context,
                    //         MaterialPageRoute(builder: (_) => ManageServicesScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.productIconPp,
                    //     title: getTranslated('products', context),
                    //     onTap: () => Navigator.push(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (_) =>
                    //                 const ProductListMenuScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.reviewIcon,
                    //     title: getTranslated('reviews', context),
                    //     onTap: () => Navigator.push(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (_) => const ProductReview()))),
                    //
                    // CustomBottomSheet(image: Images.couponIcon, title: getTranslated('coupons', context),
                    //     onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const CouponListScreen()))),
                    //
                    // if (Provider.of<SplashProvider>(context, listen: false)
                    //         .configModel!
                    //         .shippingMethod ==
                    //     'sellerwise_shipping')
                    //   CustomBottomSheet(
                    //       image: Images.deliveryManIcon,
                    //       title: getTranslated('deliveryman', context),
                    //       onTap: () => Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //               builder: (_) => const DeliveryManSetupScreen()))),

                    // if (Provider.of<SplashProvider>(context, listen: false)
                    //         .configModel!
                    //         .posActive ==
                    //     1)
                    //   CustomBottomSheet(
                    //       image: Images.pos,
                    //       title: getTranslated('pos', context),
                    //       onTap: () => Navigator.push(context,
                    //           MaterialPageRoute(builder: (_) => const NavBarScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.settings,
                    //     title: getTranslated('settings', context),
                    //     onTap: () => Navigator.push(context,
                    //         MaterialPageRoute(builder: (_) => const SettingsScreen()))),

                    CustomBottomSheet(
                        image: Images.wallet,
                        title: getTranslated('wallet', context),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const WalletScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.message,
                    //     title: getTranslated('message', context),
                    //     onTap: () => Navigator.push(
                    //         context, MaterialPageRoute(builder: (_) => const InboxScreen()))),

                    // CustomBottomSheet(
                    //     image: Images.bankingInfo,
                    //     title: getTranslated('bank_info', context),
                    //     onTap: () => Navigator.push(context,
                    //         MaterialPageRoute(builder: (_) => const BankInfoView()))),

                    CustomBottomSheet(
                        image: Images.termsAndCondition,
                        title: getTranslated('terms_and_condition', context),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SellerPageScreen(
                                      pageUri:
                                          AppConstants.termsConditionPageUri,
                                      fallbackTitle: getTranslated(
                                          'terms_and_condition', context),
                                    )))),

                    CustomBottomSheet(
                        image: Images.aboutUs,
                        title: getTranslated('about_us', context),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SellerPageScreen(
                                      pageUri: AppConstants.aboutUsPageUri,
                                      fallbackTitle:
                                          getTranslated('about_us', context),
                                    )))),

                    // CustomBottomSheet(
                    //     image: Images.privacyPolicy,
                    //     title: getTranslated('privacy_policy', context),
                    //     onTap: () => Navigator.push(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (_) => HtmlViewScreen(
                    //                 title: getTranslated('privacy_policy', context),
                    //                 url: Provider.of<SplashProvider>(context, listen: false)
                    //                     .configModel!
                    //                     .privacyPolicy)))),
                    //
                    // if (Provider.of<SplashProvider>(context, listen: false)
                    //         .configModel!
                    //         .refundPolicy!
                    //         .status ==
                    //     1)
                    //   CustomBottomSheet(
                    //       image: Images.refundPolicy,
                    //       title: getTranslated('refund_policy', context),
                    //       onTap: () => Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //               builder: (_) => HtmlViewScreen(
                    //                   title: getTranslated('refund_policy', context),
                    //                   url: Provider.of<SplashProvider>(context, listen: false)
                    //                       .configModel!
                    //                       .refundPolicy!
                    //                       .content)))),
                    //
                    // if (Provider.of<SplashProvider>(context, listen: false)
                    //         .configModel!
                    //         .returnPolicy!
                    //         .status ==
                    //     1)
                    //   CustomBottomSheet(
                    //       image: Images.returnPolicy,
                    //       title: getTranslated('return_policy', context),
                    //       onTap: () => Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //               builder: (_) => HtmlViewScreen(
                    //                   title: getTranslated('return_policy', context),
                    //                   url: Provider.of<SplashProvider>(context, listen: false)
                    //                       .configModel!
                    //                       .returnPolicy!
                    //                       .content)))),
                    //
                    // if (Provider.of<SplashProvider>(context, listen: false)
                    //         .configModel!
                    //         .cancellationPolicy!
                    //         .status ==
                    //     1)
                    //   CustomBottomSheet(
                    //       image: Images.cPolicy,
                    //       title: getTranslated('cancellation_policy', context),
                    //       onTap: () => Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //               builder: (_) => HtmlViewScreen(
                    //                   title: getTranslated('cancellation_policy', context),
                    //                   url: Provider.of<SplashProvider>(context, listen: false)
                    //                       .configModel!
                    //                       .returnPolicy!
                    //                       .content)                                    )))),

                    ...MenuConfigItems.build(context),

                    // MenuNotificationItem.build(context),

                    CustomBottomSheet(
                        image: Images.logOut,
                        title: getTranslated('logout', context),
                        onTap: () => showCupertinoModalPopup(
                            context: context,
                            builder: (_) => const SignOutConfirmationDialog())),
                  ]
                : userType == 'service'
                    ? [
                        CustomBottomSheet(
                            image: Provider.of<ProfileProvider>(context,
                                            listen: false)
                                        .userInfoModel ==
                                    null
                                ? "https://placehold.co/600x400"
                                : '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/'
                                    '${Provider.of<ProfileProvider>(context, listen: false).userInfoModel!.image}',
                            isProfile: true,
                            title: getTranslated('profile', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const ProfileScreenView()))),

                        CustomBottomSheet(
                            image: Images.myShop,
                            title: getTranslated('my_shop', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const ShopScreen()))),

                        CustomBottomSheet(
                            image: Images.addProduct,
                            title: getTranslated('Manage_Services', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ManageServicesScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.reviewIcon,
                        //     title: getTranslated('reviews', context),
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //             builder: (_) => const ProductReview()))),

                        CustomBottomSheet(
                            image: Images.wallet,
                            title: getTranslated('wallet', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const WalletScreen()))),

                        CustomBottomSheet(
                            image: Images.termsAndCondition,
                            title:
                                getTranslated('terms_and_condition', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SellerPageScreen(
                                          pageUri: AppConstants
                                              .termsConditionPageUri,
                                          fallbackTitle: getTranslated(
                                              'terms_and_condition', context),
                                        )))),

                        CustomBottomSheet(
                            image: Images.aboutUs,
                            title: getTranslated('about_us', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SellerPageScreen(
                                          pageUri: AppConstants.aboutUsPageUri,
                                          fallbackTitle: getTranslated(
                                              'about_us', context),
                                        )))),

                        ...MenuConfigItems.build(context),

                        // MenuNotificationItem.build(context),

                        CustomBottomSheet(
                            image: Images.logOut,
                            title: getTranslated('logout', context),
                            onTap: () => showCupertinoModalPopup(
                                context: context,
                                builder: (_) =>
                                    const SignOutConfirmationDialog())),

                        // CustomBottomSheet(image: Images.appInfo, title: 'v - ${AppConstants.appVersion}',
                        //     onTap: (){}),
                      ]
                    : [
                        CustomBottomSheet(
                            image: Provider.of<ProfileProvider>(context,
                                            listen: false)
                                        .userInfoModel ==
                                    null
                                ? "https://placehold.co/600x400"
                                : '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/'
                                    '${Provider.of<ProfileProvider>(context, listen: false).userInfoModel!.image}',
                            isProfile: true,
                            title: getTranslated('profile', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const ProfileScreenView()))),

                        CustomBottomSheet(
                            image: Images.myShop,
                            title: getTranslated('my_shop', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const ShopScreen()))),
                        // CustomBottomSheet(
                        //     image: Images.kyc,
                        //     title: "KYC",
                        //     onTap: () => Navigator.push(
                        //         context, MaterialPageRoute(builder: (_) => KYCScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.addProduct,
                        //     title: getTranslated('add_product', context),
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //             builder: (_) => const AddProductScreen()))),
                        CustomBottomSheet(
                            image: Images.addProduct,
                            title: getTranslated('Manage_Services', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ManageServicesScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.productIconPp,
                        //     title: getTranslated('products', context),
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //             builder: (_) =>
                        //                 const ProductListMenuScreen()))),
                        //
                        // CustomBottomSheet(
                        //     image: Images.reviewIcon,
                        //     title: getTranslated('reviews', context),
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //             builder: (_) => const ProductReview()))),
                        //
                        // CustomBottomSheet(image: Images.couponIcon, title: getTranslated('coupons', context),
                        //     onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const CouponListScreen()))),
                        //
                        // if (Provider.of<SplashProvider>(context, listen: false)
                        //         .configModel!
                        //         .shippingMethod ==
                        //     'sellerwise_shipping')
                        //   CustomBottomSheet(
                        //       image: Images.deliveryManIcon,
                        //       title: getTranslated('deliveryman', context),
                        //       onTap: () => Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => const DeliveryManSetupScreen()))),

                        // if (Provider.of<SplashProvider>(context, listen: false)
                        //         .configModel!
                        //         .posActive ==
                        //     1)
                        //   CustomBottomSheet(
                        //       image: Images.pos,
                        //       title: getTranslated('pos', context),
                        //       onTap: () => Navigator.push(context,
                        //           MaterialPageRoute(builder: (_) => const NavBarScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.settings,
                        //     title: getTranslated('settings', context),
                        //     onTap: () => Navigator.push(context,
                        //         MaterialPageRoute(builder: (_) => const SettingsScreen()))),

                        CustomBottomSheet(
                            image: Images.wallet,
                            title: getTranslated('wallet', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const WalletScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.message,
                        //     title: getTranslated('message', context),
                        //     onTap: () => Navigator.push(
                        //         context, MaterialPageRoute(builder: (_) => const InboxScreen()))),

                        // CustomBottomSheet(
                        //     image: Images.bankingInfo,
                        //     title: getTranslated('bank_info', context),
                        //     onTap: () => Navigator.push(context,
                        //         MaterialPageRoute(builder: (_) => const BankInfoView()))),

                        CustomBottomSheet(
                            image: Images.termsAndCondition,
                            title:
                                getTranslated('terms_and_condition', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SellerPageScreen(
                                          pageUri: AppConstants
                                              .termsConditionPageUri,
                                          fallbackTitle: getTranslated(
                                              'terms_and_condition', context),
                                        )))),

                        CustomBottomSheet(
                            image: Images.aboutUs,
                            title: getTranslated('about_us', context),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SellerPageScreen(
                                          pageUri: AppConstants.aboutUsPageUri,
                                          fallbackTitle: getTranslated(
                                              'about_us', context),
                                        )))),

                        // CustomBottomSheet(
                        //     image: Images.privacyPolicy,
                        //     title: getTranslated('privacy_policy', context),
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //             builder: (_) => HtmlViewScreen(
                        //                 title: getTranslated('privacy_policy', context),
                        //                 url: Provider.of<SplashProvider>(context, listen: false)
                        //                     .configModel!
                        //                     .privacyPolicy)))),
                        //
                        // if (Provider.of<SplashProvider>(context, listen: false)
                        //         .configModel!
                        //         .refundPolicy!
                        //         .status ==
                        //     1)
                        //   CustomBottomSheet(
                        //       image: Images.refundPolicy,
                        //       title: getTranslated('refund_policy', context),
                        //       onTap: () => Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => HtmlViewScreen(
                        //                   title: getTranslated('refund_policy', context),
                        //                   url: Provider.of<SplashProvider>(context, listen: false)
                        //                       .configModel!
                        //                       .refundPolicy!
                        //                       .content)))),
                        //
                        // if (Provider.of<SplashProvider>(context, listen: false)
                        //         .configModel!
                        //         .returnPolicy!
                        //         .status ==
                        //     1)
                        //   CustomBottomSheet(
                        //       image: Images.returnPolicy,
                        //       title: getTranslated('return_policy', context),
                        //       onTap: () => Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => HtmlViewScreen(
                        //                   title: getTranslated('return_policy', context),
                        //                   url: Provider.of<SplashProvider>(context, listen: false)
                        //                       .configModel!
                        //                       .returnPolicy!
                        //                       .content)))),
                        //
                        // if (Provider.of<SplashProvider>(context, listen: false)
                        //         .configModel!
                        //         .cancellationPolicy!
                        //         .status ==
                        //     1)
                        //   CustomBottomSheet(
                        //       image: Images.cPolicy,
                        //       title: getTranslated('cancellation_policy', context),
                        //       onTap: () => Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => HtmlViewScreen(
                        //                   title: getTranslated('cancellation_policy', context),
                        //                   url: Provider.of<SplashProvider>(context, listen: false)
                        //                       .configModel!
                        //                       .returnPolicy!
                        //                       .content                                        )))),

                        ...MenuConfigItems.build(context),

                        // MenuNotificationItem.build(context),

                        CustomBottomSheet(
                            image: Images.logOut,
                            title: getTranslated('logout', context),
                            onTap: () => showCupertinoModalPopup(
                                context: context,
                                builder: (_) =>
                                    const SignOutConfirmationDialog())),

                        // CustomBottomSheet(image: Images.appInfo, title: 'v - ${AppConstants.appVersion}',
                        //     onTap: (){}),
                      ];
            final double width = MediaQuery.of(context).size.width;
            final int columns = width >= 900
                ? 6
                : width >= 600
                    ? 5
                    : 4;
            return _sheetFrame(
              context,
              child: Consumer<ProfileProvider>(
                  builder: (context, profileProvider, child) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                      Dimensions.space4, Dimensions.space16, Dimensions.space16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: columns,
                    crossAxisSpacing: Dimensions.space8 + 2,
                    mainAxisSpacing: Dimensions.space8 + 2,
                    childAspectRatio: 0.86,
                    children: activateMenu,
                  ),
                );
              }),
            );
          } else {
            return _sheetFrame(
              context,
              child: const AppLoading(
                  padding: EdgeInsets.symmetric(vertical: Dimensions.space32)),
            );
          }
        });
  }

  Widget _sheetFrame(BuildContext context, {required Widget child}) {
    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: ColorResources.getHomeBg(context),
        borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: Dimensions.space12, bottom: Dimensions.space8),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ColorResources.textSecondary(context)
                          .withOpacity(.35),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusPill),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Dimensions.space20,
                    Dimensions.space4, Dimensions.space8, Dimensions.space8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        getTranslated('menu', context) ?? 'Menu',
                        style: ubuntuTitle.copyWith(
                            color: ColorResources.textPrimary(context)),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded,
                          color: ColorResources.textSecondary(context)),
                    ),
                  ],
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
