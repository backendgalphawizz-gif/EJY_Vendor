import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/provider/cart_provider.dart';
import 'package:sixvalley_vendor_app/provider/delivery_man_provider.dart';
import 'package:sixvalley_vendor_app/provider/bottom_menu_provider.dart';
import 'package:sixvalley_vendor_app/provider/product_provider.dart';
import 'package:sixvalley_vendor_app/provider/product_review_provider.dart';
import 'package:sixvalley_vendor_app/provider/theme_provider.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final Function? onBackPressed;
  final Function? filter;
  final Function? switchAction;
  final bool isAction;
  final bool isSwitch;
  final bool isCart;
  final bool activeProduct;
  final bool activeDelivery;
  final bool productSwitch;
  final bool reviewSwitch;
  final int? index;
  final bool isTooltip;
  final Widget? widget;
  final String? headerLogo;
  final Widget? trailing;
  const CustomAppBar(
      {Key? key,
      required this.title,
      this.isBackButtonExist = true,
      this.onBackPressed,
      this.isAction = false,
      this.filter,
      this.isSwitch = false,
      this.switchAction,
      this.isCart = false,
      this.activeProduct = false,
      this.productSwitch = false,
      this.activeDelivery = false,
      this.reviewSwitch = false,
      this.index,
      this.isTooltip = false,
      this.widget,
      this.headerLogo,
      this.trailing})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: Container(
        decoration: BoxDecoration(boxShadow: [
          BoxShadow(
            color: Provider.of<ThemeProvider>(context, listen: false).darkTheme
                ? Colors.transparent
                : Colors.black.withOpacity(.06),
            offset: const Offset(0, 2.0),
            blurRadius: 8.0,
          )
        ]),
        child: AppBar(
          toolbarHeight: Dimensions.appBarHeight,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          shadowColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
          actionsIconTheme: const IconThemeData(color: Colors.white),
          titleSpacing: isBackButtonExist ? 0 : Dimensions.space16,
          leadingWidth: headerLogo != null && !isBackButtonExist ? 120 : null,
          title: headerLogo != null
              ? const SizedBox.shrink()
              : Text(title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ubuntuTitle.copyWith(
                      fontSize: Dimensions.fontSizeLarge + 1,
                      color: Colors.white)),
          centerTitle: headerLogo == null,
          leading: isBackButtonExist
              ? IconButton(
                  splashRadius: 22,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: Dimensions.iconSizeMedium, color: Colors.white),
                  onPressed: () => onBackPressed != null
                      ? onBackPressed!()
                      : Navigator.pop(context))
              : headerLogo != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: Dimensions.space16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Image.asset(
                          headerLogo!,
                          height: 34,
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  : IconButton(
                      icon: Image.asset(
                        Images.logo,
                        scale: 5,
                      ),
                      onPressed: () {},
                    ),
          backgroundColor: Theme.of(context).primaryColor,
          elevation: 0,
          actions: [
            if (trailing != null) trailing!,
            if (isAction)
              isSwitch
                  ? Consumer<ProductProvider>(
                      builder: (context, details, _) {
                      return Consumer<DeliveryManProvider>(
                          builder: (context, delivery, _) {
                        return Consumer<ProductReviewProvider>(
                            builder: (context, productReview, _) {
                          return Padding(
                            padding: const EdgeInsets.all(
                                Dimensions.paddingSizeSmall),
                            child: FlutterSwitch(
                                width: 40,
                                height: 22,
                                toggleSize: 18,
                                padding: 2,
                                value: productSwitch
                                    ? details.productDetails?.status == 1
                                    : reviewSwitch
                                        ? productReview.reviewList[index!]
                                                .status ==
                                            1
                                        : delivery.deliveryManDetails
                                                ?.deliveryMan?.isActive ==
                                            1,
                                onToggle:
                                    switchAction as void Function(bool)),
                          );
                        });
                      });
                    })
                  : isCart
                      ? Consumer<CartProvider>(
                          builder: (context, cartController, _) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: IconButton(
                              onPressed: () {
                                Provider.of<BottomMenuController>(context,
                                        listen: false)
                                    .selectHomePage();
                              },
                              icon: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Image.asset(
                                    Images.cart,
                                    height: Dimensions.iconSizeDefault,
                                    width: Dimensions.iconSizeDefault,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  Positioned(
                                    top: -4,
                                    right: -4,
                                    child: CircleAvatar(
                                      radius: 7,
                                      backgroundColor: Colors.green,
                                      child: Text(
                                          '${cartController.customerCartList.isNotEmpty ? cartController.customerCartList[cartController.customerIndex].cart!.length : 0}',
                                          style: robotoRegular.copyWith(
                                              color: Theme.of(context)
                                                  .cardColor,
                                              fontSize: Dimensions
                                                  .fontSizeSmall)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        })
                      : isTooltip
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      Dimensions.paddingSizeDefault),
                              child: widget,
                            )
                          : const SizedBox(),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize =>
      const Size(double.maxFinite, Dimensions.appBarHeight);
}
