import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/network_info.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/home/home_page_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/menu_screen.dart';

import '../Subcriptionplans/MyBooking.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();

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
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor:
              Theme.of(context).bottomNavigationBarTheme.backgroundColor ??
                  Colors.white,
          selectedItemColor:
              Theme.of(context).bottomNavigationBarTheme.selectedItemColor ??
                  Theme.of(context).primaryColor,
          unselectedItemColor:
              Theme.of(context).bottomNavigationBarTheme.unselectedItemColor ??
                  ColorResources.hintTextColor,
          selectedFontSize: Dimensions.fontSizeSmall,
          unselectedFontSize: Dimensions.fontSizeSmall,
          selectedLabelStyle: robotoBold,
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
    return BottomNavigationBarItem(
      icon: Padding(
        padding:
            const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
                width: index == _pageIndex
                    ? Dimensions.iconSizeLarge
                    : Dimensions.iconSizeMedium,
                child: Image.asset(
                  icon,
                  color: index == _pageIndex
                      ? Color(0xffFF3030)
                      : ColorResources.hintTextColor,
                )),
          ],
        ),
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
