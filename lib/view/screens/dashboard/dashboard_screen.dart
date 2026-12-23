import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/app_update_helper.dart';
import 'package:sixvalley_vendor_app/helper/network_info.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/menu_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_service.dart';

import '../Subcriptionplans/MyBooking.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    NetworkInfo.checkConnectivity(context);

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateHelper.checkForUpdate(context);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      AppUpdateHelper.checkForUpdate(context);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    OrderService(context).stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        key: _scaffoldKey,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
                top: BorderSide(color: ColorResources.border(context))),
          ),
          child: BottomNavigationBar(
            elevation: 0,
            backgroundColor: ColorResources.surface(context),
            selectedItemColor: Theme.of(context).primaryColor,
            unselectedItemColor: ColorResources.textSecondary(context),
            selectedFontSize: Dimensions.fontSizeSmall,
            unselectedFontSize: Dimensions.fontSizeSmall,
            selectedLabelStyle: robotoMedium,
            unselectedLabelStyle: robotoRegular,
            showUnselectedLabels: true,
            currentIndex: 0,
            type: BottomNavigationBarType.fixed,
            items: [
              _barItem(Images.order, getTranslated('My Booking', context), 0),
              _barItem(Images.menu, getTranslated('menu', context), 1),
            ],
            onTap: (int index) {
              if (index == 1) {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (con) => const MenuBottomSheet(),
                );
              }
            },
          ),
        ),
        body: const MyBookingPage(),
      ),
    );
  }

  BottomNavigationBarItem _barItem(String icon, String? label, int index) {
    final bool selected = index == 0;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: Dimensions.space4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? ColorResources.primaryTint(context)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusPill),
        ),
        child: SizedBox(
          width: Dimensions.iconSizeMedium,
          height: Dimensions.iconSizeMedium,
          child: Image.asset(
            icon,
            color: selected
                ? Theme.of(context).primaryColor
                : ColorResources.textSecondary(context),
          ),
        ),
      ),
      label: label,
    );
  }
}
