import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' show basename;
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/dio/dio_client.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/exception/api_error_handler.dart';
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:http/http.dart' as http;

import '../model/response/kyc_model.dart';

class ProfileRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  ProfileRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> getSellerInfo() async {
    try {
      final response = await dioClient!.get(AppConstants.sellerUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<http.StreamedResponse> updateProfile(
      SellerModel userInfoModel,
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
    http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${AppConstants.baseUrl}${AppConstants.sellerAndBankUpdate}'));
    request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});

    if (file != null) {
      request.files.add(http.MultipartFile(
          'image', file.readAsBytes().asStream(), file.lengthSync(),
          filename: file.path.split('/').last));
    }
    if (shopLogo != null) {
      request.files.add(http.MultipartFile(
          'logo', shopLogo.readAsBytes().asStream(), shopLogo.lengthSync(),
          filename: shopLogo.path.split('/').last));
    }
    if (shopBanner != null) {
      Uint8List list = await shopBanner.readAsBytes();
      request.files.add(http.MultipartFile(
          'banner', shopBanner.readAsBytes().asStream(), list.length,
          filename: basename(shopBanner.path)));
    }
    if (secondaryBanner != null) {
      Uint8List list = await secondaryBanner.readAsBytes();
      request.files.add(http.MultipartFile('bottom_banner',
          secondaryBanner.readAsBytes().asStream(), list.length,
          filename: basename(secondaryBanner.path)));
    }
    if (aadhar != null) {
      request.files.add(http.MultipartFile(
          'aadhar_front_img', aadhar.readAsBytes().asStream(), aadhar.lengthSync(),
          filename:
              '${DateTime.now().millisecondsSinceEpoch}_${aadhar.path.split('/').last}'));
    }
    if (aadharBack != null) {
      request.files.add(http.MultipartFile(
          'aadhar_back_img',
          aadharBack.readAsBytes().asStream(),
          aadharBack.lengthSync(),
          filename:
              '${DateTime.now().millisecondsSinceEpoch}_${aadharBack.path.split('/').last}'));
    }
    if (panCard != null) {
      request.files.add(http.MultipartFile(
          'pan_image', panCard.readAsBytes().asStream(), panCard.lengthSync(),
          filename:
              '${DateTime.now().millisecondsSinceEpoch}_${panCard.path.split('/').last}'));
    }

    final shopAddress = userInfoModel.address ?? '';
    Map<String, String> fields = {
      '_method': 'put',
      'f_name': userInfoModel.fName!,
      'l_name': userInfoModel.lName!,
      'phone': userInfoModel.phone!,
      'contact': userInfoModel.phone!,
      'type': userInfoModel.type ?? 'service',
      'shop_address': shopAddress,
      'address': shopAddress,
      'state': userInfoModel.state ?? '',
      'city': userInfoModel.city ?? '',
      'area': userInfoModel.area ?? '',
      'zipcode': userInfoModel.zipCode ?? '',
      'gst': userInfoModel.gst ?? '',
    };
    if (shopName != null && shopName.isNotEmpty) {
      fields['shop_name'] = shopName;
    }
    if (latitude != null && latitude.isNotEmpty) {
      fields['latitude'] = latitude;
    }
    if (longitude != null && longitude.isNotEmpty) {
      fields['longitude'] = longitude;
    }
    if (password.isNotEmpty) {
      fields['password'] = password;
    }
    if (kDebugMode) {
      print(fields.toString());
      if (aadhar != null) print('Uploading aadhar_front_img: ${aadhar.path}');
      if (aadharBack != null) {
        print('Uploading aadhar_back_img: ${aadharBack.path}');
      }
      if (panCard != null) print('Uploading pan_image: ${panCard.path}');
    }
    request.fields.addAll(fields);
    http.StreamedResponse response = await request.send();
    return response;
  }

  Future<ApiResponse> getKYC(String userId) async {
    try {
      Map data = {"user_id": "$userId", "type": "seller"};
      final response = await dioClient!.post(AppConstants.getKYC, data: data);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<http.StreamedResponse> updateKYCR(KYCModel userInfoModel, File? pan,
      File? addharf, File? addharb, File? passBook, String token) async {
    http.MultipartRequest request = http.MultipartRequest('POST',
        Uri.parse('${AppConstants.baseUrl}${AppConstants.addKYCProfileUri}'));
    if (token.isNotEmpty) {
      request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});
    }
    if (pan != null) {
      request.files.add(http.MultipartFile(
          'pan_image', pan.readAsBytes().asStream(), pan.lengthSync(),
          filename: pan.path.split('/').last));
    }
    if (addharf != null) {
      request.files.add(http.MultipartFile(
          'adhar_front', addharf.readAsBytes().asStream(), addharf.lengthSync(),
          filename: addharf.path.split('/').last));
    }
    if (addharb != null) {
      request.files.add(http.MultipartFile(
          'adhar_back', addharb.readAsBytes().asStream(), addharb.lengthSync(),
          filename: addharb.path.split('/').last));
    }
    if (passBook != null) {
      request.files.add(http.MultipartFile('passbook_image',
          passBook.readAsBytes().asStream(), passBook.lengthSync(),
          filename: passBook.path.split('/').last));
    }
    Map<String, String> fields = {};

    fields.addAll(<String, String>{
      '_method': 'post',
      'user_id': userInfoModel.user_id.toString()!,
      'type': "seller",
      'pan_number': userInfoModel.pan_number!,
      'adhar_number': userInfoModel.adhar_number!,
      'nomini_name': userInfoModel.nomini_name!,
      'nomini_relation': userInfoModel.nomini_relation!,
      'account_number': userInfoModel.account_number!,
      'holder_name': userInfoModel.holder_name!,
      'ifsc': userInfoModel.ifsc!,
      'bank_name': userInfoModel.bank_name!,
    });

    request.fields.addAll(fields);
    if (kDebugMode) {
      print('========>${fields.toString()}');
    }
    if (kDebugMode) {
      print('========>${request.files.toString()}');
    }
    http.StreamedResponse response = await request.send();

    return response;
  }

  Future<ApiResponse> withdrawBalance(List<String?> typeKey,
      List<String> typeValue, int? id, String balance) async {
    try {
      Map<String?, String> fields = {};

      for (var i = 0; i < typeKey.length; i++) {
        fields.addAll(<String?, String>{typeKey[i]: typeValue[i]});
      }
      fields.addAll(<String, String>{
        'amount': balance,
        'withdraw_method_id': id.toString()
      });

      if (kDebugMode) {
        print('--here is type key =$id');
      }

      print("object ${AppConstants.balanceWithdraw}");
      print("object ${AppConstants.balanceWithdraw}");
      print("object ${fields}");
      Response response =
          await dioClient!.post(AppConstants.balanceWithdraw, data: fields);

      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> deleteUserAccount() async {
    try {
      final response = await dioClient!.get(AppConstants.deleteAccount);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getDynamicWithDrawMethod() async {
    try {
      final response = await dioClient!.get(AppConstants.dynamicWithdrawMethod);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
