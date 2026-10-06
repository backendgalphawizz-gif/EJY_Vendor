import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_pass_textfeild.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class ResetPasswordWidget extends StatefulWidget {
  final String mobileNumber;
  final String otp;
  const ResetPasswordWidget(
      {Key? key, required this.mobileNumber, required this.otp})
      : super(key: key);

  @override
  ResetPasswordWidgetState createState() => ResetPasswordWidgetState();
}

class ResetPasswordWidgetState extends State<ResetPasswordWidget> {
  TextEditingController? _passwordController;
  TextEditingController? _confirmPasswordController;
  final FocusNode _newPasswordNode = FocusNode();
  final FocusNode _confirmPasswordNode = FocusNode();
  GlobalKey<FormState>? _formKeyReset;

  @override
  void initState() {
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    super.initState();
  }

  void resetPassword() async {
    String password = _passwordController!.text.trim();
    String confirmPassword = _confirmPasswordController!.text.trim();

    if (password.isEmpty) {
      showCustomSnackBar(
          getTranslated('PASSWORD_MUST_BE_REQUIRED', context)!, context);
    } else if (confirmPassword.isEmpty) {
      showCustomSnackBar(
          getTranslated('CONFIRM_PASSWORD_MUST_BE_REQUIRED', context)!,
          context);
    } else if (password != confirmPassword) {
      showCustomSnackBar(
          getTranslated('PASSWORD_DID_NOT_MATCH', context)!, context);
    } else {
      Provider.of<AuthProvider>(context, listen: false)
          .resetPassword(
              widget.mobileNumber, widget.otp, password, confirmPassword)
          .then((value) {
        if (value.isSuccess) {
          showCustomSnackBar(
              getTranslated('password_reset_successfully', context)!, context,
              isError: false);
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (route) => false);
        } else {
          showCustomSnackBar(value.message, context);
        }
      });
    }
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
        key: _formKeyReset,
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: Dimensions.maxContentWidth),
            child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: Dimensions.space24),
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.space24,
                    vertical: Dimensions.space16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusExtraLarge),
                  boxShadow: ThemeShadow.raised(context),
                ),
                child: Image.asset(Images.logoWithAppName,
                    height: 96, width: 160, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: Dimensions.space32),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: Dimensions.space20),
              child: Text(getTranslated('password_reset', context)!,
                  style: ubuntuHeading.copyWith(
                      color: ColorResources.textPrimary(context))),
            ),
            const SizedBox(height: Dimensions.space8),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Dimensions.space20, 0, Dimensions.space20, Dimensions.space24),
              child: Text(
                  getTranslated('new_password', context) ?? 'New password',
                  style: ubuntuBody.copyWith(
                      color: ColorResources.textSecondary(context))),
            ),
            // for new password
            Container(
                margin: const EdgeInsets.only(
                    left: Dimensions.space20,
                    right: Dimensions.space20,
                    bottom: Dimensions.space16),
                child: CustomPasswordTextField(
                  hintTxt: getTranslated('new_password', context),
                  focusNode: _newPasswordNode,
                  nextNode: _confirmPasswordNode,
                  controller: _passwordController,
                )),

            // for confirm Password
            Container(
                margin: const EdgeInsets.only(
                    left: Dimensions.space20,
                    right: Dimensions.space20,
                    bottom: Dimensions.space16),
                child: CustomPasswordTextField(
                  hintTxt: getTranslated('confirm_password', context),
                  textInputAction: TextInputAction.done,
                  focusNode: _confirmPasswordNode,
                  controller: _confirmPasswordController,
                )),

            Container(
              margin: const EdgeInsets.only(
                  left: 20, right: 20, bottom: 20, top: 16),
              child: Provider.of<AuthProvider>(context).isLoading
                  ? CustomButton(btnTxt: '', isLoading: true, onTap: () {})
                  : CustomButton(
                      onTap: resetPassword,
                      icon: Icons.lock_reset_rounded,
                      btnTxt: getTranslated('reset_password', context)),
            ),
          ],
        ),
          ),
        ),
      ),
      ),
    );
  }
}
