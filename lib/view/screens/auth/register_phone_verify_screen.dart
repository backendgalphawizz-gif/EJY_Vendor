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
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_ui.dart';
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
            padding: const EdgeInsets.fromLTRB(Dimensions.space24,
                Dimensions.space32, Dimensions.space24, Dimensions.space24),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Dimensions.maxContentWidth),
                child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  OtpHeader(
                    icon: authProvider.registerOtpSent
                        ? Icons.sms_outlined
                        : Icons.phone_iphone_rounded,
                    title: authProvider.registerOtpSent
                        ? 'Verify your phone number'
                        : 'Verify phone to register',
                    subtitle: authProvider.registerOtpSent
                        ? 'Enter the 4-digit OTP sent to'
                        : 'Enter your mobile number. We will send you an OTP to verify.',
                    highlight: authProvider.registerOtpSent
                        ? _phoneController.text.trim()
                        : null,
                  ),
                  const SizedBox(height: Dimensions.space32),
                  if (!authProvider.registerOtpSent) ...[
                    CustomTextField(
                      border: true,
                      prefixIconImage: Images.callIcon,
                      hintText: getTranslated('enter_phone_number', context),
                      controller: _phoneController,
                      isPhoneNumber: true,
                      maxSize: 10,
                      textInputType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: Dimensions.space24),
                    authProvider.isRegisterOtpLoading
                        ? CustomButton(
                            btnTxt: '', isLoading: true, onTap: () {})
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              btnTxt: getTranslated('send_otp', context),
                              icon: Icons.sms_outlined,
                              onTap: () => _sendOtp(authProvider),
                            ),
                          ),
                  ] else ...[
                    LayoutBuilder(
                      builder: (context, constraints) => PinCodeTextField(
                      key: ValueKey(authProvider.registerOtpSessionId),
                      length: 4,
                      appContext: context,
                      obscureText: false,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      cursorColor: Theme.of(context).primaryColor,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      textStyle: ubuntuHeading.copyWith(
                          color: ColorResources.textPrimary(context)),
                      pinTheme: otpPinTheme(context,
                          maxWidth: constraints.maxWidth),
                      animationDuration: const Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onChanged: authProvider.updateRegisterOtp,
                    )),
                    if (authProvider.registerVerificationMessage != null &&
                        authProvider.registerVerificationMessage!
                            .trim()
                            .isNotEmpty) ...[
                      const SizedBox(height: Dimensions.space8),
                      OtpErrorBanner(
                          message: authProvider.registerVerificationMessage!),
                    ],
                    const SizedBox(height: Dimensions.space16),
                    OtpResendTimer(
                      sessionId: authProvider.registerOtpSessionId,
                      initialSeconds: authProvider.registerResendSeconds,
                      isLoading: authProvider.isRegisterOtpLoading,
                      onResend: () => _resendOtp(authProvider),
                    ),
                    const SizedBox(height: Dimensions.space24),
                    authProvider.isRegisterOtpLoading
                        ? CustomButton(
                            btnTxt: '', isLoading: true, onTap: () {})
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              btnTxt: getTranslated('verify', context),
                              icon: Icons.verified_user_outlined,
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
              ),
            ),
          );
        },
      ),
    );
  }
}
