import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: getTranslated('privacy_policy', context),
          ),
          Expanded(
            child: Consumer<SplashProvider>(
              builder: (context, splash, _) {
                if (_isLoading && splash.configModel == null) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  );
                }

                final content = splash.configModel?.privacyPolicy?.trim();
                if (content == null || content.isEmpty) {
                  return const NoDataScreen();
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(
                            Dimensions.paddingSizeDefault),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.85),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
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
                                    style: titilliumBold.copyWith(
                                      color: Colors.white,
                                      fontSize: Dimensions.fontSizeLarge,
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
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(
                            Dimensions.paddingSizeDefault),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Html(
                          data: content,
                          style: {
                            'body': Style(
                              margin: Margins.zero,
                              padding: HtmlPaddings.zero,
                              fontSize: FontSize(Dimensions.fontSizeDefault),
                              lineHeight: const LineHeight(1.6),
                              color: Theme.of(context).textTheme.bodyLarge?.color,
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
