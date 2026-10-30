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
import 'package:sixvalley_vendor_app/view/screens/home/home_page_screen.dart';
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
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    OrderService(context).start();

    _screens = [
      HomePageScreen(callback: () {
        setState(() {
          _setPage(1);
        });
      }),

      // const OrderScreen(),
      const MyBookingPage(),
      //   const RefundScreen(),
    ];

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
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_pageIndex != 0) {
          _setPage(0);
          return false;
        } else {
          return true;
        }
      },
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
          currentIndex: _pageIndex,
          type: BottomNavigationBarType.fixed,
          items: [
            _barItem(Images.order, getTranslated('My Booking', context), 0),
            _barItem(Images.menu, getTranslated('menu', context), 1)
          ],
          onTap: (int index) {
            if (index != 1) {
              setState(() {
                _setPage(index);
              });
            } else {
              showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (con) => const MenuBottomSheet());
            }
          },
        ),
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: 2,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return index == 0 ? const MyBookingPage() : const MenuBottomSheet();
          },
        ),
      ),
    );
  }

  // Widget build(BuildContext context) {
  //   return WillPopScope(
  //     onWillPop: () async {
  //       if (_pageIndex != 0) {
  //         _setPage(0);
  //         return false;
  //       } else {
  //         return true;
  //       }
  //     },
  //     child: Scaffold(
  //       key: _scaffoldKey,
  //       bottomNavigationBar: BottomNavigationBar(
  //         backgroundColor: Theme.of(context).highlightColor,
  //         selectedItemColor: Color(0xffFF3030),
  //         unselectedItemColor: ColorResources.hintTextColor,
  //         selectedFontSize: Dimensions.fontSizeSmall,
  //         unselectedFontSize: Dimensions.fontSizeSmall,
  //         selectedLabelStyle: robotoBold,
  //         showUnselectedLabels: true,
  //         currentIndex: _pageIndex,
  //         type: BottomNavigationBarType.fixed,
  //         items: [
  //           _barItem(Images.home, getTranslated('home', context), 0),
  //           // _barItem(Images.order, getTranslated('my_order', context), 1),
  //           _barItem(Images.order, getTranslated('My Booking', context), 1),
  //           //    _barItem(Images.refund, getTranslated('refund', context), 2),
  //           _barItem(Images.menu, getTranslated('menu', context), 2)
  //         ],
  //         onTap: (int index) {
  //           if (index != 2) {
  //             setState(() {
  //               _setPage(index);
  //             });
  //           } else {
  //             showModalBottomSheet(
  //                 context: context,
  //                 isScrollControlled: true,
  //                 backgroundColor: Colors.transparent,
  //                 builder: (con) => const MenuBottomSheet());
  //           }
  //         },
  //       ),
  //       body: PageView.builder(
  //         controller: _pageController,
  //         itemCount: _screens.length,
  //         physics: const NeverScrollableScrollPhysics(),
  //         itemBuilder: (context, index) {
  //           return _screens[index];
  //         },
  //       ),
  //     ),
  //   );
  // }

  BottomNavigationBarItem _barItem(String icon, String? label, int index) {
    final bool selected = index == _pageIndex;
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
            )),
      ),
      label: label,
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }
}
