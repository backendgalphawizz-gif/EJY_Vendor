import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/base/custom_bottom_sheet.dart';
import 'package:sixvalley_vendor_app/view/screens/notification/notification_screen.dart';

class MenuNotificationItem {
  static CustomBottomSheet build(BuildContext context) {
    return CustomBottomSheet(
      image: Images.alarm,
      title: getTranslated('notifications', context) ?? 'Notifications',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationScreen()),
      ),
    );
  }
}
