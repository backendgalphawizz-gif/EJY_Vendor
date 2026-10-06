import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/config_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';

class ConfigFaqScreen extends StatefulWidget {
  const ConfigFaqScreen({Key? key}) : super(key: key);

  @override
  State<ConfigFaqScreen> createState() => _ConfigFaqScreenState();
}

class _ConfigFaqScreenState extends State<ConfigFaqScreen> {
  bool _isLoading = false;
  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureConfig());
  }

  Future<void> _ensureConfig() async {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    if (_activeFaqs(splash.configModel).isNotEmpty) return;
    setState(() => _isLoading = true);
    await splash.initConfig();
    if (mounted) setState(() => _isLoading = false);
  }

  List<Faq> _activeFaqs(ConfigModel? config) {
    final list = config?.faq;
    if (list == null || list.isEmpty) return [];
    final active = list
        .where((item) => item.status == null || item.status == 1)
        .toList();
    active.sort((Faq a, Faq b) =>
        (a.ranking ?? 999).compareTo(b.ranking ?? 999));
    return active;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      body: Column(
        children: [
          CustomAppBar(title: getTranslated('faq', context) ?? 'FAQ'),
          Expanded(
            child: Consumer<SplashProvider>(
              builder: (context, splash, _) {
                if (_isLoading && splash.configModel == null) {
                  return const AppLoading();
                }

                final faqs = _activeFaqs(splash.configModel);
                if (faqs.isEmpty) {
                  return const NoDataScreen(icon: Icons.quiz_outlined);
                }

                return Center(
                  child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(Dimensions.space16),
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
                              Images.aboutUs,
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
                                  getTranslated('faq', context) ??
                                      'Frequently Asked Questions',
                                  style: ubuntuTitle.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(
                                    height: Dimensions.paddingSizeExtraSmall),
                                Text(
                                  '${faqs.length} ${getTranslated('questions', context) ?? 'questions'}',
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
                    ...List.generate(faqs.length, (index) {
                      final faq = faqs[index];
                      final isExpanded = _expandedIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(
                            bottom: Dimensions.paddingSizeSmall),
                        child: Material(
                          color: ColorResources.surface(context),
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusLarge),
                          elevation: 0,
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusLarge),
                            onTap: () => setState(() {
                              _expandedIndex =
                                  isExpanded ? null : index;
                            }),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusLarge),
                                border: Border.all(
                                  color: isExpanded
                                      ? Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.35)
                                      : ColorResources.border(context),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        Dimensions.paddingSizeDefault),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '${index + 1}',
                                            style: robotoBold.copyWith(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                            width: Dimensions
                                                .paddingSizeSmall),
                                        Expanded(
                                          child: Text(
                                            faq.question?.trim() ?? '',
                                            style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeDefault,
                                              color: ColorResources
                                                  .textPrimary(context),
                                            ),
                                          ),
                                        ),
                                        AnimatedRotation(
                                          turns: isExpanded ? 0.5 : 0,
                                          duration: const Duration(
                                              milliseconds: 200),
                                          child: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color:
                                                Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isExpanded)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        Dimensions.paddingSizeDefault,
                                        0,
                                        Dimensions.paddingSizeDefault,
                                        Dimensions.paddingSizeDefault,
                                      ),
                                      child: _FaqAnswer(answer: faq.answer),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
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

class _FaqAnswer extends StatelessWidget {
  final String? answer;

  const _FaqAnswer({required this.answer});

  @override
  Widget build(BuildContext context) {
    final text = answer?.trim() ?? '';
    if (text.isEmpty) {
      return Text(
        getTranslated('no_answer_available', context) ??
            'No answer available.',
        style: robotoRegular.copyWith(
          color: ColorResources.textSecondary(context),
          fontSize: Dimensions.fontSizeSmall,
        ),
      );
    }

    if (text.contains('<')) {
      return Html(
        data: text,
        style: {
          'body': Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            fontSize: FontSize(Dimensions.fontSizeDefault),
            lineHeight: const LineHeight(1.55),
            color: ColorResources.textSecondary(context),
          ),
        },
      );
    }

    return Text(
      text,
      style: robotoRegular.copyWith(
        color: ColorResources.textSecondary(context),
        fontSize: Dimensions.fontSizeDefault,
        height: 1.55,
      ),
    );
  }
}
