import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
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

  Widget _methodTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final Color activeColor = Theme.of(context).primaryColor;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? ColorResources.surface(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(Dimensions.radiusMedium + 2),
            boxShadow: selected ? ThemeShadow.card(context) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: selected
                      ? activeColor
                      : ColorResources.textSecondary(context)),
              const SizedBox(width: 6),
              Text(
                label,
                style: robotoMedium.copyWith(
                  color: selected
                      ? activeColor
                      : ColorResources.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: ColorResources.surfaceVariant(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                ),
                child: Row(
                  children: [
                    _methodTab(
                      label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      selected: _loginMethod == 'password',
                      onTap: () => _switchLoginMethod('password', authProvider),
                    ),
                    _methodTab(
                      label: 'OTP',
                      icon: Icons.sms_outlined,
                      selected: _loginMethod == 'otp',
                      onTap: () => _switchLoginMethod('otp', authProvider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.space20),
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
              const SizedBox(height: Dimensions.space4),
              _loginMethod != 'password'
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                          Dimensions.paddingSizeLarge,
                          0,
                          Dimensions.paddingSizeLarge,
                          Dimensions.space8),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 16,
                              color: ColorResources.textSecondary(context)),
                          const SizedBox(width: Dimensions.space8),
                          Expanded(
                            child: Text(
                              'We will send a one-time password to this number.',
                              style: ubuntuCaption.copyWith(
                                  color:
                                      ColorResources.textSecondary(context)),
                            ),
                          ),
                        ],
                      ),
                    )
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
                      left: Dimensions.paddingSizeLarge,
                      right: Dimensions.paddingSizeLarge),
                  child: Row(
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: () => authProvider.toggleRememberMe(),
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusMedium),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: Dimensions.space8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                      color: authProvider.isActiveRememberMe
                                          ? Theme.of(context).primaryColor
                                          : Colors.transparent,
                                      border: Border.all(
                                          width: 1.5,
                                          color: authProvider.isActiveRememberMe
                                              ? Theme.of(context).primaryColor
                                              : Theme.of(context)
                                                  .hintColor
                                                  .withOpacity(.7)),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: authProvider.isActiveRememberMe
                                      ? const Icon(Icons.check_rounded,
                                          color: ColorResources.white,
                                          size: Dimensions.iconSizeSmall)
                                      : const SizedBox.shrink(),
                                ),
                                const SizedBox(width: Dimensions.space8),
                                Flexible(
                                  child: Text(
                                    getTranslated('remember_me', context)!,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeDefault,
                                        color: ColorResources.textSecondary(
                                            context)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Dimensions.space8),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const ForgetPasswordScreen())),
                        style: TextButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.space8)),
                        child: Text(
                            getTranslated('forget_password', context)!,
                            style: robotoMedium.copyWith(
                                color: Theme.of(context).primaryColor)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Dimensions.space24),
              if (authProvider.loginErrorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.paddingSizeLarge,
                    0,
                    Dimensions.paddingSizeLarge,
                    Dimensions.space12,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Dimensions.space12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error.withOpacity(0.08),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeLarge),
                      child: CustomButton(
                        backgroundColor: Theme.of(context).primaryColor,
                        icon: _loginMethod == 'password'
                            ? Icons.login_rounded
                            : Icons.sms_outlined,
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
                                  otp: null,
                                  showErrorSnackBar: false)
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
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeLarge),
                      child: CustomButton(
                        btnTxt: '',
                        isLoading: true,
                        onTap: () {},
                      ),
                    ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.space20,
                    horizontal: Dimensions.paddingSizeLarge),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const RegisterPhoneVerifyScreen()));
                  },
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: Dimensions.space8),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Dimensions.space4,
                      children: [
                        Text(
                          getTranslated('dont_have_an_account', context)!,
                          style: robotoRegular.copyWith(
                              color: ColorResources.textSecondary(context)),
                        ),
                        Text(getTranslated('registration_here', context)!,
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeDefault + 1,
                                color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                    top: Dimensions.space24, bottom: Dimensions.space32),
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
                        Icon(Icons.description_outlined,
                            size: 16,
                            color: ColorResources.textSecondary(context)),
                        const SizedBox(width: Dimensions.space4),
                        Text(getTranslated('terms_and_condition', context)!,
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeSmall + 1,
                                color: ColorResources.textSecondary(context),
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
