import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';

class ConfigPrivacyPolicyScreen extends StatefulWidget {
  const ConfigPrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  State<ConfigPrivacyPolicyScreen> createState() =>
      _ConfigPrivacyPolicyScreenState();
}

class _ConfigPrivacyPolicyScreenState extends State<ConfigPrivacyPolicyScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureConfig());
  }

  Future<void> _ensureConfig() async {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    if (splash.configModel?.privacyPolicy?.trim().isNotEmpty ?? false) {
      return;
    }
    setState(() => _isLoading = true);
    await splash.initConfig();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      body: Column(
        children: [
          CustomAppBar(
            title: getTranslated('privacy_policy', context),
          ),
          Expanded(
            child: Consumer<SplashProvider>(
              builder: (context, splash, _) {
                if (_isLoading && splash.configModel == null) {
                  return const AppLoading();
                }

                final content = splash.configModel?.privacyPolicy?.trim();
                if (content == null || content.isEmpty) {
                  return const NoDataScreen(icon: Icons.privacy_tip_outlined);
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(Dimensions.space16),
                  child: Center(
                    child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.space16),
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
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                Images.privacyPolicy,
                                width: 32,
                                height: 32,
                              ),
                            ),
                            const SizedBox(
                                width: Dimensions.paddingSizeDefault),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    getTranslated('privacy_policy', context) ??
                                        'Privacy Policy',
                                    style: ubuntuTitle.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeExtraSmall),
                                  Text(
                                    AppConstants.companyName,
                                    style: robotoRegular.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.space16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.space16),
                        decoration: BoxDecoration(
                          color: ColorResources.surface(context),
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusLarge),
                          border:
                              Border.all(color: ColorResources.border(context)),
                          boxShadow: ThemeShadow.card(context),
                        ),
                        child: Html(
                          data: content,
                          style: {
                            'body': Style(
                              margin: Margins.zero,
                              padding: HtmlPaddings.zero,
                              fontSize: FontSize(Dimensions.fontSizeDefault),
                              lineHeight: const LineHeight(1.6),
                              color: ColorResources.textPrimary(context),
                            ),
                            'p': Style(
                              margin: Margins.only(bottom: 12),
                            ),
                            'strong': Style(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).primaryColor,
                            ),
                            'li': Style(
                              margin: Margins.only(bottom: 8),
                            ),
                          },
                        ),
                      ),
                    ],
                  ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
