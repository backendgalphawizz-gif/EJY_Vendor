import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/model/response/fund_transaction_model.dart';
import '../../../../utill/app_constants.dart';
import '../../../../utill/color_resources.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';
import '../../../base/app_loading.dart';
import '../../../base/custom_app_bar.dart';
import '../../../base/no_data_screen.dart';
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
        title: 'Transactions' /*getTranslated('plans', context)*/,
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
                          message: 'No Data Found',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: Dimensions.space12),
                      itemCount: fundList.length,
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
                Text('${item.createdAt}',
                    style: ubuntuCaption.copyWith(
                        color: ColorResources.textSecondary(context))),
                const SizedBox(height: Dimensions.space8),
                StatusChip(label: statusLabel, color: statusColor),
              ],
            ),
          ),
          const SizedBox(width: Dimensions.space8),
          Text('Amount: ${item.amount}',
              style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context),
                  fontSize: Dimensions.fontSizeDefault)),
        ],
      ),
    );
  }

  bool isLoading = false;
  List<FundTransactionData> fundList = [];
  Future<void> getTransaction() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString(AppConstants.token);
    isLoading = true;
    setState(() {});

    final uri =
        Uri.parse('https://eyjtent.com/api/v3/seller/get_request_money');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    // var userid = Provider.of<AuthProvider>(context, listen: false).getAuthID();
    // Add other fields to the request if needed
    // request.fields['user_id'] = '$userid';
    final response = await request.send();
    print("object AAAArequest ${request.fields}");
    print("object AAAArequest ${request.url}");
    // print("object AAAArequest ${response.}");

    final responseData = await http.Response.fromStream(response);
    Map<String, dynamic> responseMap = json.decode(responseData.body);
    print('Response Map: $responseMap');
    isLoading = false;
    setState(() {});
    // Fluttertoast.showToast(msg: responseMap['message']);
    if (response.statusCode == 200) {
      print('Image uploaded successfully');
      if (responseMap['status'] == true) {
        fundList = (responseMap['data'] as List)
            .map((e) => FundTransactionData.fromJson(e))
            .toList();
        // Navigator.pop(context);
      }
    } else {
      print('Image upload failed');
    }
  }
}
