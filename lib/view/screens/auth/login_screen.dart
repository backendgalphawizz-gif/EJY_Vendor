import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/login_otp_verify_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/register_phone_verify_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/dashboard_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/forget_password_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/more/seller_page_screen.dart';

class SignInWidget extends StatefulWidget {
  const SignInWidget({Key? key}) : super(key: key);

  @override
  SignInWidgetState createState() => SignInWidgetState();
}

class SignInWidgetState extends State<SignInWidget> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  TextEditingController? _mobileController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;
  String _loginMethod = 'password';

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _mobileController = TextEditingController();
    _passwordController = TextEditingController();

    _mobileController!.text =
        (Provider.of<AuthProvider>(context, listen: false).getUserEmail());
    _passwordController!.text =
        (Provider.of<AuthProvider>(context, listen: false).getUserPassword());
  }

  @override
  void dispose() {
    _mobileController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  void _switchLoginMethod(String method, AuthProvider authProvider) {
    if (_loginMethod == method) return;
    authProvider.clearLoginOtpState();
    authProvider.clearLoginErrorMessage();
    setState(() {
      _loginMethod = method;
    });
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AuthProvider>(context, listen: false).isActiveRememberMe;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) => Form(
        key: _formKeyLogin,
        child: SingleChildScrollView(
          child: Column(
            children: [
              RadioListTile<String>(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                title: const Text('Login with mobile number and password'),
                value: 'password',
                groupValue: _loginMethod,
                onChanged: (value) => _switchLoginMethod(value!, authProvider),
              ),
              RadioListTile<String>(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                title: const Text('Login with OTP'),
                value: 'otp',
                groupValue: _loginMethod,
                onChanged: (value) => _switchLoginMethod(value!, authProvider),
              ),
              const SizedBox(height: 20),
              Container(
                  margin: const EdgeInsets.only(
                      left: Dimensions.paddingSizeLarge,
                      right: Dimensions.paddingSizeLarge,
                      bottom: Dimensions.paddingSizeSmall),
                  child: CustomTextField(
                    border: true,
                    prefixIconImage: Images.callIcon,
                    hintText: 'Enter Mobile Number',
                    focusNode: _emailFocus,
                    nextNode: _passwordFocus,
                    textInputType: TextInputType.phone,
                    isPhoneNumber: true,
                    maxSize: 10,
                    controller: _mobileController,
                  )),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              _loginMethod != 'password'
                  ? const SizedBox(height: 30)
                  : Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeDefault),
                      child: CustomTextField(
                        border: true,
                        isPassword: true,
                        prefixIconImage: Images.lock,
                        hintText: getTranslated('password_hint', context),
                        focusNode: _passwordFocus,
                        textInputAction: TextInputAction.done,
                        controller: _passwordController,
                      )),
              if (_loginMethod == 'password')
                Container(
                  margin: const EdgeInsets.only(
                      left: 24, right: Dimensions.paddingSizeLarge),
                  child: InkWell(
                    onTap: () => authProvider.toggleRememberMe(),
                    child: Row(
                      children: [
                        Container(
                          width: Dimensions.iconSizeDefault,
                          height: Dimensions.iconSizeDefault,
                          decoration: BoxDecoration(
                              color: authProvider.isActiveRememberMe
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).cardColor,
                              border: Border.all(
                                  color: authProvider.isActiveRememberMe
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context)
                                          .hintColor
                                          .withOpacity(.5)),
                              borderRadius: BorderRadius.circular(3)),
                          child: authProvider.isActiveRememberMe
                              ? const Icon(Icons.done,
                                  color: ColorResources.white,
                                  size: Dimensions.iconSizeSmall)
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Text(
                          getTranslated('remember_me', context)!,
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium!
                              .copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                  color: ColorResources.getHintColor(context)),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ForgetPasswordScreen())),
                          child: Text(
                              getTranslated('forget_password', context)!,
                              style: robotoRegular.copyWith(
                                  color: Theme.of(context).primaryColor,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: Dimensions.paddingSizeButton),
              if (authProvider.loginErrorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.paddingSizeDefault,
                    0,
                    Dimensions.paddingSizeDefault,
                    Dimensions.paddingSizeSmall,
                  ),
                  child: Container(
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
                          Icons.info_outline,
                          size: 18,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            authProvider.loginErrorMessage,
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              !authProvider.isLoading
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 70),
                      child: CustomButton(
                        borderRadius: 100,
                        backgroundColor: Theme.of(context).primaryColor,
                        btnTxt: _loginMethod == 'password'
                            ? getTranslated('login', context)
                            : 'Send OTP',
                        onTap: () async {
                          String mobile = _mobileController!.text.trim();
                          String password = _passwordController!.text.trim();

                          if (mobile.isEmpty ||
                              !RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
                            showCustomSnackBar(
                                getTranslated(
                                        'enter_valid_10_digit_mobile_number',
                                        context) ??
                                    'Please enter a valid 10-digit mobile number',
                                context);
                            return;
                          }

                          if (_loginMethod != 'password') {
                            authProvider.clearLoginErrorMessage();
                            final result =
                                await authProvider.sendLoginOtp(mobile);
                            if (!mounted) return;
                            if (result.isSuccess) {
                              _mobileController!.text = mobile;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LoginOtpVerifyScreen(phone: mobile),
                                ),
                              );
                            } else {
                              showCustomSnackBar(
                                  result.message ?? 'Unable to send OTP',
                                  context);
                            }
                            return;
                          }

                          if (password.isEmpty) {
                            showCustomSnackBar(
                                getTranslated(
                                        'please_enter_password', context) ??
                                    'Please enter password',
                                context);
                            return;
                          }

                          if (password.length < 8) {
                            showCustomSnackBar(
                                getTranslated(
                                        'password_minimum_length_is_6',
                                        context) ??
                                    'Password must be at least 8 characters',
                                context);
                            return;
                          }

                          authProvider
                              .login(context,
                                  mobile: mobile,
                                  password: password,
                                  isOtpLogin: false,
                                  otp: null)
                              .then((status) async {
                            if (!mounted) return;
                            if (status.response?.statusCode == 200 &&
                                authProvider.getUserToken().isNotEmpty) {
                              showCustomSnackBar(
                                  getTranslated(
                                          'login_successfully', context) ??
                                      'Logged in successfully',
                                  context,
                                  isError: false);
                              if (authProvider.isActiveRememberMe) {
                                authProvider.saveUserNumberAndPassword(
                                    mobile, password);
                              } else {
                                authProvider.clearUserEmailAndPassword();
                              }
                              Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const DashboardScreen()));
                            }
                          });
                        },
                      ),
                    )
                  : Center(
                      child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor),
                    )),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeDefault),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const RegisterPhoneVerifyScreen()));
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        getTranslated('dont_have_an_account', context)!,
                        style: const TextStyle(color: Colors.black),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Text(getTranslated('registration_here', context)!,
                          style: robotoTitleRegular.copyWith(
                              color: Theme.of(context).primaryColor,
                              decoration: TextDecoration.underline)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeBottomSpace),
                child: InkWell(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => SellerPageScreen(
                                    pageUri:
                                        AppConstants.termsConditionPageUri,
                                    fallbackTitle: getTranslated(
                                        'terms_and_condition', context),
                                  )));
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('terms_and_condition', context)!,
                            style: robotoMedium.copyWith(
                                color: Theme.of(context).primaryColor,
                                decoration: TextDecoration.underline)),
                      ],
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
