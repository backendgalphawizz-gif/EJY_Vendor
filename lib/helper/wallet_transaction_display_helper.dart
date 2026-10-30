class WalletRemarkDisplay {
  final bool showRow;
  final String kind;

  const WalletRemarkDisplay({required this.showRow, required this.kind});
}

class WalletTransactionDisplayHelper {
  static bool isDisplayable(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    return lower != '-' &&
        lower != '--' &&
        lower != 'null' &&
        lower != 'n/a' &&
        lower != 'na' &&
        lower != 'none' &&
        lower != 'undefined';
  }

  static bool isDisplayableAmount(double? value) {
    if (value == null) return false;
    return value != 0;
  }

  static String? parseString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return isDisplayable(text) ? text : null;
  }

  static String? parseCustomerName(Map<String, dynamic> json) {
    final direct = parseString(
      json['customer_name'] ??
          json['customerName'] ??
          json['patient_name'] ??
          json['user_name'] ??
          json['name'],
    );
    if (direct != null) return direct;

    final customer = json['customer'] ?? json['user'] ?? json['patient'];
    if (customer is Map) {
      final map = Map<String, dynamic>.from(customer);
      final fullName = parseString(map['name'] ?? map['full_name']);
      if (fullName != null) return fullName;

      final parts = [
        parseString(map['f_name'] ?? map['first_name']),
        parseString(map['l_name'] ?? map['last_name']),
      ].whereType<String>().toList();
      if (parts.isNotEmpty) return parts.join(' ');
    }

    return null;
  }

  static String? parsePaymentMethod(Map<String, dynamic> json) {
    final method = parseString(
      json['payment_method'] ??
          json['paymentMethod'] ??
          json['payment_type'] ??
          json['pay_method'] ??
          json['gateway'] ??
          json['method'],
    );
    if (method != null) return formatPaymentMethod(method);

    final transactionId = parseString(json['transaction_id']);
    if (transactionId != null &&
        (transactionId.startsWith('pay_') || transactionId.startsWith('order_'))) {
      return 'Razorpay';
    }

    final source = parseString(json['source']);
    if (source != null &&
        !{'wallet', 'admin', 'system'}.contains(source.toLowerCase())) {
      return formatPaymentMethod(source);
    }
    return null;
  }

  static String formatPaymentMethod(String value) {
    final compact = value.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    if (compact.contains('razor') || compact == 'online') return 'Online';
    if (compact.contains('cash')) return 'Cash';
    if (compact.contains('wallet')) return 'Wallet';
    return value
        .trim()
        .replaceAll('_', ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String? paymentLabel(String? method) {
    if (!isDisplayable(method)) return null;
    final label = formatPaymentMethod(method!);
    final lower = label.toLowerCase();
    if (lower == 'unpaid' || lower == 'pending') return null;
    return label;
  }

  static bool isAddMoney(String? remark) {
    return (remark ?? '').trim().toLowerCase().startsWith('add money');
  }

  static bool isBookingRemark(String? remark) {
    final text = (remark ?? '').trim().toLowerCase();
    return text.contains('booking');
  }

  static String? parseBookingName(Map<String, dynamic> json) {
    final customer = parseCustomerName(json)?.toLowerCase();
    String? asName(dynamic value) {
      final text = parseString(value);
      if (text == null) return null;
      if (customer != null && text.toLowerCase() == customer) return null;
      return text;
    }

    String? fromMap(Map<dynamic, dynamic> map) {
      for (final key in [
        'service_name',
        'booking_name',
        'service_title',
        'booking_service_name',
        'product_name',
        'title',
        'name',
      ]) {
        final value = asName(map[key]);
        if (value != null) return value;
      }
      final service = map['service'];
      if (service is Map) return fromMap(service);
      return asName(service);
    }

    for (final key in [
      'booking_name',
      'service_name',
      'service_title',
      'booking_service_name',
      'product_name',
    ]) {
      final value = asName(json[key]);
      if (value != null) return value;
    }

    for (final key in ['service', 'booking', 'product']) {
      final value = json[key];
      if (value is Map) {
        final name = fromMap(value);
        if (name != null) return name;
      } else {
        final name = asName(value);
        if (name != null) return name;
      }
    }
    return null;
  }

  static String? parseBookingId(Map<String, dynamic> json, {String? remark}) {
    final direct = parseString(
      json['booking_id'] ?? json['bookingId'] ?? json['booking_code'],
    );
    if (direct != null) return direct;

    final fromRemark = RegExp(r'#\s*([A-Za-z0-9-]+)')
        .firstMatch(remark ?? json['remark']?.toString() ?? '');
    if (fromRemark != null) return fromRemark.group(1);

    final txn = parseString(json['transaction_id']);
    if (txn != null && txn.toUpperCase().startsWith('BK-')) {
      return txn.substring(3);
    }
    return null;
  }

  static String headingFor({String? remark, String? displayId}) {
    if (isDisplayable(remark)) return remark!.trim();
    if (isDisplayable(displayId)) return 'Transaction $displayId';
    return 'Transaction';
  }

  static String? parseSource(Map<String, dynamic> json) {
    return parseString(json['source']);
  }

  static WalletRemarkDisplay resolveRemark({
    String? remark,
    String? type,
    double? amount,
  }) {
    final text = (remark ?? '').trim().toLowerCase();
    if (text.startsWith('commission returned for cancelled cash booking') &&
        (amount == null || amount == 0)) {
      return const WalletRemarkDisplay(showRow: false, kind: 'credit');
    }
    if (text.startsWith('admin commission on cash booking')) {
      return const WalletRemarkDisplay(showRow: true, kind: 'debit');
    }
    if (text.startsWith('wallet paid part of cash booking') ||
        text.startsWith('service booking') ||
        text.startsWith('commission returned for cancelled cash booking') ||
        text.startsWith('add money')) {
      return const WalletRemarkDisplay(showRow: true, kind: 'credit');
    }
    if (text.startsWith('admin commission on booking')) {
      return const WalletRemarkDisplay(showRow: true, kind: 'debit');
    }
    if (text.startsWith('refund for canceled booking') ||
        text.startsWith('refund for cancelled booking')) {
      return const WalletRemarkDisplay(showRow: true, kind: 'debit');
    }
    if (type?.toLowerCase() == 'debit') {
      return const WalletRemarkDisplay(showRow: true, kind: 'debit');
    }
    return const WalletRemarkDisplay(showRow: true, kind: 'credit');
  }
}
