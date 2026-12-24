import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/model/response/fund_transaction_model.dart';
import '../../../../data/repository/transaction_repo.dart';
import '../../../../helper/date_converter.dart';
import '../../../../helper/price_converter.dart';
import '../../../../provider/transaction_provider.dart';
import '../../../../utill/app_constants.dart';
import '../../../../utill/color_resources.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';
import '../../../base/app_loading.dart';
import '../../../base/custom_app_bar.dart';
import '../../../base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paged_list_view.dart';
import '../../../base/status_chip.dart';

class FundTransactionScreen extends StatefulWidget {
  FundTransactionScreen();

  @override
  State<FundTransactionScreen> createState() => _FundTransactionScreenState();
}

class _FundTransactionScreenState extends State<FundTransactionScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTransaction();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: const CustomAppBar(
        title: 'Fund Request History',
        isBackButtonExist: true,
      ),
      body: isLoading == true && fundList.isEmpty
          ? const AppLoading(message: 'Loading transactions...')
          : RefreshIndicator(
              onRefresh: getTransaction,
              color: Theme.of(context).primaryColor,
              child: fundList.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        NoDataScreen(
                          message: 'No fund requests yet',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ],
                    )
                  : PagedListView(
                      itemCount: fundList.length,
                      hasMore: _paging.hasMore,
                      loadingMore: _paging.loadingMore,
                      onLoadMore: _loadMore,
                      itemBuilder: (context, index) => Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: _fundCard(context, fundList[index]),
                        ),
                      ),
                    ),
            ),
    );
  }

  Widget _fundCard(BuildContext context, FundTransactionData item) {
    final String statusLabel = item.status == 0
        ? 'Pending'
        : item.status == 1
            ? 'Approved'
            : 'Rejected';
    final Color statusColor = item.status == 0
        ? ColorResources.warning
        : item.status == 1
            ? ColorResources.success
            : ColorResources.danger;

    return Container(
      margin: const EdgeInsets.fromLTRB(
          Dimensions.space12, 0, Dimensions.space12, Dimensions.space12),
      padding: const EdgeInsets.all(Dimensions.space16),
      decoration: BoxDecoration(
        color: ColorResources.surface(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: ColorResources.border(context)),
        boxShadow: ThemeShadow.card(context),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ColorResources.primaryTint(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Icon(Icons.account_balance_wallet_outlined,
                size: 20, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(width: Dimensions.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Transaction Id: ${item.transactionId}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                        color: ColorResources.textPrimary(context),
                        fontSize: Dimensions.fontSizeDefault)),
                const SizedBox(height: 2),
                Text(_dateLabel(item.createdAt),
                    style: ubuntuCaption.copyWith(
                        color: ColorResources.textSecondary(context))),
                const SizedBox(height: Dimensions.space8),
                StatusChip(label: statusLabel, color: statusColor),
              ],
            ),
          ),
          const SizedBox(width: Dimensions.space8),
          Text(PriceConverter.convertPrice(context, item.amount),
              style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context),
                  fontSize: Dimensions.fontSizeDefault)),
        ],
      ),
    );
  }

  String _dateLabel(String? value) {
    final date = DateTime.tryParse(value ?? '');
    return date == null ? (value ?? '') : DateConverter.dateTimeStringToDateTime(value!);
  }

  bool isLoading = false;
  List<FundTransactionData> fundList = [];
  final PagedListState _paging = PagedListState();

  Future<void> getTransaction() => _load(firstPage: true);

  Future<void> _loadMore() async {
    if (_paging.canLoadMore) await _load(firstPage: false);
  }

  Future<void> _load({required bool firstPage}) async {
    final ticket = _paging.start(firstPage: firstPage);
    setState(() => isLoading = firstPage);

    List<FundTransactionData>? items;
    try {
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v3/seller/get_request_money'),
        headers: {
          'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
        },
        body: {
          'limit': '${TransactionRepo.pageSize}',
          'offset': '${_paging.nextPage}',
        },
      );
      final body = json.decode(response.body);
      if (response.statusCode == 200 &&
          body['status'] == true &&
          body['data'] is List) {
        items = (body['data'] as List)
            .map((e) => FundTransactionData.fromJson(e))
            .toList();
      }
    } catch (e) {
      debugPrint('Fund history failed: $e');
    }

    if (!mounted || !_paging.isCurrent(ticket)) return;
    if (items == null) {
      Fluttertoast.showToast(msg: 'Could not load transactions');
    }
    setState(() {
      isLoading = false;
      _paging.finish(received: items?.length);
      if (items != null) {
        fundList = [if (!firstPage) ...fundList, ...items];
      }
    });
  }
}
