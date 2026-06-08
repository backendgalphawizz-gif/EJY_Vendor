import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/get_wallet_model.dart';
import 'package:sixvalley_vendor_app/helper/wallet_transaction_display_helper.dart';
import 'package:sixvalley_vendor_app/data/model/response/transaction_model.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/theme_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

import '../../../../data/model/response/bonus_transaction.dart';

class TransactionWidget extends StatelessWidget {
  final TransactionModel transactionModel;
  const TransactionWidget({Key? key, required this.transactionModel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WalletTransactionEntryCard(
      displayId: transactionModel.displayId,
      amount: transactionModel.amount,
      type: transactionModel.type,
      createdAt: transactionModel.createdAt,
      customerName: transactionModel.customerName,
      paidAmount: transactionModel.paidAmount,
      commission: transactionModel.commission,
      remark: transactionModel.remark ?? transactionModel.transactionNote,
      status: transactionModel.status,
      paymentMethod: transactionModel.paymentMethod,
      source: transactionModel.source,
      referralFName: transactionModel.referralFName,
      referralLName: transactionModel.referralLName,
    );
  }
}

class BonusTransactionWidget extends StatelessWidget {
  final BonusTransaction transactionModel;
  const BonusTransactionWidget({Key? key, required this.transactionModel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WalletTransactionEntryCard(
      displayId: transactionModel.displayId,
      amount: transactionModel.amount,
      type: transactionModel.type,
      createdAt: transactionModel.createdAt,
      customerName: transactionModel.customerName,
      paidAmount: transactionModel.paidAmount,
      commission: transactionModel.commission,
      remark: transactionModel.remark,
      status: transactionModel.status,
      paymentMethod: transactionModel.paymentMethod,
      source: transactionModel.source,
      referralFName: transactionModel.referralFName,
      referralLName: transactionModel.referralLName,
    );
  }
}

/// getWallet Transaction

class TransactionGetWalletWidget extends StatelessWidget {
  final WalletData? transactionModel;
  const TransactionGetWalletWidget({Key? key, required this.transactionModel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (transactionModel == null) {
      return const SizedBox.shrink();
    }
    return WalletTransactionEntryCard(
      displayId: transactionModel!.displayId,
      amount: transactionModel!.amount,
      type: transactionModel!.type,
      createdAt: transactionModel!.createdAt,
      customerName: transactionModel!.customerName,
      paidAmount: transactionModel!.paidAmount,
      commission: transactionModel!.commission,
      remark: transactionModel!.remark,
      status: transactionModel!.status,
      paymentMethod: transactionModel!.paymentMethod,
      source: transactionModel!.source,
      referralFName: transactionModel!.referralFName,
      referralLName: transactionModel!.referralLName,
    );
  }
}

class WalletTransactionEntryCard extends StatelessWidget {
  final String displayId;
  final double? amount;
  final String? type;
  final String? createdAt;
  final String? customerName;
  final double? paidAmount;
  final double? commission;
  final String? remark;
  final String? status;
  final String? paymentMethod;
  final String? source;
  final String? referralFName;
  final String? referralLName;

  const WalletTransactionEntryCard({
    Key? key,
    required this.displayId,
    this.amount,
    this.type,
    this.createdAt,
    this.customerName,
    this.paidAmount,
    this.commission,
    this.remark,
    this.status,
    this.paymentMethod,
    this.source,
    this.referralFName,
    this.referralLName,
  }) : super(key: key);

  int get _statusIconType {
    final value = status?.toLowerCase();
    if (value == 'completed' ||
        value == 'confirmed' ||
        value == 'approved' ||
        value == '1') {
      return 1;
    }
    if (value == 'canceled' ||
        value == 'cancelled' ||
        value == 'denied' ||
        value == '2') {
      return 2;
    }
    return 0;
  }

  Color _statusColor(BuildContext context) {
    if (_statusIconType == 1) return Colors.green;
    if (_statusIconType == 2) return Colors.red;
    return Theme.of(context).primaryColor;
  }

  Color _amountColor(BuildContext context) {
    if (type?.toLowerCase() == 'debit') return Colors.red;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final amountValue = amount ?? 0;
    final dateText = _formatDate(createdAt);
    final referralName = [referralFName, referralLName]
        .where((e) => WalletTransactionDisplayHelper.isDisplayable(e))
        .join(' ');
    final showCustomer =
        WalletTransactionDisplayHelper.isDisplayable(customerName);
    final showSource = WalletTransactionDisplayHelper.isDisplayable(source);
    final showPaidAmount =
        WalletTransactionDisplayHelper.isDisplayableAmount(paidAmount);
    final showCommission =
        WalletTransactionDisplayHelper.isDisplayableAmount(commission);
    final showPaymentMethod =
        WalletTransactionDisplayHelper.isDisplayable(paymentMethod);
    final showReferral = referralName.isNotEmpty;
    final showRemark = WalletTransactionDisplayHelper.isDisplayable(remark);
    final showStatus = WalletTransactionDisplayHelper.isDisplayable(status);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0,
          Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.paddingSizeExtraSmall),
                    topRight:
                        Radius.circular(Dimensions.paddingSizeExtraSmall)),
                color: Theme.of(context).cardColor,
                boxShadow: ThemeShadow.getShadow(context)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${getTranslated('transaction_id', context)} $displayId',
                    style: titilliumBold.copyWith(
                        color: ColorResources.titleColor(context),
                        fontSize: Dimensions.fontSizeDefault),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: Provider.of<ThemeProvider>(context,
                                      listen: false)
                                  .darkTheme
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).cardColor),
                      color: Provider.of<ThemeProvider>(context, listen: false)
                              .darkTheme
                          ? Theme.of(context).primaryColor.withOpacity(0)
                          : Theme.of(context).primaryColor.withOpacity(.07),
                      borderRadius: BorderRadius.circular(
                          Dimensions.paddingSizeExtraSmall)),
                  child: Text(
                    '${type ?? ''} ${PriceConverter.convertPrice(context, amountValue)}'
                        .trim(),
                    style: robotoBold.copyWith(
                        color: _amountColor(context),
                        fontSize: Dimensions.fontSizeDefault),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeVeryTiny),
          Container(
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                    bottomLeft:
                        Radius.circular(Dimensions.paddingSizeExtraSmall),
                    bottomRight:
                        Radius.circular(Dimensions.paddingSizeExtraSmall)),
                color: Theme.of(context).cardColor,
                boxShadow: ThemeShadow.getShadow(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateText,
                    style: titilliumRegular.copyWith(
                        color: ColorResources.getHint(context),
                        fontSize: Dimensions.fontSizeDefault)),
                if (showCustomer) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  _detailRow(context, 'Customer', customerName!),
                ],
                if (showSource)
                  _detailRow(context, 'Source', source!),
                if (showPaidAmount)
                  _detailRow(
                      context,
                      'Paid Amount',
                      PriceConverter.convertPrice(context, paidAmount!)),
                if (showCommission)
                  _detailRow(
                      context,
                      'Commission',
                      PriceConverter.convertPrice(context, commission!)),
                if (showPaymentMethod)
                  _detailRow(context, 'Payment Method', paymentMethod!),
                if (showReferral)
                  _detailRow(context, 'Referral', referralName),
                if (showStatus || showRemark) ...[
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Row(
                    children: [
                      SizedBox(
                          width: Dimensions.iconSizeSmall,
                          child: Image.asset(_statusIconType == 1
                              ? Images.approveIcon
                              : _statusIconType == 2
                                  ? Images.declineIcon
                                  : Images.pendingIcon)),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeSmall),
                        child: Text(
                            [
                              if (showStatus) status,
                              if (showRemark) remark,
                            ].whereType<String>().join(' • '),
                            style: titilliumRegular.copyWith(
                                color: _statusColor(context),
                                fontSize: Dimensions.fontSizeDefault)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  String _formatDate(String? raw) {
    if (!WalletTransactionDisplayHelper.isDisplayable(raw)) return '';
    try {
      final normalized = raw!.contains('T') ? raw : raw.replaceFirst(' ', 'T');
      return DateConverter.localDateToIsoStringAMPM(DateTime.parse(normalized));
    } catch (_) {
      return raw!;
    }
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text('$label:',
                style: titilliumRegular.copyWith(
                    color: ColorResources.getHint(context),
                    fontSize: Dimensions.fontSizeSmall)),
          ),
          Expanded(
            child: Text(value,
                style: titilliumRegular.copyWith(
                    color: ColorResources.titleColor(context),
                    fontSize: Dimensions.fontSizeSmall)),
          ),
        ],
      ),
    );
  }
}
