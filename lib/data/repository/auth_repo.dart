import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/dio/dio_client.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/exception/api_error_handler.dart';
import 'package:sixvalley_vendor_app/helper/api_message_helper.dart';
import 'package:sixvalley_vendor_app/data/model/body/register_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/info_field_view.dart';

class AuthRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  AuthRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> checkPhone(String phone, String purpose) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.checkPhoneUri,
        data: {'phone': phone, 'purpose': purpose},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> verifyPhone(String phone, String otp,
      {String? deviceToken}) async {
    try {
      final Map<String, dynamic> data = {'phone': phone, 'otp': otp};
      if (deviceToken != null) {
        data['device_token'] = deviceToken;
      }
      Response response =
          await dioClient!.post(AppConstants.verifyPhoneUri, data: data);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> resendOtpCheckPhone(String phone, String purpose) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.resendOtpCheckPhoneUri,
        data: {'phone': phone, 'purpose': purpose},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> resendRegisterOtp(String phone) async {
    return resendOtpCheckPhone(phone, 'register');
  }

  Future<ApiResponse> login(
      {String? mobile,
      String? password,
      String? deviceToken,
      required bool isOtpLogin,
      String? otp}) async {
    try {
      Response response = await dioClient!.post(
        isOtpLogin == true
            ? AppConstants.verifyPhoneUri
            : AppConstants.loginUri,
        data: isOtpLogin == true
            ? {
                "phone": mobile,
                "otp": otp,
                "device_token": deviceToken ?? ''
              }
            : {
                "email": mobile,
                "password": password,
                "device_token": deviceToken
              },
      );
      print('cjjjjjjjjjjjj:_____${isOtpLogin}______');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> forgetPassword(String identity) async {
    try {
      final trimmedIdentity = identity.trim();
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.forgetPasswordUri}'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'identity': trimmedIdentity}),
      );

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }

      final dioResponse = Response(
        requestOptions: RequestOptions(path: AppConstants.forgetPasswordUri),
        data: decoded,
        statusCode: response.statusCode,
        statusMessage: response.reasonPhrase,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.withSuccess(dioResponse);
      }
      return ApiResponse.withError(
        ApiMessageHelper.extractMessage(decoded) ?? response.body,
      );
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> resetPassword(String identity, String otp,
      String password, String confirmPassword) async {
    try {
      Response response =
          await dioClient!.post(AppConstants.resetPasswordUri, data: {
        "_method": "put",
        "identity": identity.trim(),
        "otp": otp,
        "password": password,
        "confirm_password": confirmPassword
      });
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> verifyOtp(String identity, String otp) async {
    try {
      Response response = await dioClient!.post(AppConstants.verifyOtpUri,
          data: {"identity": identity.trim(), "otp": otp});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> updateToken() async {
    try {
      String? deviceToken = await _getDeviceToken();
      // Never block app launch if topic subscribe fails.
      FirebaseMessaging.instance
          .subscribeToTopic(AppConstants.topic)
          .catchError((Object _, StackTrace __) {});
      Response response = await dioClient!.post(
        AppConstants.tokenUri,
        data: {"_method": "put", "cm_firebase_token": deviceToken ?? ''},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<String?> getDeviceToken() => _getDeviceToken();

  /// FCM token must never hang splash/login. Play builds often fail getToken
  /// until Play App Signing SHA is added in Firebase Console.
  Future<String?> _getDeviceToken() async {
    try {
      // On iOS the FCM token is only available after the APNs token arrives.
      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        for (int i = 0; apnsToken == null && i < 5; i++) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        }
        if (apnsToken == null) return null;
      }

      final String? deviceToken =
          await FirebaseMessaging.instance.getToken().timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          if (kDebugMode) {
            print('FCM getToken timed out');
          }
          return null;
        },
      );

      if (deviceToken != null && kDebugMode) {
        print('--------Device Token---------- $deviceToken');
      }
      return deviceToken;
    } catch (e) {
      if (kDebugMode) {
        print('FCM getToken failed: $e');
      }
      return null;
    }
  }

  // for  user token
  Future<void> saveUserToken(String token) async {
    dioClient!.token = token;
    dioClient!.dio!.options.headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token'
    };

    try {
      await sharedPreferences!.setString(AppConstants.token, token);
    } catch (e) {
      rethrow;
    }
  }

  String getUserToken() {
    return sharedPreferences!.getString(AppConstants.token) ?? "";
  }

  bool isLoggedIn() {
    return sharedPreferences!.containsKey(AppConstants.token);
  }

  Future<bool> clearSharedData() async {
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.topic);
    } catch (_) {}
    await sharedPreferences!.remove(AppConstants.token);
    await sharedPreferences!.remove(AppConstants.currency);
    await sharedPreferences!.remove(AppConstants.userPassword);
    // Clear session identity keys (keep remembered phone/email for login UX).
    await sharedPreferences!.remove('userid');
    await sharedPreferences!.remove('userType');
    await sharedPreferences!.remove('planStatus');
    await sharedPreferences!.remove('userName');
    await sharedPreferences!.remove('deviceToken');
    await sharedPreferences!.remove('fcmToken');
    return true;
  }

  // Remember phone only — never persist passwords in SharedPreferences.
  Future<void> saveUserNumberAndPassword(String number, String password) async {
    try {
      await sharedPreferences!.remove(AppConstants.userPassword);
      await sharedPreferences!.setString(AppConstants.userEmail, number);
    } catch (e) {
      rethrow;
    }
  }

  String getUserEmail() {
    return sharedPreferences!.getString(AppConstants.userEmail) ?? "";
  }

  String getUserPassword() {
    sharedPreferences!.remove(AppConstants.userPassword);
    return "";
  }

  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // If not, request the user to enable location services.
        await Geolocator.openLocationSettings();
        return null;
      }

      // Check and request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied, show an error.
          print("Location permissions are denied.");
          return null;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        print("Location permissions are permanently denied.");
        return null;
      }

      // Fetch the current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      print("Latitude: ${position.latitude}, Longitude: ${position.longitude}");
      return position;
    } catch (e) {
      print("Error getting location: $e");
      return null;
    }
  }

  Future<bool> clearUserNumberAndPassword() async {
    await sharedPreferences!.remove(AppConstants.userPassword);
    return await sharedPreferences!.remove(AppConstants.userEmail);
  }

  Future<ApiResponse> registration(
    XFile? profileImage,
    XFile? shopLogo,
    XFile? shopBanner,
    XFile? secondaryBanner,
    RegisterModel registerModel,
    String type,
    String lat,
    String long,
    XFile? aadharFront,
    XFile? aadharBack,
    XFile? panCard,
  ) async {
    http.MultipartRequest request = http.MultipartRequest('POST',
        Uri.parse('${AppConstants.baseUrl}${AppConstants.registration}'));

    Future<void> attachFile(String field, XFile? file) async {
      if (file == null) return;
      final bytes = await file.readAsBytes();
      request.files.add(http.MultipartFile(
        field,
        file.readAsBytes().asStream(),
        bytes.length,
        filename: basename(file.path),
      ));
    }

    await attachFile('image', profileImage);
    await attachFile('logo', shopLogo);
    await attachFile('banner', shopBanner);
    await attachFile('bottom_banner', secondaryBanner);
    await attachFile('aadhar_front_img', aadharFront);
    await attachFile('aadhar_back_img', aadharBack);
    await attachFile('pan_image', panCard);

    String? deviceToken = await _getDeviceToken();
    Map<String, String> fields = {
      'f_name': registerModel.fName!,
      'device_token': deviceToken ?? '',
      'l_name': registerModel.lName!,
      'phone': registerModel.phone!,
      'email': registerModel.email!,
      'password': registerModel.password!,
      'shop_name': registerModel.shopName!,
      'shop_address': registerModel.shopAddress!,
      'type': type,
      'latitude': lat.toString(),
      'longitude': long.toString(),
      'area': registerModel.area ?? '',
      'zipcode': registerModel.zipCode ?? '',
      'state': registerModel.state ?? '',
      'city': registerModel.city ?? '',
      'gst': registerModel.gstNumber ?? '',
      'pan_number': registerModel.panNumber ?? '',
      'aadhar_number': registerModel.aadharNumber ?? '',
      'otp': registerModel.otp ?? '',
    };

    request.fields.addAll(fields);
    if (kDebugMode) {
      print(
          '=====> praara metet of registratioon ${request.url.path}\n${request.fields}');
    }

    http.StreamedResponse response = await request.send();
    var res = await http.Response.fromStream(response);
    if (kDebugMode) {
      print('=====Response body is here==>${res.body}');
    }

    dynamic responseData;
    try {
      responseData = jsonDecode(res.body);
    } catch (_) {
      responseData = res.body;
    }

    try {
      return ApiResponse.withSuccess(Response(
          statusCode: res.statusCode,
          requestOptions: RequestOptions(path: ''),
          statusMessage: res.reasonPhrase,
          data: responseData));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
