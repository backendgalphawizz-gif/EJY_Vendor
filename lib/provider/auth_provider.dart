import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixvalley_vendor_app/data/model/body/register_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/response_model.dart';
import 'package:sixvalley_vendor_app/data/repository/auth_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/helper/account_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/api_message_helper.dart';
import 'package:sixvalley_vendor_app/helper/image_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepo? authRepo;
  AuthProvider({required this.authRepo});
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String _loginErrorMessage = '';
  String get loginErrorMessage => _loginErrorMessage;
  XFile? _sellerProfileImage;
  XFile? _shopLogo;
  XFile? _aadharFront;
  XFile? _aadharBack;
  XFile? _panCard;
  XFile? _shopBanner;
  XFile? secondaryBanner;
  XFile? get sellerProfileImage => _sellerProfileImage;
  XFile? get shopLogo => _shopLogo;
  XFile? get shopBanner => _shopBanner;
  XFile? get aadharCard => _aadharFront;
  XFile? get aadharFrontImage => _aadharFront;
  XFile? get aadharBackImage => _aadharBack;
  XFile? get panCard => _panCard;
  bool? _isTermsAndCondition = false;
  bool? get isTermsAndCondition => _isTermsAndCondition;
  bool _isActiveRememberMe = false;
  bool get isActiveRememberMe => _isActiveRememberMe;
  int _selectionTabIndex = 1;
  int get selectionTabIndex => _selectionTabIndex;
  final Map<String, String> _registerFieldErrors = {};
  String? registerFieldError(String key) => _registerFieldErrors[key];

  void setRegisterFieldErrors(Map<String, String?> errors) {
    errors.forEach((key, value) {
      if (value == null || value.isEmpty) {
        _registerFieldErrors.remove(key);
      } else {
        _registerFieldErrors[key] = value;
      }
    });
    notifyListeners();
  }

  void clearRegisterFieldError(String key) {
    if (_registerFieldErrors.remove(key) != null) {
      notifyListeners();
    }
  }

  void clearRegisterFieldErrors() {
    if (_registerFieldErrors.isEmpty) return;
    _registerFieldErrors.clear();
    notifyListeners();
  }

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController shopNameController = TextEditingController();
  TextEditingController shopAddressController = TextEditingController();
  TextEditingController latController = TextEditingController();
  TextEditingController longController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController gstController = TextEditingController();
  TextEditingController panNumberController = TextEditingController();
  TextEditingController aadharNumberController = TextEditingController();

  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode emailNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();
  FocusNode confirmPasswordNode = FocusNode();
  FocusNode shopNameNode = FocusNode();
  FocusNode shopAddressNode = FocusNode();
  FocusNode gstNode = FocusNode();
  FocusNode panNumberNode = FocusNode();
  FocusNode aadharNumberNode = FocusNode();

  Future<ApiResponse> login(BuildContext context,
      {String? mobile,
      String? password,
      required bool isOtpLogin,
      String? otp,
      bool showErrorSnackBar = true}) async {
    _isLoading = true;
    _loginErrorMessage = '';
    notifyListeners();
    final String? deviceToken = await authRepo!.getDeviceToken();
    ApiResponse apiResponse = await authRepo!.login(
        mobile: mobile,
        password: password,
        isOtpLogin: isOtpLogin,
        otp: otp,
        deviceToken: deviceToken);

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final data = apiResponse.response!.data;
      final apiMessage = ApiMessageHelper.extractMessage(data);
      final inactiveFallback = getTranslated('account_inactive_message', context) ??
          'Your vendor account is inactive. Please contact the administrator for assistance.';
      final token = AccountStatusHelper.extractLoginToken(data);

      if (token != null) {
        await authRepo!.saveUserToken(token);
        // Login API does not reliably store device_token; push it explicitly.
        authRepo!.updateToken();
        _loginErrorMessage = '';
        _isLoading = false;
        notifyListeners();
        return apiResponse;
      }

      if (AccountStatusHelper.shouldBlockLogin(
        apiMessage: apiMessage,
        data: data,
      )) {
        _isLoading = false;
        _showLoginFailure(
          context,
          apiMessage?.trim().isNotEmpty == true
              ? apiMessage!.trim()
              : inactiveFallback,
          showSnackBar: showErrorSnackBar,
        );
        notifyListeners();
        return apiResponse;
      }

      if (data is Map &&
          data.containsKey('status') &&
          !_readBool(data['status'])) {
        _isLoading = false;
        final failureMessage = apiMessage ??
            _loginOtpFailureMessage(context, isOtpLogin);
        _showLoginFailure(
          context,
          failureMessage,
          showSnackBar: showErrorSnackBar,
        );
        notifyListeners();
        return apiResponse;
      }

      _isLoading = false;
      _showLoginFailure(
        context,
        apiMessage ?? _loginOtpFailureMessage(context, isOtpLogin),
        showSnackBar: showErrorSnackBar,
      );
      notifyListeners();
      return apiResponse;
    } else {
      _isLoading = false;
      final apiMessage = _extractResponseMessage(apiResponse);
      final inactiveFallback = getTranslated('account_inactive_message', context) ??
          'Your vendor account is inactive. Please contact the administrator for assistance.';
      _showLoginFailure(
        context,
        AccountStatusHelper.isInactiveAccountMessage(apiMessage)
            ? (apiMessage?.trim().isNotEmpty == true
                ? apiMessage!.trim()
                : inactiveFallback)
            : apiMessage ?? _loginOtpFailureMessage(context, isOtpLogin),
        showSnackBar: showErrorSnackBar,
      );
    }
    notifyListeners();
    return apiResponse;
  }

  void clearLoginErrorMessage() {
    _loginErrorMessage = '';
    notifyListeners();
  }

  void setLoginErrorMessage(String message) {
    _loginErrorMessage = message;
    notifyListeners();
  }

  String _loginOtpFailureMessage(BuildContext context, bool isOtpLogin) {
    if (isOtpLogin) {
      return getTranslated('invalid_or_expired_login_otp', context) ??
          'Invalid or expired OTP. Please try again.';
    }
    return getTranslated('invalid_credential_or_account_not_verified_yet',
            context) ??
        'Invalid credential or account not verified yet';
  }

  void _showLoginFailure(BuildContext context, String message,
      {bool showSnackBar = true}) {
    _loginErrorMessage = message;
    if (showSnackBar) {
      showCustomSnackBar(message, context);
    }
    notifyListeners();
  }

  String _inactiveAccountMessage(BuildContext context) {
    return getTranslated('account_inactive_message', context) ??
        'Your vendor account is inactive. Please contact the administrator for assistance.';
  }

  Future<void> logoutInactiveAccount(BuildContext context, {String? message}) {
    clearLoginOtpState();
    return clearSharedData().then((_) {
      showCustomSnackBar(
          AccountStatusHelper.resolveInactiveMessage(
            apiMessage: message,
            fallback: getTranslated('account_inactive_message', context) ??
                'Your vendor account is inactive. Please contact the administrator for assistance.',
          ),
          context);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    });
  }

  Future<ResponseModel> forgetPassword(String identity) async {
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await authRepo!.forgetPassword(identity);
    _isLoading = false;
    notifyListeners();

    if (_isSuccessfulResponse(apiResponse)) {
      return ResponseModel(
        true,
        _extractResponseMessage(apiResponse) ??
            'Password reset instructions sent successfully',
      );
    }

    final errorMessage = _extractResponseMessage(apiResponse) ??
        'Unable to process forgot password request';
    return ResponseModel(false, errorMessage);
  }

  Future<void> updateToken(BuildContext context) async {
    ApiResponse apiResponse = await authRepo!.updateToken();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
    } else {
      ApiChecker.checkApi(apiResponse);
    }
  }

  void updateTermsAndCondition(bool? value) {
    _isTermsAndCondition = value;
    if (value == true) {
      _registerFieldErrors.remove('terms');
    }
    notifyListeners();
  }

  toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    notifyListeners();
  }

  void setIndexForTabBar(int index, {bool isNotify = true}) {
    _selectionTabIndex = index;
    if (isNotify) {
      notifyListeners();
    }
  }

  bool isLoggedIn() {
    return authRepo!.isLoggedIn();
  }

  Future<bool> clearSharedData() async {
    return await authRepo!.clearSharedData();
  }

  void saveUserNumberAndPassword(String number, String password) {
    authRepo!.saveUserNumberAndPassword(number, password);
  }

  String getUserEmail() {
    return authRepo!.getUserEmail();
  }

  String getUserPassword() {
    return authRepo!.getUserPassword();
  }

  Future<bool> clearUserEmailAndPassword() async {
    return authRepo!.clearUserNumberAndPassword();
  }

  String getUserToken() {
    return authRepo!.getUserToken();
  }

  String _verificationCode = '';
  String get verificationCode => _verificationCode;
  bool _isEnableVerificationCode = false;
  bool get isEnableVerificationCode => _isEnableVerificationCode;
  String? _verificationMsg = '';
  String? get verificationMessage => _verificationMsg;
  final String _email = '';
  final String _phone = '';
  String get email => _email;
  String get phone => _phone;
  bool _isPhoneNumberVerificationButtonLoading = false;
  bool get isPhoneNumberVerificationButtonLoading =>
      _isPhoneNumberVerificationButtonLoading;

  updateVerificationCode(String query) {
    if (query.length == 4) {
      _isEnableVerificationCode = true;
    } else {
      _isEnableVerificationCode = false;
    }
    if (_verificationMsg != null && _verificationMsg!.isNotEmpty) {
      _verificationMsg = '';
    }
    _verificationCode = query;
    notifyListeners();
  }

  Future<ResponseModel> verifyOtp(String phone) async {
    _isPhoneNumberVerificationButtonLoading = true;
    _verificationMsg = '';
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.verifyOtp(phone, _verificationCode);
    _isPhoneNumberVerificationButtonLoading = false;

    ResponseModel responseModel;
    if (_isSuccessfulResponse(apiResponse)) {
      responseModel = ResponseModel(
        true,
        _extractResponseMessage(apiResponse) ?? 'OTP verified successfully',
      );
    } else {
      final errorMessage = _extractResponseMessage(apiResponse) ??
          'Invalid OTP. Please try again';
      responseModel = ResponseModel(false, errorMessage);
      _verificationMsg = errorMessage;
    }
    notifyListeners();
    return responseModel;
  }

  Future<ResponseModel> resetPassword(String identity, String otp,
      String password, String confirmPassword) async {
    _isPhoneNumberVerificationButtonLoading = true;
    _verificationMsg = '';
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.resetPassword(identity, otp, password, confirmPassword);
    _isPhoneNumberVerificationButtonLoading = false;

    ResponseModel responseModel;
    if (_isSuccessfulResponse(apiResponse)) {
      responseModel = ResponseModel(
        true,
        _extractResponseMessage(apiResponse) ??
            'Password reset successfully',
      );
    } else {
      final errorMessage = _extractResponseMessage(apiResponse) ??
          'Unable to reset password. Please try again';
      responseModel = ResponseModel(false, errorMessage);
      _verificationMsg = errorMessage;
    }
    notifyListeners();
    return responseModel;
  }

  void pickImage(bool isProfile, bool shopLogo, bool isRemove, bool isAadhar,
      bool isPanCard,
      {bool secondary = false,
      bool isAadharBack = false,
      BuildContext? context}) async {
    if (isRemove) {
      _sellerProfileImage = null;
      _shopLogo = null;
      _shopBanner = null;
      secondaryBanner = null;
      _aadharFront = null;
      _aadharBack = null;
      _panCard = null;
    } else {
      XFile? file;
      if (context != null && context.mounted) {
        file = await ImagePickerHelper.pickImageWithSourceSheet(
          context,
          imageQuality: 50,
          maxHeight: isProfile || shopLogo ? 500 : 800,
          maxWidth: isProfile || shopLogo ? 500 : 1200,
        );
      } else {
        file = await ImagePicker().pickImage(source: ImageSource.gallery);
      }
      if (file == null) {
        notifyListeners();
        return;
      }
      if (isProfile) {
        _sellerProfileImage = file;
        _registerFieldErrors.remove('profileImage');
      } else if (shopLogo) {
        _shopLogo = file;
        _registerFieldErrors.remove('shopLogo');
      } else if (secondary) {
        secondaryBanner = file;
        _registerFieldErrors.remove('secondaryBanner');
      } else if (isAadharBack) {
        _aadharBack = file;
        _registerFieldErrors.remove('aadharBack');
      } else if (isAadhar) {
        _aadharFront = file;
        _registerFieldErrors.remove('aadharFront');
      } else if (isPanCard) {
        _panCard = file;
        _registerFieldErrors.remove('panCard');
      } else {
        _shopBanner = file;
        _registerFieldErrors.remove('shopBanner');
      }
    }

    notifyListeners();
  }

  Future<ApiResponse> registration(
      BuildContext context, RegisterModel registerModel) async {
    _isLoading = true;
    notifyListeners();
    ApiResponse response = ApiResponse.withError('Registration failed');
    try {
      response = await authRepo!.registration(
          _sellerProfileImage,
          _shopLogo,
          _shopBanner,
          secondaryBanner,
          registerModel,
          AppConstants.defaultSellerType,
          latController.text,
          longController.text,
          _aadharFront,
          _aadharBack,
          _panCard);

      if (response.response != null &&
          response.response!.statusCode == 200) {
        firstNameController.clear();
        lastNameController.clear();
        phoneController.clear();
        emailController.clear();
        passwordController.clear();
        confirmPasswordController.clear();
        shopNameController.clear();
        shopAddressController.clear();
        gstController.clear();
        panNumberController.clear();
        aadharNumberController.clear();
        _sellerProfileImage = null;
        _shopLogo = null;
        _shopBanner = null;
        secondaryBanner = null;
        _aadharFront = null;
        _aadharBack = null;
        _panCard = null;
        _registerFieldErrors.clear();
        clearRegisterVerificationState();
        showCustomSnackBar(
            getTranslated("you_are_successfully_registered", context) ??
                'You are successfully registered',
            context,
            isError: false);
      } else {
        showCustomSnackBar(
            _getRegistrationErrorMessage(context, response), context);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Registration error: $e');
      }
      showCustomSnackBar(
          getTranslated('email_already_registered', context) ??
              'This email is already registered',
          context);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return response;
  }

  String _getRegistrationErrorMessage(
      BuildContext context, ApiResponse response) {
    final fallback = getTranslated('email_already_registered', context) ??
        'This email is already registered';

    if (response.error != null) {
      if (response.error is String && response.error.toString().isNotEmpty) {
        return response.error.toString();
      }
      if (response.error is ErrorResponse) {
        final errors = (response.error as ErrorResponse).errors;
        if (errors != null && errors.isNotEmpty) {
          return errors.first.message ?? fallback;
        }
      }
    }

    final data = response.response?.data;
    if (data is Map) {
      if (data['message'] != null &&
          data['message'].toString().isNotEmpty) {
        return data['message'].toString();
      }
      if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        final firstError = (data['errors'] as List).first;
        if (firstError is Map && firstError['message'] != null) {
          return firstError['message'].toString();
        }
      }
    } else if (data is String && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          if (decoded['message'] != null &&
              decoded['message'].toString().isNotEmpty) {
            return decoded['message'].toString();
          }
          if (decoded['errors'] is List &&
              (decoded['errors'] as List).isNotEmpty) {
            final firstError = (decoded['errors'] as List).first;
            if (firstError is Map && firstError['message'] != null) {
              return firstError['message'].toString();
            }
          }
        }
      } catch (_) {
        return data;
      }
    }

    return fallback;
  }

  bool _isRegisterOtpLoading = false;
  bool get isRegisterOtpLoading => _isRegisterOtpLoading;
  bool _isRegisterPhoneVerified = false;
  bool get isRegisterPhoneVerified => _isRegisterPhoneVerified;
  String _verifiedRegisterPhone = '';
  String get verifiedRegisterPhone => _verifiedRegisterPhone;
  bool _registerOtpSent = false;
  bool get registerOtpSent => _registerOtpSent;
  int _registerResendSeconds = 60;
  int get registerResendSeconds => _registerResendSeconds;
  String _registerOtp = '';
  String get registerOtp => _registerOtp;
  String? _registerVerificationMsg = '';
  String? get registerVerificationMessage => _registerVerificationMsg;
  int _registerOtpSessionId = 0;
  int get registerOtpSessionId => _registerOtpSessionId;
  Timer? _registerResendTimer;

  void updateRegisterOtp(String code) {
    _registerOtp = code;
    if (_registerVerificationMsg != null &&
        _registerVerificationMsg!.isNotEmpty) {
      _registerVerificationMsg = '';
    }
    notifyListeners();
  }

  void clearRegisterVerificationState() {
    _isRegisterPhoneVerified = false;
    _verifiedRegisterPhone = '';
    _registerOtpSent = false;
    _registerResendSeconds = 60;
    _registerOtp = '';
    _registerVerificationMsg = '';
    _registerOtpSessionId = 0;
    _registerResendTimer?.cancel();
    notifyListeners();
  }

  void _startRegisterResendTimer(int seconds) {
    _registerResendTimer?.cancel();
    _registerResendSeconds = seconds > 0 ? seconds : 60;
    notifyListeners();
  }

  bool _isSuccessfulResponse(ApiResponse response) {
    if (response.response == null) return false;
    final statusCode = response.response!.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) return false;
    final data = response.response!.data;
    if (data is Map && data.containsKey('status')) {
      return _readBool(data['status']);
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

  int _extractResendTime(ApiResponse response, {int fallback = 60}) {
    final data = response.response?.data;
    if (data is Map) {
      final raw = data['resend_time'] ?? data['resendTime'];
      if (raw != null) {
        final parsed = int.tryParse(raw.toString().split('.').first) ?? fallback;
        if (parsed > 0 && parsed <= 300) return parsed;
      }
    }
    return fallback;
  }

  bool _readBool(dynamic value) {
    return value == true || value == 1 || value == '1' || value == 'true';
  }

  Future<ResponseModel> sendRegisterOtp(String phone) async {
    _isRegisterOtpLoading = true;
    notifyListeners();
    final response = await authRepo!.checkPhone(phone, 'register');
    _isRegisterOtpLoading = false;

    ResponseModel result;
    if (_isSuccessfulResponse(response)) {
      _registerOtpSent = true;
      _registerOtp = '';
      _registerOtpSessionId++;
      _verifiedRegisterPhone = phone;
      phoneController.text = phone;
      _startRegisterResendTimer(_extractResendTime(response));
      result = ResponseModel(
          true,
          _extractResponseMessage(response) ??
              'OTP sent successfully to your phone');
    } else {
      result = ResponseModel(
          false,
          _extractResponseMessage(response) ??
              'This phone number is already registered');
    }
    notifyListeners();
    return result;
  }

  Future<ResponseModel> verifyRegisterPhone(String phone, String otp) async {
    _isRegisterOtpLoading = true;
    notifyListeners();
    final response = await authRepo!.verifyPhone(phone, otp);
    _isRegisterOtpLoading = false;

    ResponseModel result;
    final data = response.response?.data;
    final phoneVerified = data is Map && data['phone_verified'] == true;
    if (_isSuccessfulResponse(response) || phoneVerified) {
      _isRegisterPhoneVerified = true;
      _verifiedRegisterPhone = phone;
      phoneController.text = phone;
      _registerOtp = otp;
      _registerVerificationMsg = '';
      result = ResponseModel(
          true,
          _extractResponseMessage(response) ??
              'Phone number verified successfully');
    } else {
      final errorMessage = _extractResponseMessage(response) ??
          'Invalid OTP. Please try again';
      _registerVerificationMsg = errorMessage;
      result = ResponseModel(false, errorMessage);
    }
    notifyListeners();
    return result;
  }

  Future<ResponseModel> resendRegisterOtp(String phone) async {
    _isRegisterOtpLoading = true;
    notifyListeners();
    final response = await authRepo!.resendRegisterOtp(phone);
    _isRegisterOtpLoading = false;

    ResponseModel result;
    if (_isSuccessfulResponse(response)) {
      _registerOtp = '';
      _registerVerificationMsg = '';
      _registerOtpSessionId++;
      _startRegisterResendTimer(_extractResendTime(response));
      result = ResponseModel(
          true,
          _extractResponseMessage(response) ?? 'New OTP sent successfully');
    } else {
      result = ResponseModel(
          false,
          _extractResponseMessage(response) ?? 'Unable to resend OTP');
    }
    notifyListeners();
    return result;
  }

  Future<ResponseModel> sendLoginOtp(String phone) async {
    _isLoading = true;
    notifyListeners();
    final response = await authRepo!.checkPhone(phone, 'login');
    _isLoading = false;

    ResponseModel result;
    if (_isSuccessfulResponse(response)) {
      _loginOtpSent = true;
      _loginOtpPhone = phone;
      _loginOtp = '';
      _loginOtpSessionId++;
      _loginErrorMessage = '';
      _startLoginResendTimer(_extractResendTime(response));
      result = ResponseModel(
          true,
          _extractResponseMessage(response) ??
              'OTP sent successfully to your phone');
    } else {
      final apiMessage = _extractResponseMessage(response);
      final message = AccountStatusHelper.isInactiveAccountMessage(apiMessage)
          ? (apiMessage?.trim().isNotEmpty == true
              ? apiMessage!.trim()
              : _inactiveAccountMessage(Get.context!))
          : apiMessage ?? 'Unable to send OTP';
      _loginErrorMessage = message;
      result = ResponseModel(false, message);
    }
    notifyListeners();
    return result;
  }

  Future<ResponseModel> resendLoginOtp(String phone) async {
    _isLoading = true;
    notifyListeners();
    final response = await authRepo!.resendOtpCheckPhone(phone, 'login');
    _isLoading = false;

    ResponseModel result;
    if (_isSuccessfulResponse(response)) {
      _loginOtp = '';
      _loginOtpSessionId++;
      _loginErrorMessage = '';
      _startLoginResendTimer(_extractResendTime(response));
      result = ResponseModel(
          true,
          _extractResponseMessage(response) ?? 'New OTP sent successfully');
    } else {
      final apiMessage = _extractResponseMessage(response);
      final message = AccountStatusHelper.isInactiveAccountMessage(apiMessage)
          ? (apiMessage?.trim().isNotEmpty == true
              ? apiMessage!.trim()
              : _inactiveAccountMessage(Get.context!))
          : apiMessage ?? 'Unable to resend OTP';
      _loginErrorMessage = message;
      result = ResponseModel(false, message);
    }
    notifyListeners();
    return result;
  }

  bool _loginOtpSent = false;
  bool get loginOtpSent => _loginOtpSent;
  String _loginOtpPhone = '';
  String get loginOtpPhone => _loginOtpPhone;
  int _loginResendSeconds = 60;
  int get loginResendSeconds => _loginResendSeconds;
  String _loginOtp = '';
  String get loginOtp => _loginOtp;
  int _loginOtpSessionId = 0;
  int get loginOtpSessionId => _loginOtpSessionId;
  Timer? _loginResendTimer;

  void updateLoginOtp(String code) {
    _loginOtp = code;
    if (_loginErrorMessage.isNotEmpty) {
      _loginErrorMessage = '';
    }
    notifyListeners();
  }

  void clearLoginOtpState() {
    _loginOtpSent = false;
    _loginOtpPhone = '';
    _loginResendSeconds = 60;
    _loginOtp = '';
    _loginOtpSessionId = 0;
    _loginResendTimer?.cancel();
    _loginErrorMessage = '';
    notifyListeners();
  }

  void _startLoginResendTimer(int seconds) {
    _loginResendTimer?.cancel();
    _loginResendSeconds = seconds > 0 ? seconds : 60;
    notifyListeners();
  }

  void setRegisterPhoneVerified(String phone) {
    _isRegisterPhoneVerified = true;
    _verifiedRegisterPhone = phone;
    phoneController.text = phone;
    notifyListeners();
  }

  String? _countryDialCode = '+880';
  String? get countryDialCode => _countryDialCode;

  void setCountryDialCode(String? setValue) {
    _countryDialCode = setValue;
  }
}
