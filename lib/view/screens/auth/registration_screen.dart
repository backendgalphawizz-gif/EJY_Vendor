import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/body/register_model.dart';
import 'package:sixvalley_vendor_app/helper/email_checker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/register_phone_verify_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/info_field_view.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/register_successfull_dialog.dart';

class RegistrationScreen extends StatefulWidget {
  final String? verifiedPhone;

  const RegistrationScreen({Key? key, this.verifiedPhone}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  int selectedIndex = 0;

  static final RegExp _phoneNumberPattern = RegExp(r'^[0-9]{10}$');

  void _showValidationMessage(BuildContext context, String key,
      {required String fallback}) {
    showCustomSnackBar(getTranslated(key, context) ?? fallback, context);
  }

  bool _validateSellerInfoStep(
      BuildContext context, AuthProvider authProvider) {
    final phone = authProvider.phoneController.text.trim();
    final password = authProvider.passwordController.text.trim();

    if (authProvider.firstNameController.text.trim().isEmpty) {
      _showValidationMessage(context, 'first_name_is_required',
          fallback: 'First name is required');
      return false;
    }
    if (authProvider.lastNameController.text.trim().isEmpty) {
      _showValidationMessage(context, 'last_name_is_required',
          fallback: 'Last name is required');
      return false;
    }
    if (authProvider.emailController.text.trim().isEmpty) {
      _showValidationMessage(context, 'email_is_required',
          fallback: 'Email is required');
      return false;
    }
    if (EmailChecker.isNotValid(authProvider.emailController.text.trim())) {
      _showValidationMessage(context, 'email_is_ot_valid',
          fallback: 'Email is not valid');
      return false;
    }
    if (phone.isEmpty) {
      _showValidationMessage(context, 'phone_is_required',
          fallback: 'Phone number is required');
      return false;
    }
    if (!_phoneNumberPattern.hasMatch(phone)) {
      _showValidationMessage(context, 'enter_valid_10_digit_mobile_number',
          fallback: 'Please enter a valid 10-digit mobile number (numbers only)');
      return false;
    }
    if (password.isEmpty) {
      _showValidationMessage(context, 'please_enter_password',
          fallback: 'Please enter password');
      return false;
    }
    if (password.length < 8) {
      _showValidationMessage(context, 'password_minimum_length_is_6',
          fallback: 'Password must be at least 8 characters');
      return false;
    }
    if (authProvider.confirmPasswordController.text.trim().isEmpty) {
      _showValidationMessage(context, 'confirm_password_is_required',
          fallback: 'Confirm password is required');
      return false;
    }
    if (password != authProvider.confirmPasswordController.text.trim()) {
      _showValidationMessage(context, 'password_is_mismatch',
          fallback: 'Password does not match');
      return false;
    }
    if (authProvider.sellerProfileImage == null) {
      _showValidationMessage(context, 'profile_image_is_required',
          fallback: 'Profile image is required');
      return false;
    }
    return true;
  }

  bool _validateShopInfoStep(
      BuildContext context, AuthProvider authProvider) {
    if (authProvider.shopNameController.text.trim().isEmpty) {
      _showValidationMessage(context, 'shop_name_is_required',
          fallback: 'Shop name is required');
      return false;
    }
    if (authProvider.shopAddressController.text.trim().isEmpty) {
      _showValidationMessage(context, 'shop_address_is_required',
          fallback: 'Shop address is required');
      return false;
    }
    if (authProvider.shopLogo == null) {
      _showValidationMessage(context, 'shop_logo_is_required',
          fallback: 'Shop logo is required');
      return false;
    }
    if (authProvider.shopBanner == null) {
      _showValidationMessage(context, 'shop_banner_is_required',
          fallback: 'Shop banner is required');
      return false;
    }
    if (authProvider.secondaryBanner == null) {
      _showValidationMessage(context, 'secondary_banner_is_required',
          fallback: 'Secondary banner is required');
      return false;
    }
    if (authProvider.aadharFrontImage == null) {
      showCustomSnackBar('Please add Aadhar front image', context);
      return false;
    }
    if (authProvider.aadharBackImage == null) {
      showCustomSnackBar('Please add Aadhar back image', context);
      return false;
    }
    if (authProvider.panCard == null) {
      showCustomSnackBar('Please add Pan card', context);
      return false;
    }
    if (authProvider.gstController.text.trim().isEmpty) {
      showCustomSnackBar('Please add GST number', context);
      return false;
    }
    if (authProvider.gstController.text.trim().length > 15) {
      showCustomSnackBar('GST number must not exceed 15 characters', context);
      return false;
    }
    return true;
  }

  void _handleSubmit(BuildContext context, AuthProvider authProvider) {
    if (!_validateSellerInfoStep(context, authProvider)) {
      return;
    }
    if (!_validateShopInfoStep(context, authProvider)) {
      return;
    }
    if (authProvider.isTermsAndCondition != true) {
      _showValidationMessage(
        context,
        'please_accept_terms_and_condition',
        fallback: 'Please accept Terms & Conditions to continue',
      );
      return;
    }
    if (!authProvider.isRegisterPhoneVerified) {
      _showValidationMessage(
        context,
        'please_verify_phone_first',
        fallback: 'Please verify your phone number first',
      );
      return;
    }

    final registerModel = RegisterModel(
      fName: authProvider.firstNameController.text.trim(),
      lName: authProvider.lastNameController.text.trim(),
      phone: authProvider.phoneController.text.trim(),
      email: authProvider.emailController.text.trim(),
      password: authProvider.passwordController.text.trim(),
      confirmPassword: authProvider.confirmPasswordController.text.trim(),
      shopName: authProvider.shopNameController.text.trim(),
      shopAddress: authProvider.shopAddressController.text.trim(),
      area: authProvider.areaController.text.trim(),
      gstNumber: authProvider.gstController.text.trim(),
      city: authProvider.cityController.text.trim(),
      state: authProvider.stateController.text.trim(),
      zipCode: authProvider.zipCodeController.text.trim(),
      otp: authProvider.registerOtp.trim(),
    );

    authProvider.registration(context, registerModel).then((value) {
      if (value.response != null && value.response!.statusCode == 200) {
        showCupertinoModalPopup(
          context: context,
          builder: (_) => const RegisterSuccessfulWidget(),
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    if (widget.verifiedPhone != null && widget.verifiedPhone!.isNotEmpty) {
      final authProvider =
          Provider.of<AuthProvider>(context, listen: false);
      authProvider.phoneController.text = widget.verifiedPhone!;
      authProvider.setRegisterPhoneVerified(widget.verifiedPhone!);
    }

    _tabController?.addListener(() {
      switch (_tabController!.index) {
        case 0:
          Provider.of<AuthProvider>(context, listen: false)
              .setIndexForTabBar(1, isNotify: true);
          break;
        case 1:
          Provider.of<AuthProvider>(context, listen: false)
              .setIndexForTabBar(0, isNotify: true);
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.verifiedPhone == null || widget.verifiedPhone!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const RegisterPhoneVerifyScreen(),
          ),
        );
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
          title: getTranslated('shop_application', context),
          isBackButtonExist: true),
      body: Consumer<AuthProvider>(builder: (authContext, authProvider, _) {
        return Column(children: [
          Container(
            width: double.infinity,
            color: ColorResources.surface(context),
            padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                Dimensions.space12, Dimensions.space16, Dimensions.space12),
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ColorResources.surfaceVariant(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: ColorResources.textSecondary(context),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                ),
                unselectedLabelStyle: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                ),
                labelStyle: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                ),
                tabs: [
                  Tab(
                      height: 36,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_outline_rounded, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                              child: Text(
                                  getTranslated("seller_info", context) ?? '',
                                  overflow: TextOverflow.ellipsis)),
                        ],
                      )),
                  Tab(
                      height: 36,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.storefront_outlined, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                              child: Text(
                                  getTranslated("shop_info", context) ?? '',
                                  overflow: TextOverflow.ellipsis)),
                        ],
                      )),
                ],
              ),
            ),
          ),
          Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  InfoFieldVIew(),
                  InfoFieldVIew(
                    isShopInfo: true,
                  ),
                ],
              )),
        ]);
      }),
      bottomNavigationBar:
      Consumer<AuthProvider>(builder: (context, authProvider, _) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearPercentIndicator(
                width: MediaQuery.of(context).size.width,
                lineHeight: 4.0,
                padding: EdgeInsets.zero,
                barRadius: const Radius.circular(Dimensions.radiusPill),
                percent: authProvider.selectionTabIndex == 1 ? 0.5 : 0.9,
                backgroundColor: ColorResources.border(context),
                progressColor: Theme.of(context).primaryColor,
              ),
              if (authProvider.isLoading)
                Container(
                  width: double.infinity,
                  color: ColorResources.surface(context),
                  padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.space12,
                      horizontal: Dimensions.space16),
                  child: CustomButton(
                      btnTxt: '', isLoading: true, onTap: () {}),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.space12,
                      horizontal: Dimensions.space16),
                  decoration:
                      BoxDecoration(color: ColorResources.surface(context)),
                  child: (authProvider.selectionTabIndex == 1)
                      ? SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            btnTxt: getTranslated('next', context),
                            icon: Icons.arrow_forward_rounded,
                            onTap: () {
                              if (!_validateSellerInfoStep(
                                  context, authProvider)) {
                                return;
                              }
                              _tabController!.animateTo(
                                  (_tabController!.index + 1) % 2);
                              selectedIndex = _tabController!.index + 1;
                              authProvider.setIndexForTabBar(selectedIndex);
                            },
                          ),
                        )
                      : Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: CustomButton(
                                btnTxt: getTranslated('back', context),
                                isOutlined: true,
                                icon: Icons.arrow_back_rounded,
                                onTap: () {
                                  _tabController!.animateTo(
                                      (_tabController!.index + 1) % 2);
                                  selectedIndex = _tabController!.index + 1;
                                  authProvider
                                      .setIndexForTabBar(selectedIndex);
                                },
                              ),
                            ),
                            const SizedBox(
                                width: Dimensions.paddingSizeSmall),
                            Expanded(
                              child: CustomButton(
                                btnTxt: getTranslated('submit', context),
                                onTap: () =>
                                    _handleSubmit(context, authProvider),
                              ),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
