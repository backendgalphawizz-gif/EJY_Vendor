import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_ui.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/otp_resend_timer.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/dashboard_screen.dart';

class LoginOtpVerifyScreen extends StatefulWidget {
  final String phone;

  const LoginOtpVerifyScreen({Key? key, required this.phone}) : super(key: key);

  @override
  State<LoginOtpVerifyScreen> createState() => _LoginOtpVerifyScreenState();
}

class _LoginOtpVerifyScreenState extends State<LoginOtpVerifyScreen> {
  Future<void> _resendOtp(AuthProvider authProvider) async {
    final result = await authProvider.resendLoginOtp(widget.phone);
    if (!mounted) return;
    showCustomSnackBar(
      result.message ??
          (result.isSuccess
              ? 'New OTP sent successfully'
              : 'Unable to resend OTP'),
      context,
      isError: !result.isSuccess,
    );
  }

  Future<void> _verifyAndLogin(AuthProvider authProvider) async {
    final otp = authProvider.loginOtp.trim();
    if (otp.length != 4) {
      authProvider.setLoginErrorMessage(
        getTranslated('input_valid_otp', context) ??
            'Please enter a valid 4-digit OTP',
      );
      return;
    }

    authProvider.clearLoginErrorMessage();
    final status = await authProvider.login(
      context,
      mobile: widget.phone,
      password: '',
      isOtpLogin: true,
      otp: otp,
      showErrorSnackBar: false,
    );
    if (!mounted) return;

    if (status.response?.statusCode == 200 &&
        authProvider.getUserToken().isNotEmpty) {
      authProvider.clearLoginOtpState();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  Widget _errorBanner(BuildContext context, String message) {
    return OtpErrorBanner(message: message);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Provider.of<AuthProvider>(context, listen: false).clearLoginOtpState();
        return true;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: getTranslated('login', context),
          isBackButtonExist: true,
          onBackPressed: () {
            Provider.of<AuthProvider>(context, listen: false)
                .clearLoginOtpState();
            Navigator.pop(context);
          },
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                Dimensions.space24, Dimensions.space32, Dimensions.space24, Dimensions.space24),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Dimensions.maxContentWidth),
                child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    OtpHeader(
                      icon: Icons.sms_outlined,
                      title: getTranslated('verify', context) ?? 'Verify',
                      subtitle: getTranslated(
                              'please_enter_4_digit_code', context) ??
                          'Enter the 4-digit OTP sent to',
                      highlight: widget.phone,
                    ),
                    const SizedBox(height: Dimensions.space32),
                    LayoutBuilder(
                      builder: (context, constraints) => PinCodeTextField(
                      key: ValueKey(authProvider.loginOtpSessionId),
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
                      pinTheme: otpPinTheme(
                        context,
                        maxWidth: constraints.maxWidth,
                        activeColor: authProvider.loginErrorMessage.isNotEmpty
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).primaryColor,
                      ),
                      animationDuration: const Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onChanged: authProvider.updateLoginOtp,
                    )),
                    if (authProvider.loginErrorMessage.isNotEmpty) ...[
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      _errorBanner(context, authProvider.loginErrorMessage),
                    ],
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    OtpResendTimer(
                      sessionId: authProvider.loginOtpSessionId,
                      initialSeconds: authProvider.loginResendSeconds,
                      isLoading: authProvider.isLoading,
                      onResend: () => _resendOtp(authProvider),
                    ),
                    const SizedBox(height: Dimensions.space24),
                    authProvider.isLoading
                        ? CustomButton(
                            btnTxt: '',
                            isLoading: true,
                            onTap: () {},
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              btnTxt: getTranslated('login', context),
                              icon: Icons.verified_user_outlined,
                              onTap: () => _verifyAndLogin(authProvider),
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
      ),
    );
  }
}
