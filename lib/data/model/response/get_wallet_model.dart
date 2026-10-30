import 'package:sixvalley_vendor_app/helper/wallet_transaction_display_helper.dart';

class WalletModel {
  bool? status;
  String? message;
  int? totalSize;
  int? limit;
  int? offset;
  List<WalletData>? data;

  WalletModel({
    this.status,
    this.message,
    this.totalSize,
    this.limit,
    this.offset,
    this.data,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    final list = json['data'];
    return WalletModel(
      status: json['status'] == true || json['status'] == 1,
      message: json['message']?.toString(),
      totalSize: _parseInt(json['total_size']),
      limit: _parseInt(json['limit']),
      offset: _parseInt(json['offset']),
      data: list is List
          ? list
              .whereType<Map>()
              .map((e) => WalletData.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'total_size': totalSize,
      'limit': limit,
      'offset': offset,
      'data': data?.map((v) => v.toJson()).toList(),
    };
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}

class WalletData {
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
  String? bookingName;
  String? bookingId;

  WalletData({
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
    this.bookingName,
    this.bookingId,
  });

  factory WalletData.fromJson(Map<String, dynamic> json) {
    return WalletData(
      source: WalletTransactionDisplayHelper.parseSource(json),
      createdAt: WalletTransactionDisplayHelper.parseString(json['created_at']),
      transactionId: WalletTransactionDisplayHelper.parseString(json['transaction_id']),
      reference: WalletTransactionDisplayHelper.parseString(json['reference']),
      linkId: _parseInt(json['link_id']),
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
      bookingName: WalletTransactionDisplayHelper.parseBookingName(json),
      bookingId: WalletTransactionDisplayHelper.parseBookingId(json),
    );
  }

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

  String get displayId => transactionId ?? reference ?? linkId?.toString() ?? '-';

  int get statusIconType {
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
