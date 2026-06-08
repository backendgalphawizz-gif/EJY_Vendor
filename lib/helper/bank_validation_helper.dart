class BankValidationHelper {
  static const int minAccountLength = 9;
  static const int maxAccountLength = 18;
  static const int ifscLength = 11;

  static final RegExp _accountDigitsPattern = RegExp(r'^\d+$');
  static final RegExp _ifscPattern = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  /// Returns a translation key when invalid, otherwise null.
  static String? accountNumberErrorKey(String value) {
    final account = value.trim();
    if (account.isEmpty) {
      return 'enter_account_no';
    }
    if (!_accountDigitsPattern.hasMatch(account)) {
      return 'invalid_account_no';
    }
    if (account.length < minAccountLength ||
        account.length > maxAccountLength) {
      return 'invalid_account_no_length';
    }
    return null;
  }

  /// Returns a translation key when invalid, otherwise null.
  static String? ifscErrorKey(String value) {
    final ifsc = value.trim().toUpperCase();
    if (ifsc.isEmpty) {
      return 'enter_ifsc_code';
    }
    if (ifsc.length != ifscLength) {
      return 'invalid_ifsc_length';
    }
    if (!_ifscPattern.hasMatch(ifsc)) {
      return 'invalid_ifsc_format';
    }
    return null;
  }
}
