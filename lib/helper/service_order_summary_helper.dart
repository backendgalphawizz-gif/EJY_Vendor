class ServiceOrderSummary {
  const ServiceOrderSummary({
    required this.subTotal,
    required this.discount,
    required this.tax,
    required this.couponAmount,
    required this.totalPayable,
    required this.taxModel,
  });

  final double subTotal;
  final double discount;
  final double tax;
  final double couponAmount;
  final double totalPayable;
  final String taxModel;

  String get taxLabel {
    final model = ServiceOrderSummaryHelper.normalizeTaxModel(taxModel);
    return 'Tax ($model):';
  }
}

class ServiceOrderSummaryHelper {
  static String normalizeTaxModel(String? value) {
    return (value ?? 'include').toLowerCase() == 'exclude' ? 'exclude' : 'include';
  }

  static String formatRupee(double amount) {
    return '${amount.toStringAsFixed(2)}₹';
  }

  static double amountFrom(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return 0;
    return double.tryParse(text) ?? 0;
  }

  static double calculateDisplayTax({
    required double subTotal,
    int? tax,
    dynamic taxType,
    dynamic taxAmountRaw,
  }) {
    final fromApi = amountFrom(taxAmountRaw);
    if (taxAmountRaw != null && fromApi > 0) return fromApi;
    if (tax == null || tax <= 0) return 0;

    final rate = tax.toDouble();
    if ((taxType ?? 'percent').toString().toLowerCase() == 'percent') {
      return subTotal * rate / 100;
    }
    return rate;
  }

  static double calculateDiscount({
    required double subTotal,
    int? discount,
    dynamic discountType,
    dynamic discountAmountRaw,
    double coupon = 0,
    double wallet = 0,
    double? paidAmount,
    double taxForTotal = 0,
  }) {
    var discountAmount = amountFrom(discountAmountRaw);
    if (discountAmountRaw != null && discountAmount > 0) {
      return discountAmount;
    }

    if (discount != null && discount > 0) {
      final discountValue = discount.toDouble();
      if ((discountType ?? 'flat').toString().toLowerCase() == 'percent') {
        discountAmount = subTotal * discountValue / 100;
      } else {
        discountAmount = discountValue;
      }
      if (discountAmount > 0) return discountAmount;
    }

    final paid = paidAmount ?? 0;
    if (paid > 0) {
      final derived = subTotal + taxForTotal - coupon - wallet - paid;
      return derived > 0 ? derived : 0;
    }
    return 0;
  }

  static double taxForTotal(String? taxModel, double displayTax) {
    return normalizeTaxModel(taxModel) == 'exclude' ? displayTax : 0;
  }

  static ServiceOrderSummary build({
    required double subTotal,
    int? tax,
    dynamic taxType,
    String? taxModel,
    int? discount,
    dynamic discountType,
    dynamic taxAmountRaw,
    dynamic discountAmountRaw,
    double coupon = 0,
    double wallet = 0,
    double? paidAmount,
  }) {
    final normalizedTaxModel = normalizeTaxModel(taxModel);
    final displayTax = calculateDisplayTax(
      subTotal: subTotal,
      tax: tax,
      taxType: taxType,
      taxAmountRaw: taxAmountRaw,
    );
    final taxForTotalAmount = taxForTotal(normalizedTaxModel, displayTax);
    final paid = paidAmount ?? 0;

    final discountAmount = calculateDiscount(
      subTotal: subTotal,
      discount: discount,
      discountType: discountType,
      discountAmountRaw: discountAmountRaw,
      coupon: coupon,
      wallet: wallet,
      paidAmount: paid > 0 ? paid : null,
      taxForTotal: taxForTotalAmount,
    );

    final totalPayable = paid > 0
        ? paid
        : (subTotal - discountAmount + taxForTotalAmount - coupon - wallet);

    return ServiceOrderSummary(
      subTotal: subTotal,
      discount: discountAmount,
      tax: displayTax,
      couponAmount: coupon,
      totalPayable: totalPayable < 0 ? 0 : totalPayable,
      taxModel: normalizedTaxModel,
    );
  }
}
