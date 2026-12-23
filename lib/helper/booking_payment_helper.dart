import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class BookingPaymentHelper {
  static double parseAmount(dynamic raw) {
    if (raw == null) return 0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0;
  }

  static double paidAmount(Data booking) => (booking.paidAmount ?? 0).toDouble();

  static double walletAmount(Data booking) => parseAmount(booking.walletAmount);

  static double cashPart(Data booking) {
    final value = paidAmount(booking) - walletAmount(booking);
    return value < 0 ? 0 : value;
  }

  static String method(Data booking) =>
      (booking.paymentMethod ?? '').trim().toLowerCase();

  static bool isCash(Data booking) => method(booking).contains('cash');

  static bool isOnline(Data booking) => method(booking).contains('razor');

  static bool isFullWallet(Data booking) {
    final value = method(booking);
    return value == 'wallet' || value == 'wallet_payment';
  }

  static String rupee(double amount) {
    final negative = amount < 0;
    final abs = amount.abs();
    final text = abs == abs.roundToDouble()
        ? abs.toStringAsFixed(0)
        : abs.toStringAsFixed(2);
    return negative ? '-₹$text' : '₹$text';
  }

  static const String cashAcceptNote =
      'Admin commission will be deducted from your wallet after you complete this service.';

  static String completeConfirm(Data booking) {
    if (isCash(booking)) {
      return 'Have you collected ${rupee(cashPart(booking))} in cash from the customer? Admin commission will be deducted from your wallet.';
    }
    return 'Mark this service as completed? Your earnings will be added to your wallet.';
  }
}
