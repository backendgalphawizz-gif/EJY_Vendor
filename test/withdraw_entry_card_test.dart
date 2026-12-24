import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/config_model.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/screens/transaction/widget/transaction_widget.dart';

class _Rupees extends SplashProvider {
  _Rupees() : super(splashRepo: null);

  @override
  ConfigModel? get configModel =>
      ConfigModel(currencyModel: 'single_currency', decimalPointSettings: 2);

  @override
  CurrencyList? get myCurrency => CurrencyList(symbol: '₹');
}

void main() {
  Future<void> pump(WidgetTester tester, String status, String remark) =>
      tester.pumpWidget(ChangeNotifierProvider<SplashProvider>(
        create: (_) => _Rupees(),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalletTransactionEntryCard(
                displayId: 'WD-15',
                amount: 50.25,
                paidAmount: 50.25,
                type: 'Debit',
                source: 'withdraw',
                remark: remark,
                status: status,
              ),
            ),
          ),
        ),
      ));

  testWidgets('decided withdrawal keeps its title and shows the admin note',
      (tester) async {
    await pump(tester, 'disburse', 'UTR 123');
    expect(find.text('Withdraw request'), findsOneWidget);
    expect(find.text('UTR 123'), findsOneWidget);
    expect(find.text('approved'), findsOneWidget);
  });

  testWidgets('new withdrawal is pending and has no note', (tester) async {
    await pump(tester, 'hold', 'Withdraw request');
    expect(find.text('Withdraw request'), findsOneWidget);
    expect(find.text('Note'), findsNothing);
    expect(find.text('pending'), findsOneWidget);
  });
}
