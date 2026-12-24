import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/get_wallet_model.dart';
import 'package:sixvalley_vendor_app/helper/wallet_transaction_display_helper.dart';
import 'package:sixvalley_vendor_app/data/model/response/transaction_model.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/status_chip.dart';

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
      bookingName: transactionModel.bookingName,
      bookingId: transactionModel.bookingId,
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
      bookingName: transactionModel!.bookingName,
      bookingId: transactionModel!.bookingId,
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
  final String? bookingName;
  final String? bookingId;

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
    this.bookingName,
    this.bookingId,
  }) : super(key: key);

  bool get _isWithdraw => source?.trim().toLowerCase() == 'withdraw';

  /// The remark of a withdrawal is the admin's note, not what the entry is.
  String? get _entryRemark => _isWithdraw ? 'Withdraw request' : remark;

  /// Server words (hold/disburse) as the seller knows them from the filters.
  String? get _statusLabel {
    switch (status?.toLowerCase()) {
      case 'hold':
        return 'pending';
      case 'disburse':
        return _isWithdraw ? 'approved' : 'completed';
      default:
        return status;
    }
  }

  int get _statusIconType {
    final value = _statusLabel?.toLowerCase();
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
    if (_statusIconType == 1) return ColorResources.success;
    if (_statusIconType == 2) return ColorResources.danger;
    return ColorResources.warning;
  }

  WalletRemarkDisplay get _remarkStyle =>
      WalletTransactionDisplayHelper.resolveRemark(
        remark: _entryRemark,
        type: type,
        amount: amount,
      );

  bool get _isDebit {
    final value = type?.trim().toLowerCase();
    if (value == 'debit') return true;
    if (value == 'credit') return false;
    return _remarkStyle.kind == 'debit';
  }

  Color _amountColor(BuildContext context) {
    return _isDebit ? ColorResources.danger : ColorResources.success;
  }

  @override
  Widget build(BuildContext context) {
    if (!_remarkStyle.showRow) return const SizedBox.shrink();
    final amountValue = amount ?? 0;
    final dateText = _formatDate(createdAt);
    final referralName = [referralFName, referralLName]
        .where((e) => WalletTransactionDisplayHelper.isDisplayable(e))
        .join(' ');
    final addMoney = WalletTransactionDisplayHelper.isAddMoney(_entryRemark);
    final bookingTxn = WalletTransactionDisplayHelper.isBookingRemark(_entryRemark);
    final resolvedBookingId = WalletTransactionDisplayHelper.isDisplayable(bookingId)
        ? bookingId
        : WalletTransactionDisplayHelper.parseBookingId(
            const {},
            remark: remark,
          );
    final resolvedBookingName =
        WalletTransactionDisplayHelper.isDisplayable(bookingName)
            ? bookingName
            : null;
    final paymentLabel =
        WalletTransactionDisplayHelper.paymentLabel(paymentMethod);
    final showCustomer = !addMoney &&
        !bookingTxn &&
        WalletTransactionDisplayHelper.isDisplayable(customerName);
    final showSource = !_isWithdraw &&
        !addMoney &&
        !bookingTxn &&
        WalletTransactionDisplayHelper.isDisplayable(source);
    final showPaidAmount = !addMoney &&
        WalletTransactionDisplayHelper.isDisplayableAmount(paidAmount);
    final showCommission =
        WalletTransactionDisplayHelper.isDisplayableAmount(commission);
    final showPaymentMethod = !_isWithdraw && paymentLabel != null;
    final showNote = _isWithdraw &&
        WalletTransactionDisplayHelper.isDisplayable(remark) &&
        remark!.trim().toLowerCase() != _entryRemark!.toLowerCase();
    final showBookingName = bookingTxn &&
        WalletTransactionDisplayHelper.isDisplayable(resolvedBookingName);
    final showBookingId = bookingTxn &&
        WalletTransactionDisplayHelper.isDisplayable(resolvedBookingId);
    final showTxnId = WalletTransactionDisplayHelper.isDisplayable(displayId) &&
        displayId != '-';
    final showReferral = !addMoney && !bookingTxn && referralName.isNotEmpty;
    final showStatus = WalletTransactionDisplayHelper.isDisplayable(status);
    final hasDetails = showCustomer ||
        showSource ||
        showPaidAmount ||
        showCommission ||
        showPaymentMethod ||
        showReferral ||
        showBookingName ||
        showBookingId ||
        showNote ||
        showTxnId;
    final Color amountColor = _amountColor(context);
    final heading = WalletTransactionDisplayHelper.headingFor(
      remark: _entryRemark,
      displayId: displayId,
    );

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: amountColor.withOpacity(.12),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                ),
                child: Icon(
                  _isDebit ? Icons.north_east_rounded : Icons.south_west_rounded,
                  size: 20,
                  color: amountColor,
                ),
              ),
              const SizedBox(width: Dimensions.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: robotoMedium.copyWith(
                          color: ColorResources.textPrimary(context),
                          fontSize: Dimensions.fontSizeDefault),
                    ),
                    if (dateText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(dateText,
                          style: ubuntuCaption.copyWith(
                              color: ColorResources.textSecondary(context))),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Dimensions.space8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    PriceConverter.convertPrice(context, amountValue),
                    style: ubuntuTitle.copyWith(color: amountColor),
                  ),
                  if (WalletTransactionDisplayHelper.isDisplayable(type)) ...[
                    const SizedBox(height: 2),
                    Text(type!,
                        style: ubuntuCaption.copyWith(color: amountColor)),
                  ],
                ],
              ),
            ],
          ),
          if (hasDetails) ...[
            const SizedBox(height: Dimensions.space12),
            Divider(height: 1, color: ColorResources.border(context)),
            const SizedBox(height: Dimensions.space12),
            if (showBookingName)
              _detailRow(context, 'Booking Name', resolvedBookingName!),
            if (showBookingId)
              _detailRow(context, 'Booking ID', resolvedBookingId!),
            if (showTxnId) _detailRow(context, 'Transaction ID', displayId),
            if (showCustomer) _detailRow(context, 'Customer', customerName!),
            if (showSource) _detailRow(context, 'Source', source!),
            if (showPaidAmount)
              _detailRow(context, 'Paid Amount',
                  PriceConverter.convertPrice(context, paidAmount!)),
            if (showCommission)
              _detailRow(context, 'Commission',
                  PriceConverter.convertPrice(context, commission!)),
            if (showPaymentMethod)
              _detailRow(context, 'Payment Method', paymentLabel!),
            if (showNote) _detailRow(context, 'Note', remark!),
            if (showReferral) _detailRow(context, 'Referral', referralName),
          ],
          if (showStatus) ...[
            const SizedBox(height: Dimensions.space8),
            StatusChip(label: _statusLabel!, color: _statusColor(context)),
          ],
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
      padding: const EdgeInsets.only(bottom: Dimensions.space8 - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(label,
                style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context))),
          ),
          Expanded(
            child: Text(value,
                style: robotoRegular.copyWith(
                    color: ColorResources.textPrimary(context),
                    fontSize: Dimensions.fontSizeSmall)),
          ),
        ],
      ),
    );
  }
}

