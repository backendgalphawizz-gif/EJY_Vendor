import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/get_wallet_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/month_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/transaction_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/year_model.dart';
import 'package:sixvalley_vendor_app/data/repository/transaction_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/helper/api_message_helper.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';

import '../data/model/response/bonus_transaction.dart';

/// Paging state of one list. A new first page makes answers to older requests stale.
class PagedListState {
  int _page = 0;
  int _request = 0;
  bool hasMore = false;
  bool loadingMore = false;

  bool get canLoadMore => hasMore && !loadingMore;

  int start({required bool firstPage}) {
    if (firstPage) {
      _page = 0;
      hasMore = false;
    }
    loadingMore = !firstPage;
    return ++_request;
  }

  int get nextPage => _page + 1;
  bool isCurrent(int request) => request == _request;

  void finish({int? received}) {
    loadingMore = false;
    if (received == null) return;
    _page++;
    hasMore = received >= TransactionRepo.pageSize;
  }
}

class TransactionProvider extends ChangeNotifier {
  final TransactionRepo? transactionRepo;

  TransactionProvider({required this.transactionRepo});

  List<TransactionModel>? _transactionList;
  List<BonusTransaction>? _bonustransactionList;
  List<TransactionModel> _allTransactionList = [];
  List<TransactionModel>? get transactionList => _transactionList;
  List<BonusTransaction>? get bonustransactionList => _bonustransactionList;

  List<MonthModel> _monthItemList = [];
  List<MonthModel> get monthItemList => _monthItemList;
  List<YearModel> _yearList = [];
  List<YearModel> get yearList => _yearList;
  int _yearIndex = 0;
  int _monthIndex = 0;
  int get yearIndex => _yearIndex;
  int get monthIndex => _monthIndex;
  List<int?> _yearIds = [];
  List<WalletData?> _walletList = [];
  bool _walletLoading = false;
  List<int?> _monthIds = [];
  List<WalletData?> get walletList => _walletList;
  bool get walletLoading => _walletLoading;
  List<int?> get yearIds => _yearIds;
  List<int?> get monthIds => _monthIds;

  int _transactionTypeIndex = 0;
  final PagedListState transactionPaging = PagedListState();
  final PagedListState bonusPaging = PagedListState();
  final PagedListState walletPaging = PagedListState();
  Future<ApiResponse> Function(int page)? _transactionQuery;
  int get transactionTypeIndex => _transactionTypeIndex;

  void setIndex(BuildContext context, int index) {
    _transactionTypeIndex = index;
    if (_transactionTypeIndex == 0) {
      getTransactionList(context, 'all', '', '', type: 'withdraw');
    } else if (_transactionTypeIndex == 1) {
      getTransactionList(context, 'pending', '', '');
    } else if (_transactionTypeIndex == 2) {
      getTransactionList(context, 'approve', '', '');
    } else if (_transactionTypeIndex == 3) {
      getTransactionList(context, 'deny', '', '');
    }
    notifyListeners();
  }

  void setYearIndex(int index, bool notify) {
    _yearIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  void setMonthIndex(int index, bool notify) {
    _monthIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> getTransactionList(
      BuildContext context, status, from, to,
      {String type = 'all'}) async {
    _transactionQuery = (page) => transactionRepo!
        .getTransactionList(status, from, to, type: type, page: page);
    await _loadTransactions(firstPage: true);
  }

  Future<void> loadMoreTransactions() async {
    if (!transactionPaging.canLoadMore) return;
    await _loadTransactions(firstPage: false);
  }

  Future<void> _loadTransactions({required bool firstPage}) async {
    // The wallet screen and the Withdrawal tab share this list: only the last request counts.
    final request = transactionPaging.start(firstPage: firstPage);
    if (!firstPage) notifyListeners();
    final apiResponse = await _transactionQuery!(transactionPaging.nextPage);
    if (!transactionPaging.isCurrent(request)) return;
    if (apiResponse.response?.statusCode == 200) {
      final items = _extractTransactionItems(apiResponse.response!.data)
          .map((item) => TransactionModel.fromJson(item))
          .toList();
      _allTransactionList = [if (!firstPage) ..._allTransactionList, ...items];
      _transactionList = [if (!firstPage) ...?_transactionList, ...items];
      transactionPaging.finish(received: items.length);
    } else {
      transactionPaging.finish();
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> getBonusList() => _loadBonus(firstPage: true);

  Future<void> loadMoreBonus() async {
    if (bonusPaging.canLoadMore) await _loadBonus(firstPage: false);
  }

  Future<void> _loadBonus({required bool firstPage}) async {
    final request = bonusPaging.start(firstPage: firstPage);
    if (!firstPage) notifyListeners();
    final apiResponse =
        await transactionRepo!.getBonusTransaction(page: bonusPaging.nextPage);
    if (!bonusPaging.isCurrent(request)) return;
    if (apiResponse.response?.statusCode == 200) {
      final items = _extractTransactionItems(apiResponse.response!.data)
          .map((item) => BonusTransaction.fromJson(item))
          .toList();
      _bonustransactionList = [
        if (!firstPage) ...?_bonustransactionList,
        ...items
      ];
      bonusPaging.finish(received: items.length);
    } else {
      bonusPaging.finish();
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  /// Credits a Razorpay payment. Returns null on success, else the message to show.
  Future<String?> addMoney(String paymentId, double rupees) async {
    final apiResponse = await transactionRepo!
        .getAddmoney(paymentId, rupees.toStringAsFixed(2));
    final data = apiResponse.response?.data;
    // The server answers 200 with status false when the payment is not accepted.
    final ok = apiResponse.response?.statusCode == 200 &&
        !(data is Map && data['status'] == false);
    if (ok) return null;
    if (apiResponse.response?.statusCode != 200) {
      ApiChecker.checkApi(apiResponse);
    }
    return ApiMessageHelper.fromApiResponse(apiResponse) ??
        'Could not add money to your wallet';
  }

  // Future<void> addFundMoney(BuildContext context, tid, amount) async {
  //   amount = amount / 100;
  //   ApiResponse apiResponse =
  //       await transactionRepo!.getFundmoney(tid, amount.toString());
  //   // await transactionRepo!.getTransactionList(tid, amount);
  //   if (apiResponse.response != null &&
  //       apiResponse.response!.statusCode == 200) {
  //     // return true;
  //     // _transactionList = [];
  //     // _allTransactionList = [];
  //     // apiResponse.response!.data.forEach((transaction) {
  //     //   _transactionList!.add(TransactionModel.fromJson(transaction));
  //     //   _allTransactionList.add(TransactionModel.fromJson(transaction));
  //     // });
  //   } else {
  //     ApiChecker.checkApi(apiResponse);
  //   }
  //   notifyListeners();
  // }

  void filterTransaction(int month, int year, BuildContext context) async {
    if (month == 1) {
      _transactionList = [];
      _transactionList!.addAll(_allTransactionList);
    } else {
      _transactionList = [];
      for (var transaction in _allTransactionList) {
        if (DateConverter.getMonthIndex(transaction.createdAt!) == month &&
            DateConverter.getYear(transaction.createdAt!) == year) {
          _transactionList!.add(transaction);
        }
      }
    }
    notifyListeners();
  }

  void initMonthTypeList() async {
    _monthIds = [];
    _monthIds.add(0);
    ApiResponse apiResponse = await transactionRepo!.getMonthTypeList();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _monthItemList = [];
      _monthItemList.addAll(apiResponse.response!.data);
      _monthIndex = 0;
      for (int index = 0; index < _monthItemList.length; index++) {
        _monthIds.add(_monthItemList[index].id);
      }
      notifyListeners();
    } else {
      if (kDebugMode) {
        print(apiResponse.error.toString());
      }
    }
  }

  void initYearList() async {
    _yearIds = [];
    _yearIds.add(0);
    ApiResponse apiResponse = await transactionRepo!.getYearList();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _yearList = [];
      _yearList.addAll(apiResponse.response!.data);

      _yearIndex = 0;
      for (int index = 0; index < _yearList.length; index++) {
        _yearIds.add(_yearList[index].id);
      }
      notifyListeners();
    } else {
      if (kDebugMode) {
        print(apiResponse.error.toString());
      }
    }
  }

  Future<void> initget_wallet_transaction() async {
    _walletLoading = true;
    _walletList = [];
    await _loadWallet(firstPage: true);
  }

  Future<void> loadMoreWallet() async {
    if (walletPaging.canLoadMore) await _loadWallet(firstPage: false);
  }

  Future<void> _loadWallet({required bool firstPage}) async {
    final request = walletPaging.start(firstPage: firstPage);
    notifyListeners();
    final apiResponse = await transactionRepo!
        .initget_wallet_transaction(page: walletPaging.nextPage);
    if (!walletPaging.isCurrent(request)) return;
    if (apiResponse.response?.statusCode == 200) {
      final items = _extractTransactionItems(apiResponse.response!.data)
          .map((item) => WalletData.fromJson(item))
          .toList();
      _walletList = [if (!firstPage) ..._walletList, ...items];
      walletPaging.finish(received: items.length);
    } else {
      walletPaging.finish();
      if (kDebugMode) {
        print(apiResponse.error.toString());
      }
    }
    _walletLoading = false;
    notifyListeners();
  }

  List<Map<String, dynamic>> _extractTransactionItems(dynamic body) {
    if (body is Map && body['data'] is List) {
      final dataList = body['data'] as List;
      return dataList
          .map((e) => e is Map ? Map<String, dynamic>.from(e) : null)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (body is List) {
      return body
          .map((e) => e is Map ? Map<String, dynamic>.from(e) : null)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return [];
  }

  final int _selectedItem = 0;
  int get selectedItem => _selectedItem;
  String _startDate = 'dd-mm-yyyy';
  String get startDate => _startDate;
  String _endDate = 'dd-mm-yyyy';
  String get endDate => _endDate;

  Future<void> selectDate(
      BuildContext context, String startDate, String endDate) async {
    _startDate = startDate;
    _endDate = endDate;
    getTransactionList(context, 'all', _startDate, _endDate);
    notifyListeners();
  }
}
