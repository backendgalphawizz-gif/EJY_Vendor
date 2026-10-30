import 'package:sixvalley_vendor_app/helper/wallet_transaction_display_helper.dart';

class TransactionModel {
  int? _id;
  int? _sellerId;
  int? _adminId;
  double? _amount;
  String? _transactionNote;
  int? _approved;
  String? _createdAt;
  String? _updatedAt;
  String? _source;
  String? _transactionId;
  String? _reference;
  int? _linkId;
  String? _customerName;
  String? _referralFName;
  String? _referralLName;
  String? _type;
  double? _paidAmount;
  double? _commission;
  String? _remark;
  String? _status;
  String? _paymentMethod;
  String? _bookingName;
  String? _bookingId;

  TransactionModel({
    int? id,
    int? sellerId,
    int? adminId,
    double? amount,
    String? transactionNote,
    int? approved,
    String? createdAt,
    String? updatedAt,
    String? source,
    String? transactionId,
    String? reference,
    int? linkId,
    String? customerName,
    String? referralFName,
    String? referralLName,
    String? type,
    double? paidAmount,
    double? commission,
    String? remark,
    String? status,
    String? paymentMethod,
    String? bookingName,
    String? bookingId,
  }) {
    _id = id;
    _sellerId = sellerId;
    _adminId = adminId;
    _amount = amount;
    _transactionNote = transactionNote;
    _approved = approved;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _source = source;
    _transactionId = transactionId;
    _reference = reference;
    _linkId = linkId;
    _customerName = customerName;
    _referralFName = referralFName;
    _referralLName = referralLName;
    _type = type;
    _paidAmount = paidAmount;
    _commission = commission;
    _remark = remark;
    _status = status;
    _paymentMethod = paymentMethod;
    _bookingName = bookingName;
    _bookingId = bookingId;
  }

  int? get id => _id;
  int? get sellerId => _sellerId;
  int? get adminId => _adminId;
  double? get amount => _amount;
  String? get transactionNote => _transactionNote ?? _remark;
  int? get approved => _approved ?? _statusToApproved(_status);
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get source => _source;
  String? get transactionId => _transactionId;
  String? get reference => _reference;
  int? get linkId => _linkId;
  String? get customerName => _customerName;
  String? get referralFName => _referralFName;
  String? get referralLName => _referralLName;
  String? get type => _type;
  double? get paidAmount => _paidAmount;
  double? get commission => _commission;
  String? get remark => _remark;
  String? get status => _status;
  String? get paymentMethod => _paymentMethod;
  String? get bookingName => _bookingName;
  String? get bookingId => _bookingId;

  String get displayId =>
      _transactionId ?? _reference ?? _id?.toString() ?? _linkId?.toString() ?? '-';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('transaction_id') || json.containsKey('source')) {
      final status = WalletTransactionDisplayHelper.parseString(json['status']);
      return TransactionModel(
        id: _parseInt(json['link_id'] ?? json['id']),
        amount: _parseDouble(json['amount']),
        transactionNote: WalletTransactionDisplayHelper.parseString(json['remark']),
        approved: _statusToApproved(status),
        createdAt: WalletTransactionDisplayHelper.parseString(json['created_at']),
        updatedAt: WalletTransactionDisplayHelper.parseString(json['updated_at']),
        source: WalletTransactionDisplayHelper.parseSource(json),
        transactionId: WalletTransactionDisplayHelper.parseString(json['transaction_id']),
        reference: WalletTransactionDisplayHelper.parseString(json['reference']),
        linkId: _parseInt(json['link_id']),
        customerName: WalletTransactionDisplayHelper.parseCustomerName(json),
        referralFName: WalletTransactionDisplayHelper.parseString(json['referral_f_name']),
        referralLName: WalletTransactionDisplayHelper.parseString(json['referral_l_name']),
        type: WalletTransactionDisplayHelper.parseString(json['type']),
        paidAmount: _parseDouble(json['paid_amount']),
        commission: _parseDouble(json['commission']),
        remark: WalletTransactionDisplayHelper.parseString(json['remark']),
        status: status,
        paymentMethod: WalletTransactionDisplayHelper.parsePaymentMethod(json),
        bookingName: WalletTransactionDisplayHelper.parseBookingName(json),
        bookingId: WalletTransactionDisplayHelper.parseBookingId(json),
      );
    }

    return TransactionModel(
      id: _parseInt(json['id']),
      sellerId: _parseInt(json['seller_id']),
      adminId: _parseInt(json['admin_id']),
      amount: _parseDouble(json['amount']),
      transactionNote: WalletTransactionDisplayHelper.parseString(
          json['transaction_note'] ?? json['remark']),
      approved: _parseInt(json['approved']),
      createdAt: WalletTransactionDisplayHelper.parseString(json['created_at']),
      updatedAt: WalletTransactionDisplayHelper.parseString(json['updated_at']),
      source: WalletTransactionDisplayHelper.parseSource(json),
      transactionId: WalletTransactionDisplayHelper.parseString(json['transaction_id']),
      customerName: WalletTransactionDisplayHelper.parseCustomerName(json),
      type: WalletTransactionDisplayHelper.parseString(json['type']),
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
      'id': _id,
      'seller_id': _sellerId,
      'admin_id': _adminId,
      'amount': _amount,
      'transaction_note': _transactionNote,
      'approved': _approved,
      'created_at': _createdAt,
      'updated_at': _updatedAt,
      'source': _source,
      'transaction_id': _transactionId,
      'reference': _reference,
      'link_id': _linkId,
      'customer_name': _customerName,
      'referral_f_name': _referralFName,
      'referral_l_name': _referralLName,
      'type': _type,
      'paid_amount': _paidAmount,
      'commission': _commission,
      'remark': _remark,
      'status': _status,
      'payment_method': _paymentMethod,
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

  static int? _statusToApproved(String? status) {
    final value = status?.toLowerCase();
    if (value == null) return null;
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
}
