import 'package:flutter_test/flutter_test.dart';
import 'package:sixvalley_vendor_app/data/model/response/withdraw_model.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';

WithdrawModel _method(int id, String name, List<String> fields) =>
    WithdrawModel.fromJson({
      'id': id,
      'method_name': name,
      'method_fields': [
        for (final field in fields)
          {
            'input_type': 'text',
            'input_name': field,
            'placeholder': field,
            'is_required': 1
          },
      ],
    });

void main() {
  test('account holder name is locked for bank transfer, editable for UPI', () {
    final provider = ProfileProvider(profileRepo: null)
      ..methodList = [
        _method(1, 'Bank Transfer', ['account_holder_name', 'account_number']),
        _method(2, 'UPI', ['upi_id', 'account_holder_name']),
      ];

    provider.setMethodTypeIndex(0);
    expect(provider.isWithdrawFieldReadOnly('account_holder_name'), isTrue);
    expect(provider.isWithdrawFieldReadOnly('account_number'), isTrue);

    provider.setMethodTypeIndex(1);
    expect(provider.isWithdrawFieldReadOnly('upi_id'), isFalse);
    expect(provider.isWithdrawFieldReadOnly('account_holder_name'), isFalse);
    expect(provider.keyList, ['upi_id', 'account_holder_name']);
  });
}
