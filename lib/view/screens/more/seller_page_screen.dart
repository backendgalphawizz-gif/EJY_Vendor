import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_page_model.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';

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
      body: Column(
        children: [
          CustomAppBar(title: _displayTitle),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(
                              Dimensions.paddingSizeDefault),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(
                                  height: Dimensions.paddingSizeDefault),
                              ElevatedButton(
                                onPressed: _loadPage,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeSmall,
                            vertical: Dimensions.paddingSizeDefault,
                          ),
                          child: (_page?.content?.trim().isNotEmpty ?? false)
                              ? Html(data: _page!.content)
                              : Text(
                                  'No content available.',
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
