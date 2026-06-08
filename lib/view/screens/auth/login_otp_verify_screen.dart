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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withOpacity(0.08),
        borderRadius:
            BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withOpacity(0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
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
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(Images.logo, width: 80, height: 80),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    Text(
                      getTranslated('verify', context) ?? 'Verify',
                      style: titilliumBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified,
                            color: Colors.green.shade600, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          widget.phone,
                          style: robotoMedium.copyWith(
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      '${getTranslated('please_enter_4_digit_code', context) ?? 'Enter the 4-digit OTP sent to'}\n${widget.phone}',
                      textAlign: TextAlign.center,
                      style: robotoRegular.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    PinCodeTextField(
                      key: ValueKey(authProvider.loginOtpSessionId),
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
                        activeColor: authProvider.loginErrorMessage.isNotEmpty
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).primaryColor,
                        activeFillColor: Theme.of(context).cardColor,
                        errorBorderColor: Theme.of(context).colorScheme.error,
                      ),
                      animationDuration: const Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onChanged: authProvider.updateLoginOtp,
                    ),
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
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    authProvider.isLoading
                        ? CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor,
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              borderRadius: 100,
                              btnTxt: getTranslated('login', context),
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
    );
  }
}
