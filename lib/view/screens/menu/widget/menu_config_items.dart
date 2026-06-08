import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/config_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/base/custom_bottom_sheet.dart';
import 'package:sixvalley_vendor_app/view/screens/more/config_faq_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/more/config_privacy_policy_screen.dart';

class MenuConfigItems {
  static List<CustomBottomSheet> build(BuildContext context) {
    final config =
        Provider.of<SplashProvider>(context, listen: false).configModel;
    final items = <CustomBottomSheet>[];

    if (_hasPrivacyPolicy(config)) {
      items.add(
        CustomBottomSheet(
          image: Images.privacyPolicy,
          title: getTranslated('privacy_policy', context),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ConfigPrivacyPolicyScreen(),
            ),
          ),
        ),
      );
    }

    if (_hasFaq(config)) {
      items.add(
        CustomBottomSheet(
          image: Images.aboutUs,
          title: getTranslated('faq', context) ?? 'FAQ',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ConfigFaqScreen(),
            ),
          ),
        ),
      );
    }

    return items;
  }

  static bool _hasPrivacyPolicy(ConfigModel? config) {
    return config?.privacyPolicy?.trim().isNotEmpty ?? false;
  }

  static bool _hasFaq(ConfigModel? config) {
    final list = config?.faq;
    if (list == null || list.isEmpty) return false;
    return list.any((item) => item.status == null || item.status == 1);
  }
}
