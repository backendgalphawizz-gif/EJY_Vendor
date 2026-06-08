import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_resend_timer.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/registration_screen.dart';

class RegisterPhoneVerifyScreen extends StatefulWidget {
  const RegisterPhoneVerifyScreen({Key? key}) : super(key: key);

  @override
  State<RegisterPhoneVerifyScreen> createState() =>
      _RegisterPhoneVerifyScreenState();
}

class _RegisterPhoneVerifyScreenState extends State<RegisterPhoneVerifyScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  static final RegExp _phonePattern = RegExp(r'^[0-9]{10}$');

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.clearRegisterVerificationState();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String? message,
      {required String fallback, bool isError = true}) {
    showCustomSnackBar(message ?? fallback, context, isError: isError);
  }

  Future<void> _sendOtp(AuthProvider authProvider) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showMessage(getTranslated('phone_is_required', context),
          fallback: 'Phone number is required');
      return;
    }
    if (!_phonePattern.hasMatch(phone)) {
      _showMessage(getTranslated('enter_valid_10_digit_mobile_number', context),
          fallback:
              'Please enter a valid 10-digit mobile number (numbers only)');
      return;
    }

    final result = await authProvider.sendRegisterOtp(phone);
    if (!mounted) return;
    _showMessage(result.message,
        fallback: result.isSuccess
            ? 'OTP sent successfully to your phone'
            : 'This phone number is already registered',
        isError: !result.isSuccess);
  }

  Future<void> _verifyOtp(AuthProvider authProvider) async {
    final phone = _phoneController.text.trim();
    final otp = authProvider.registerOtp.trim();
    if (otp.length != 4) {
      _showMessage(getTranslated('input_valid_otp', context),
          fallback: 'Please enter a valid 4-digit OTP');
      return;
    }

    final result = await authProvider.verifyRegisterPhone(phone, otp);
    if (!mounted) return;
    if (result.isSuccess) {
      _showMessage(result.message,
          fallback: 'Phone number verified successfully', isError: false);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => RegistrationScreen(verifiedPhone: phone),
        ),
      );
    } else {
      _showMessage(result.message, fallback: 'Invalid OTP. Please try again');
    }
  }

  Future<void> _resendOtp(AuthProvider authProvider) async {
    final phone = _phoneController.text.trim();
    final result = await authProvider.resendRegisterOtp(phone);
    if (!mounted) return;
    _showMessage(result.message,
        fallback: result.isSuccess
            ? 'New OTP sent successfully'
            : 'Unable to resend OTP',
        isError: !result.isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: getTranslated('registration_here', context),
        isBackButtonExist: true,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(Images.logo, width: 80, height: 80),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  Text(
                    authProvider.registerOtpSent
                        ? 'Verify your phone number'
                        : 'Verify phone to register',
                    style: titilliumBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Text(
                    authProvider.registerOtpSent
                        ? 'Enter the 4-digit OTP sent to ${_phoneController.text.trim()}'
                        : 'Enter your mobile number. We will send you an OTP to verify.',
                    style: robotoRegular.copyWith(
                        color: Theme.of(context).hintColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  if (!authProvider.registerOtpSent) ...[
                    CustomTextField(
                      border: true,
                      hintText: getTranslated('enter_phone_number', context),
                      controller: _phoneController,
                      isPhoneNumber: true,
                      maxSize: 10,
                      textInputType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    authProvider.isRegisterOtpLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              btnTxt: getTranslated('send_otp', context),
                              onTap: () => _sendOtp(authProvider),
                            ),
                          ),
                  ] else ...[
                    PinCodeTextField(
                      key: ValueKey(authProvider.registerOtpSessionId),
                      length: 4,
                      appContext: context,
                      obscureText: false,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        fieldHeight: 56,
                        fieldWidth: 52,
                        borderWidth: 1,
                        borderRadius: BorderRadius.circular(10),
                        selectedColor: Theme.of(context).primaryColor,
                        selectedFillColor: Theme.of(context).cardColor,
                        inactiveFillColor: ColorResources.getSearchBg(context),
                        inactiveColor: Theme.of(context).hintColor,
                        activeColor: Theme.of(context).primaryColor,
                        activeFillColor: Theme.of(context).cardColor,
                      ),
                      animationDuration: const Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onChanged: authProvider.updateRegisterOtp,
                    ),
                    if (authProvider.registerVerificationMessage != null &&
                        authProvider.registerVerificationMessage!
                            .trim()
                            .isNotEmpty) ...[
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Text(
                        authProvider.registerVerificationMessage!,
                        textAlign: TextAlign.center,
                        style: robotoRegular.copyWith(
                          color: Colors.red,
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    OtpResendTimer(
                      sessionId: authProvider.registerOtpSessionId,
                      initialSeconds: authProvider.registerResendSeconds,
                      isLoading: authProvider.isRegisterOtpLoading,
                      onResend: () => _resendOtp(authProvider),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    authProvider.isRegisterOtpLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              btnTxt: getTranslated('verify', context),
                              onTap: () => _verifyOtp(authProvider),
                            ),
                          ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    // TextButton(
                    //   onPressed: () {
                    //     authProvider.clearRegisterVerificationState();
                    //   },
                    //   child: Text(
                    //     'Change phone number',
                    //     style: robotoRegular.copyWith(
                    //       color: Theme.of(context).primaryColor,
                    //     ),
                    //   ),
                    // ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
