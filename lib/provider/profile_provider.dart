import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/response_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/data/model/response/withdraw_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';
import 'package:sixvalley_vendor_app/data/repository/profile_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/helper/account_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/api_message_helper.dart';
import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/app_token_data.dart';

import '../data/model/response/kyc_model.dart';

class ProfileProvider with ChangeNotifier {
  final ProfileRepo? profileRepo;

  ProfileProvider({required this.profileRepo});

  SellerModel? _userInfoModel;
  SellerModel? get userInfoModel => _userInfoModel;
  int? _userId;
  KYCModel? _kycInfoModel;
  int? get userId => _userId;
  KYCModel? get kycInfoModel => _kycInfoModel;
  String? _profileImage;
  String? get profileImage => _profileImage;
  bool _isDeleting = false;
  bool get isDeleting => _isDeleting;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  WithdrawModel? withdrawModel;
  List<WithdrawModel> methodList = [];
  int? methodSelectedIndex = 0;
  List<int?> methodsIds = [];

  Future<ResponseModel> getSellerInfo() async {
    ResponseModel responseModel;
    ApiResponse apiResponse = await profileRepo!.getSellerInfo();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final body = apiResponse.response!.data;
      if (body is! Map) {
        responseModel = ResponseModel(false, 'Invalid seller profile response');
        notifyListeners();
        return responseModel;
      }
      final sellerMap = AccountStatusHelper.extractSellerMap(body);
      if (sellerMap == null) {
        responseModel = ResponseModel(false, 'Invalid seller profile response');
        notifyListeners();
        return responseModel;
      }
      _userInfoModel = SellerModel.fromJson(sellerMap);
      _userId = _userInfoModel!.id;
      await MyToken.setUserID(_userId.toString());
      await MyToken.setUserType(_userInfoModel!.type ?? '');
      _profileImage = _userInfoModel!.image;
      responseModel = ResponseModel(true, 'successful');
    } else {
      final errorMessage = ApiMessageHelper.fromApiResponse(apiResponse) ??
          'Unable to load profile';
      if (kDebugMode) {
        print(errorMessage);
      }
      responseModel = ResponseModel(false, errorMessage);
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return responseModel;
  }

  Future<KYCModel?> getUserKYC(BuildContext context, String userId) async {
    ApiResponse apiResponse = await profileRepo!.getKYC(userId);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final body = apiResponse.response!.data;
      final kycData = body is Map ? body['data'] : null;
      if (kycData != null && kycData is Map) {
        _kycInfoModel =
            KYCModel.fromJson(Map<String, dynamic>.from(kycData));
      } else {
        _kycInfoModel = null;
        if (kDebugMode) {
          print('KYC data not found for user $userId');
        }
      }
    } else {
      _kycInfoModel = null;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return kycInfoModel;
  }

  Future<ResponseModel> updateKYC(KYCModel updateUserModel, File? pan,
      File? addharf, File? addharb, File? passBook, String token) async {
    _isLoading = true;
    notifyListeners();

    ResponseModel responseModel;
    http.StreamedResponse response = await profileRepo!
        .updateKYCR(updateUserModel, pan, addharf, addharb, passBook, token);
    _isLoading = false;
    if (response.statusCode == 200) {
      Map map = jsonDecode(await response.stream.bytesToString());
      print("object RESPOMSE $map");
      bool? message = map["status"];
      // _userInfoModel = updateUserModel;
      responseModel = ResponseModel(true, map.toString());
      if (kDebugMode) {
        print(message);
      }
    } else {
      if (kDebugMode) {
        print('${response.statusCode} ${response.reasonPhrase}');
      }
      responseModel = ResponseModel(
        false,
        '${response.statusCode} ${response.reasonPhrase}',
      );
    }

    notifyListeners();
    return responseModel;
  }

  Future<ResponseModel> updateUserInfo(
      SellerModel updateUserModel,
      SellerBody seller,
      File? file,
      String token,
      String password,
      {String? shopName,
      String? latitude,
      String? longitude,
      File? shopLogo,
      XFile? shopBanner,
      XFile? secondaryBanner,
      File? aadhar,
      File? aadharBack,
      File? panCard}) async {
    _isLoading = true;
    notifyListeners();

    ResponseModel responseModel;
    http.StreamedResponse response = await profileRepo!.updateProfile(
        updateUserModel,
        seller,
        file,
        token,
        password,
        shopName: shopName,
        latitude: latitude,
        longitude: longitude,
        shopLogo: shopLogo,
        shopBanner: shopBanner,
        secondaryBanner: secondaryBanner,
        aadhar: aadhar,
        aadharBack: aadharBack,
        panCard: panCard);
    _isLoading = false;
    final httpResponse = await http.Response.fromStream(response);
    dynamic responseData;
    try {
      responseData = jsonDecode(httpResponse.body);
    } catch (_) {
      responseData = httpResponse.body;
    }
    if (kDebugMode) {
      print(
          'Profile update ${httpResponse.statusCode}: ${httpResponse.body}');
    }

    final apiMessage = ApiMessageHelper.extractMessage(responseData);
    final isSuccess = httpResponse.statusCode == 200 &&
        (responseData is! Map ||
            responseData['status'] != false &&
            responseData['success'] != false);

    if (isSuccess) {
      final sellerMap = AccountStatusHelper.extractSellerMap(responseData);
      if (sellerMap != null) {
        _userInfoModel = SellerModel.fromJson(sellerMap);
      } else {
        _userInfoModel = updateUserModel;
      }
      responseModel = ResponseModel(
          true, apiMessage ?? 'Profile updated successfully');
    } else {
      responseModel = ResponseModel(
        false,
        apiMessage ??
            '${httpResponse.statusCode} ${httpResponse.reasonPhrase ?? 'Update failed'}',
      );
    }
    notifyListeners();
    return responseModel;
  }

  static const String noWithdrawMethodMessage =
      'No withdrawal method is available right now. Please try again later or contact support.';

  List<String> inputValueList = [];
  bool validityCheck = false;

  void checkValidity() {
    for (int i = 0; i < inputValueList.length; i++) {
      if (inputValueList[i].isEmpty) {
        inputValueList.clear();
        validityCheck = true;
        notifyListeners();
      }
    }
  }

  Future<void> updateBalance(String balance, BuildContext context) async {
    final methodIndex = methodSelectedIndex ?? 0;
    if (methodIndex >= methodList.length) {
      showCustomSnackBar(noWithdrawMethodMessage, context, isToaster: true);
      return;
    }
    final methodId = methodList[methodIndex].id;

    _isLoading = true;
    notifyListeners();

    try {
      inputValueList.clear();
      for (TextEditingController textEditingController
          in inputFieldControllerList) {
        inputValueList.add(textEditingController.text.trim());
      }
      ApiResponse apiResponse = await profileRepo!.withdrawBalance(
          keyList, inputValueList, methodId, balance);
      if (kDebugMode) {
        print(
            '$balance/${keyList.toString()}/${inputValueList.toString()}/$methodId');
      }

      if (_isSuccessfulResponse(apiResponse)) {
        inputValueList.clear();
        if (context.mounted) {
          Navigator.pop(context);
        }
        showCustomSnackBar(
            _extractResponseMessage(apiResponse) ??
                getTranslated('withdraw_request_sent_successfully', context),
            context,
            isToaster: true,
            isError: false);
        _refreshWalletAfterWithdraw(context);
        return;
      }

      inputValueList.clear();
      final message = _extractResponseMessage(apiResponse);
      if (message != null &&
          message.toLowerCase().contains('invalid withdraw request')) {
        showCustomSnackBar(
          userInfoModel?.withdrawLimitMessage() ?? message,
          context,
          isToaster: true,
        );
      } else if (message != null && message.isNotEmpty) {
        showCustomSnackBar(message, context, isToaster: true);
      } else {
        ApiChecker.checkApi(apiResponse);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshWalletAfterWithdraw(BuildContext context) async {
    await getSellerInfo();
    if (!context.mounted) return;
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    await transactionProvider.initget_wallet_transaction();
  }

  void resetWithdrawLoading() {
    _isLoading = false;
    notifyListeners();
  }

  bool _isSuccessfulResponse(ApiResponse response) {
    if (response.response == null) return false;
    final statusCode = response.response!.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) return false;
    final data = response.response!.data;
    if (data is Map && data.containsKey('status')) {
      final status = data['status'];
      if (status is bool) return status;
      if (status is num) return status != 0;
      return status.toString() != '0' && status.toString().toLowerCase() != 'false';
    }
    return true;
  }

  String? _extractResponseMessage(ApiResponse response) {
    final fromHelper = ApiMessageHelper.fromApiResponse(response);
    if (fromHelper != null && fromHelper.isNotEmpty) return fromHelper;

    if (response.error != null) {
      if (response.error is String) return response.error.toString();
      if (response.error is ErrorResponse) {
        final errors = (response.error as ErrorResponse).errors;
        if (errors != null && errors.isNotEmpty) {
          return errors.first.message;
        }
      }
    }
    return null;
  }

  Future<ApiResponse> deleteCustomerAccount(BuildContext context) async {
    _isDeleting = true;
    notifyListeners();
    ApiResponse apiResponse = await profileRepo!.deleteUserAccount();
    if (apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      Map map = apiResponse.response!.data;
      String? message = map['message'];
      showCustomSnackBar(message, Get.context!,
          isToaster: true, isError: false);
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return apiResponse;
  }

  void setTitle(int index, String title) {
    inputFieldControllerList[index].text = title;
  }

  List<TextEditingController> inputFieldControllerList = [];

  static const Set<String> _bankWithdrawFieldNames = {
    'bank_name',
    'account_holder_name',
    'account_number',
    'ifsc_code',
  };

  String? withdrawFieldValue(String? inputName) {
    final seller = userInfoModel;
    if (seller == null || inputName == null) return null;
    switch (inputName) {
      case 'bank_name':
        return seller.bankName?.trim();
      case 'account_holder_name':
        return seller.holderName?.trim();
      case 'account_number':
        return seller.accountNo?.trim();
      case 'ifsc_code':
        if (seller.ifsc != null && seller.ifsc!.trim().isNotEmpty) {
          return seller.ifsc!.trim().toUpperCase();
        }
        return seller.branch?.trim();
      default:
        return null;
    }
  }

  /// Bank fields come from the saved Bank Info. Other methods (e.g. UPI) can ask for the
  /// account holder name too, and there the seller has to be able to type it.
  bool isWithdrawFieldReadOnly(String? inputName) {
    if (inputName == null || !isBankTransferMethodSelected()) return false;
    return _bankWithdrawFieldNames.contains(inputName);
  }

  bool isBankTransferMethodSelected() {
    if (methodList.isEmpty || methodSelectedIndex == null) return false;
    final methodName =
        methodList[methodSelectedIndex!].methodName?.toLowerCase() ?? '';
    return methodName.contains('bank');
  }

  bool get hasSavedBankInfoForWithdraw {
    final seller = userInfoModel;
    if (seller == null) return false;
    return (seller.bankName ?? '').trim().isNotEmpty &&
        (seller.holderName ?? '').trim().isNotEmpty &&
        (seller.accountNo ?? '').trim().isNotEmpty &&
        ((seller.ifsc ?? '').trim().isNotEmpty ||
            (seller.branch ?? '').trim().isNotEmpty);
  }

  void getInputFieldList() {
    inputFieldControllerList = [];
    if (methodList.isEmpty || methodSelectedIndex == null) return;

    final fields = methodList[methodSelectedIndex!].methodFields ?? [];
    for (final field in fields) {
      final controller = TextEditingController();
      final prefilled = withdrawFieldValue(field.inputName);
      if (prefilled != null && prefilled.isNotEmpty) {
        controller.text = prefilled;
      }
      inputFieldControllerList.add(controller);
    }
  }

  List<String?> keyList = [];

  void setMethodTypeIndex(int? index, {bool notify = true}) {
    methodSelectedIndex = index;
    keyList = [];
    if (methodList.isNotEmpty && methodSelectedIndex != null) {
      final fields = methodList[methodSelectedIndex!].methodFields;
      if (fields != null) {
        for (final field in fields) {
          keyList.add(field.inputName);
        }
      }
      getInputFieldList();
    }

    if (notify) {
      notifyListeners();
    }
  }

  Future<void> getWithdrawMethods(BuildContext context) async {
    methodList = [];
    methodsIds = [];
    methodSelectedIndex = 0;
    keyList = [];
    inputFieldControllerList = [];
    ApiResponse response = await profileRepo!.getDynamicWithDrawMethod();
    if (response.response != null && response.response!.statusCode == 200) {
      final data = response.response!.data;
      if (data is List) {
        for (final method in data) {
          if (method is Map) {
            methodList.add(WithdrawModel.fromJson(
                Map<String, dynamic>.from(method)));
          }
        }
      }
      if (methodList.isNotEmpty) {
        setMethodTypeIndex(0, notify: false);
      }
      for (int index = 0; index < methodList.length; index++) {
        methodsIds.add(methodList[index].id);
      }
    } else {
      ApiChecker.checkApi(response);
    }

    notifyListeners();
  }
}
