import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/repository/transaction_repo.dart';
import 'package:sixvalley_vendor_app/helper/booking_payment_helper.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/view/base/booking_payment_info_section.dart';
import 'package:sixvalley_vendor_app/view/base/paged_list_view.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class _FakeRepo extends TransactionRepo {
  _FakeRepo(this.total) : super(dioClient: null);
  final int total;
  final pages = <int>[];
  bool fail = false;

  @override
  Future<ApiResponse> initget_wallet_transaction({int page = 1}) async {
    pages.add(page);
    if (fail) return ApiResponse.withError('offline');
    const size = TransactionRepo.pageSize;
    final left = (total - (page - 1) * size).clamp(0, size);
    return ApiResponse.withSuccess(Response(
      requestOptions: RequestOptions(path: ''),
      statusCode: 200,
      data: {
        'data': [
          for (var i = 0; i < left; i++) {'transaction_id': 'T$page-$i'}
        ]
      },
    ));
  }
}

void main() {
  test('wallet history loads every page once and recovers from a failure',
      () async {
    final repo = _FakeRepo(TransactionRepo.pageSize * 2 + 5);
    final provider = TransactionProvider(transactionRepo: repo);
    await provider.initget_wallet_transaction();
    expect(provider.walletList.length, TransactionRepo.pageSize);

    repo.fail = true;
    await provider.loadMoreWallet();
    expect(provider.walletList.length, TransactionRepo.pageSize);
    expect(provider.walletPaging.canLoadMore, isTrue);

    repo.fail = false;
    await Future.wait([provider.loadMoreWallet(), provider.loadMoreWallet()]);
    await provider.loadMoreWallet();
    await provider.loadMoreWallet();
    expect(provider.walletList.length, repo.total);
    expect(repo.pages, [1, 2, 2, 3]);
  });

  test('a reload wins over a page still loading', () async {
    final repo = _FakeRepo(TransactionRepo.pageSize * 2);
    final provider = TransactionProvider(transactionRepo: repo);
    await provider.initget_wallet_transaction();
    final more = provider.loadMoreWallet();
    await Future.wait([more, provider.initget_wallet_transaction()]);
    expect(provider.walletList.length, TransactionRepo.pageSize);
    expect(provider.walletLoading, isFalse);
  });

  testWidgets('list asks for the next page only near its end', (tester) async {
    var asked = 0;
    await tester.pumpWidget(MaterialApp(
      home: PagedListView(
        itemCount: 30,
        hasMore: true,
        loadingMore: false,
        onLoadMore: () => asked++,
        itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$i')),
      ),
    ));
    expect(asked, 0);
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(find.text('Load more'), findsOneWidget);
  });

  test('booking amount keeps paise and counts wallet-only bookings', () {
    String amount(Map<String, dynamic> json) =>
        BookingPaymentHelper.rupee(BookingPaymentHelper.totalAmount(
            Data.fromJson(json)));
    expect(amount({'paid_amount': 499.5}), '₹499.50');
    expect(amount({'paid_amount': '205.00'}), '₹205');
    expect(amount({'paid_amount': 0, 'wallet_amount': '300.25'}), '₹300.25');
    expect(amount({'paid_amount': 0, 'payable_amount': 410}), '₹410');
  });

  test('bookings survive decimal wallet, price and text numbers', () {
    final list = MyBookingModel.fromJson({
      'status': true,
      'data': [
        {
          'id': 1,
          'paid_amount': 999.5,
          'user': {'id': '3', 'wallet_balance': 3000.5, 'is_active': true},
          'service': {'id': 9, 'unit_price': 1000.75, 'discount': 0.5, 'tax': '18'},
        }
      ],
    }).data;
    expect(list.length, 1);
    expect(list.first.user!.walletBalance, 3000.5);
    expect(list.first.orderSummary.subTotal, 1000.75);
  });

  testWidgets('unpaid online booking shows one message', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: BookingPaymentInfoSection(
        booking: Data.fromJson(
            {'payment_method': 'razor_pay', 'is_paid': 0, 'paid_amount': 500}),
      ),
    ));
    expect(find.textContaining('earnings will be'), findsOneWidget);
    expect(find.textContaining('not confirmed yet'), findsOneWidget);
  });
}
