import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_page_model.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_error_state.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';

class SellerPageScreen extends StatefulWidget {
  final String pageUri;
  final String? fallbackTitle;

  const SellerPageScreen({
    Key? key,
    required this.pageUri,
    this.fallbackTitle,
  }) : super(key: key);

  @override
  State<SellerPageScreen> createState() => _SellerPageScreenState();
}

class _SellerPageScreenState extends State<SellerPageScreen> {
  SellerPageModel? _page;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? '';
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${widget.pageUri}'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final page = SellerPageModel.parse(decoded);
        setState(() {
          _page = page;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load page (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load page';
        _isLoading = false;
      });
    }
  }

  String? get _displayTitle =>
      (_page?.title?.trim().isNotEmpty ?? false)
          ? _page!.title
          : widget.fallbackTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      body: Column(
        children: [
          CustomAppBar(title: _displayTitle),
          Expanded(
            child: _isLoading
                ? const AppLoading()
                : _error != null
                    ? AppErrorState(
                        title: _error!,
                        retryText: 'Retry',
                        onRetry: _loadPage,
                      )
                    : (_page?.content?.trim().isNotEmpty ?? false)
                        ? SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding:
                                const EdgeInsets.all(Dimensions.space16),
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 720),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(
                                      Dimensions.space16),
                                  decoration: BoxDecoration(
                                    color: ColorResources.surface(context),
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusLarge),
                                    border: Border.all(
                                        color: ColorResources.border(context)),
                                    boxShadow: ThemeShadow.card(context),
                                  ),
                                  child: Html(
                                    data: _page!.content,
                                    style: {
                                      'body': Style(
                                        margin: Margins.zero,
                                        padding: HtmlPaddings.zero,
                                        fontSize: FontSize(
                                            Dimensions.fontSizeDefault),
                                        lineHeight: const LineHeight(1.6),
                                        color:
                                            ColorResources.textPrimary(context),
                                      ),
                                    },
                                  ),
                                ),
                              ),
                            ),
                          )
                        : const NoDataScreen(
                            message: 'No content available.',
                            icon: Icons.article_outlined,
                          ),
          ),
        ],
      ),
    );
  }
}
