import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_resend_timer.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/reset_password_widget.dart';

class VerificationScreen extends StatefulWidget {
  final String mobileNumber;

  const VerificationScreen(this.mobileNumber, {Key? key}) : super(key: key);

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  int _otpSessionId = 0;

  Future<void> _resendOtp(AuthProvider authProvider) async {
    final result = await authProvider.forgetPassword(widget.mobileNumber);
    if (!mounted) return;
    if (result.isSuccess) {
      setState(() => _otpSessionId++);
      showCustomSnackBar(
        result.message ?? 'New OTP sent successfully',
        context,
        isError: false,
      );
    } else {
      showCustomSnackBar(
        result.message ?? 'Unable to resend OTP',
        context,
      );
    }
  }

  Future<void> _verifyOtp(AuthProvider authProvider) async {
    if (authProvider.verificationCode.length != 4) {
      showCustomSnackBar(
        getTranslated('input_valid_otp', context) ??
            'Please enter a valid 4-digit OTP',
        context,
      );
      return;
    }

    final result = await authProvider.verifyOtp(widget.mobileNumber);
    if (!mounted) return;

    if (result.isSuccess) {
      showCustomSnackBar(
        result.message ?? 'OTP verified successfully',
        context,
        isError: false,
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordWidget(
            mobileNumber: widget.mobileNumber,
            otp: authProvider.verificationCode,
          ),
        ),
        (route) => false,
      );
    } else {
      showCustomSnackBar(
        result.message ?? 'Invalid OTP. Please try again',
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Image.asset(Images.logo, width: 100, height: 100),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  Text(
                    getTranslated('verify', context) ?? 'Verify',
                    style: titilliumBold.copyWith(
                      fontSize: Dimensions.fontSizeExtraLarge,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Text(
                    '${getTranslated('please_enter_4_digit_code', context) ?? 'Enter the 4-digit OTP sent to'}\n${widget.mobileNumber}',
                    textAlign: TextAlign.center,
                    style: robotoRegular.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  PinCodeTextField(
                    key: ValueKey(_otpSessionId),
                    length: 4,
                    appContext: context,
                    obscureText: false,
                    showCursor: true,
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
                    onChanged: authProvider.updateVerificationCode,
                  ),
                  if (authProvider.verificationMessage != null &&
                      authProvider.verificationMessage!.trim().isNotEmpty) ...[
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      authProvider.verificationMessage!,
                      textAlign: TextAlign.center,
                      style: robotoRegular.copyWith(
                        color: Colors.red,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                  ],
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  OtpResendTimer(
                    sessionId: _otpSessionId,
                    isLoading: authProvider.isPhoneNumberVerificationButtonLoading,
                    onResend: () => _resendOtp(authProvider),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  authProvider.isPhoneNumberVerificationButtonLoading
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            btnTxt: getTranslated('verify', context),
                            onTap: () => _verifyOtp(authProvider),
                          ),
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
