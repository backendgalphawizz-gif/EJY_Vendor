import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_resend_timer.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_ui.dart';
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
          padding: const EdgeInsets.fromLTRB(Dimensions.space24,
              Dimensions.space32, Dimensions.space24, Dimensions.space24),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Dimensions.maxContentWidth),
              child: Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: Dimensions.space24),
                  OtpHeader(
                    icon: Icons.lock_reset_rounded,
                    title: getTranslated('verify', context) ?? 'Verify',
                    subtitle:
                        getTranslated('please_enter_4_digit_code', context) ??
                            'Enter the 4-digit OTP sent to',
                    highlight: widget.mobileNumber,
                  ),
                  const SizedBox(height: Dimensions.space32),
                  LayoutBuilder(
                    builder: (context, constraints) => PinCodeTextField(
                    key: ValueKey(_otpSessionId),
                    length: 4,
                    appContext: context,
                    obscureText: false,
                    showCursor: true,
                    cursorColor: Theme.of(context).primaryColor,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.fade,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    textStyle: ubuntuHeading.copyWith(
                        color: ColorResources.textPrimary(context)),
                    pinTheme:
                        otpPinTheme(context, maxWidth: constraints.maxWidth),
                    animationDuration: const Duration(milliseconds: 300),
                    backgroundColor: Colors.transparent,
                    enableActiveFill: true,
                    onChanged: authProvider.updateVerificationCode,
                  )),
                  if (authProvider.verificationMessage != null &&
                      authProvider.verificationMessage!.trim().isNotEmpty) ...[
                    const SizedBox(height: Dimensions.space8),
                    OtpErrorBanner(message: authProvider.verificationMessage!),
                  ],
                  const SizedBox(height: Dimensions.space16),
                  OtpResendTimer(
                    sessionId: _otpSessionId,
                    isLoading: authProvider.isPhoneNumberVerificationButtonLoading,
                    onResend: () => _resendOtp(authProvider),
                  ),
                  const SizedBox(height: Dimensions.space24),
                  authProvider.isPhoneNumberVerificationButtonLoading
                      ? CustomButton(btnTxt: '', isLoading: true, onTap: () {})
                      : SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            btnTxt: getTranslated('verify', context),
                            icon: Icons.verified_user_outlined,
                            onTap: () => _verifyOtp(authProvider),
                          ),
                        ),
                ],
              );
            },
          ),
            ),
          ),
        ),
      ),
    );
  }
}
