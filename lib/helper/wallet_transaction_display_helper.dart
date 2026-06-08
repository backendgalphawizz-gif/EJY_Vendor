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
    return value
        .trim()
        .replaceAll('_', ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String? parseSource(Map<String, dynamic> json) {
    return parseString(json['source']);
  }
}
