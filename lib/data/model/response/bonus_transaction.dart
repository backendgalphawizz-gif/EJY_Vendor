import 'package:sixvalley_vendor_app/helper/wallet_transaction_display_helper.dart';

class BonusTransaction {
  String? source;
  String? createdAt;
  String? transactionId;
  String? reference;
  int? linkId;
  String? customerName;
  String? referralFName;
  String? referralLName;
  String? type;
  double? amount;
  double? paidAmount;
  double? commission;
  String? remark;
  String? status;
  String? paymentMethod;

  BonusTransaction({
    this.source,
    this.createdAt,
    this.transactionId,
    this.reference,
    this.linkId,
    this.customerName,
    this.referralFName,
    this.referralLName,
    this.type,
    this.amount,
    this.paidAmount,
    this.commission,
    this.remark,
    this.status,
    this.paymentMethod,
  });

  factory BonusTransaction.fromJson(Map<String, dynamic> json) {
    return BonusTransaction(
      source: WalletTransactionDisplayHelper.parseSource(json),
      createdAt: WalletTransactionDisplayHelper.parseString(json['created_at']),
      transactionId: WalletTransactionDisplayHelper.parseString(json['transaction_id']),
      reference: WalletTransactionDisplayHelper.parseString(json['reference']),
      linkId: _parseInt(json['link_id'] ?? json['id']),
      customerName: WalletTransactionDisplayHelper.parseCustomerName(json),
      referralFName: WalletTransactionDisplayHelper.parseString(json['referral_f_name']),
      referralLName: WalletTransactionDisplayHelper.parseString(json['referral_l_name']),
      type: WalletTransactionDisplayHelper.parseString(json['type']),
      amount: _parseDouble(json['amount']),
      paidAmount: _parseDouble(json['paid_amount']),
      commission: _parseDouble(json['commission']),
      remark: WalletTransactionDisplayHelper.parseString(json['remark']),
      status: WalletTransactionDisplayHelper.parseString(json['status']),
      paymentMethod: WalletTransactionDisplayHelper.parsePaymentMethod(json),
    );
  }

  String get displayId => transactionId ?? reference ?? linkId?.toString() ?? '-';

  Map<String, dynamic> toJson() {
    return {
      'source': source,
      'created_at': createdAt,
      'transaction_id': transactionId,
      'reference': reference,
      'link_id': linkId,
      'customer_name': customerName,
      'referral_f_name': referralFName,
      'referral_l_name': referralLName,
      'type': type,
      'amount': amount,
      'paid_amount': paidAmount,
      'commission': commission,
      'remark': remark,
      'status': status,
      'payment_method': paymentMethod,
    };
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
