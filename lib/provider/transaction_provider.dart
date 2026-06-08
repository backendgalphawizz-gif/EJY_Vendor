import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/get_wallet_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/month_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/transaction_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/year_model.dart';
import 'package:sixvalley_vendor_app/data/repository/transaction_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';

import '../data/model/response/bonus_transaction.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepo? transactionRepo;

  TransactionProvider({required this.transactionRepo});

  List<TransactionModel>? _transactionList;
  List<BonusTransaction>? _bonustransactionList;
  late List<TransactionModel> _allTransactionList;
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
  int get transactionTypeIndex => _transactionTypeIndex;

  void setIndex(BuildContext context, int index) {
    _transactionTypeIndex = index;
    if (_transactionTypeIndex == 0) {
      getTransactionList(context, 'all', '', '');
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
      BuildContext context, status, from, to) async {
    ApiResponse apiResponse =
        await transactionRepo!.getTransactionList(status, from, to);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _transactionList = [];
      _allTransactionList = [];
      final items = _extractTransactionItems(apiResponse.response!.data);
      for (final item in items) {
        final model = TransactionModel.fromJson(item);
        _transactionList!.add(model);
        _allTransactionList.add(model);
      }
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> getBonusList(BuildContext context, int? id) async {
    ApiResponse apiResponse = await transactionRepo!.getBonusTransaction(id);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _bonustransactionList = [];
      final body = apiResponse.response!.data;
      final items = _extractTransactionItems(body);
      for (final item in items) {
        _bonustransactionList!.add(BonusTransaction.fromJson(item));
      }
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> addMoney(BuildContext context, tid, amount) async {
    amount = amount / 100;
    ApiResponse apiResponse =
        await transactionRepo!.getAddmoney(tid, amount.toString());
    // await transactionRepo!.getTransactionList(tid, amount);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      // return true;
      // _transactionList = [];
      // _allTransactionList = [];
      // apiResponse.response!.data.forEach((transaction) {
      //   _transactionList!.add(TransactionModel.fromJson(transaction));
      //   _allTransactionList.add(TransactionModel.fromJson(transaction));
      // });
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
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
    notifyListeners();

    ApiResponse apiResponse =
        await transactionRepo!.initget_wallet_transaction();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final body = apiResponse.response!.data;
      if (body is Map) {
        _walletList =
            WalletModel.fromJson(Map<String, dynamic>.from(body)).data ?? [];
      } else {
        final items = _extractTransactionItems(body);
        _walletList = items
            .map((e) => WalletData.fromJson(e))
            .toList();
      }
    } else {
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
