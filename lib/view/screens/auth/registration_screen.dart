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

  String _message(BuildContext context, String key, String fallback) {
    return getTranslated(key, context) ?? fallback;
  }

  bool _validateSellerInfoStep(
      BuildContext context, AuthProvider authProvider) {
    final phone = authProvider.phoneController.text.trim();
    final password = authProvider.passwordController.text.trim();
    final email = authProvider.emailController.text.trim();
    final errors = <String, String?>{
      'firstName': authProvider.firstNameController.text.trim().isEmpty
          ? _message(context, 'first_name_is_required', 'First name is required')
          : null,
      'lastName': authProvider.lastNameController.text.trim().isEmpty
          ? _message(context, 'last_name_is_required', 'Last name is required')
          : null,
      'email': email.isEmpty
          ? _message(context, 'email_is_required', 'Email is required')
          : EmailChecker.isNotValid(email)
              ? _message(context, 'email_is_ot_valid', 'Email is not valid')
              : null,
      'phone': phone.isEmpty
          ? _message(context, 'phone_is_required', 'Phone number is required')
          : !_phoneNumberPattern.hasMatch(phone)
              ? _message(context, 'enter_valid_10_digit_mobile_number',
                  'Please enter a valid 10-digit mobile number (numbers only)')
              : !authProvider.isRegisterPhoneVerified
                  ? _message(context, 'please_verify_phone_first',
                      'Please verify your phone number first')
                  : null,
      'password': password.isEmpty
          ? _message(context, 'please_enter_password', 'Please enter password')
          : password.length < 8
              ? _message(context, 'password_minimum_length_is_6',
                  'Password must be at least 8 characters')
              : null,
      'confirmPassword':
          authProvider.confirmPasswordController.text.trim().isEmpty
              ? _message(context, 'confirm_password_is_required',
                  'Confirm password is required')
              : password != authProvider.confirmPasswordController.text.trim()
                  ? _message(
                      context, 'password_is_mismatch', 'Password does not match')
                  : null,
      'profileImage': authProvider.sellerProfileImage == null
          ? _message(
              context, 'profile_image_is_required', 'Profile image is required')
          : null,
    };

    authProvider.setRegisterFieldErrors(errors);
    return errors.values.every((error) => error == null);
  }

  bool _validateShopInfoStep(
      BuildContext context, AuthProvider authProvider) {
    final gst = authProvider.gstController.text.trim();
    final pan = authProvider.panNumberController.text.trim().toUpperCase();
    final aadhar = authProvider.aadharNumberController.text.trim();
    final errors = <String, String?>{
      'shopName': authProvider.shopNameController.text.trim().isEmpty
          ? _message(context, 'shop_name_is_required', 'Shop name is required')
          : null,
      'shopAddress': authProvider.shopAddressController.text.trim().isEmpty
          ? _message(
              context, 'shop_address_is_required', 'Shop address is required')
          : null,
      'gst': gst.isNotEmpty && gst.length > 15
          ? 'GST number must not exceed 15 characters'
          : null,
      'shopLogo': authProvider.shopLogo == null
          ? _message(context, 'shop_logo_is_required', 'Shop logo is required')
          : null,
      'shopBanner': authProvider.shopBanner == null
          ? _message(
              context, 'shop_banner_is_required', 'Shop banner is required')
          : null,
      'secondaryBanner': authProvider.secondaryBanner == null
          ? _message(context, 'secondary_banner_is_required',
              'Secondary banner is required')
          : null,
      'panNumber': pan.isEmpty
          ? 'PAN number is required'
          : !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)
              ? 'Enter a valid PAN number (e.g. AAAPA1234A)'
              : null,
      'aadharNumber': aadhar.isEmpty
          ? 'Aadhaar number is required'
          : !RegExp(r'^[0-9]{12}$').hasMatch(aadhar)
              ? 'Aadhaar number must be 12 digits'
              : null,
      'aadharFront': authProvider.aadharFrontImage == null
          ? 'Please add Aadhar front image'
          : null,
      'aadharBack': authProvider.aadharBackImage == null
          ? 'Please add Aadhar back image'
          : null,
      'panCard':
          authProvider.panCard == null ? 'Please add Pan card' : null,
      'terms': authProvider.isTermsAndCondition != true
          ? _message(context, 'please_accept_terms_and_condition',
              'Please accept Terms & Conditions to continue')
          : null,
    };

    authProvider.setRegisterFieldErrors(errors);
    return errors.values.every((error) => error == null);
  }

  void _handleSubmit(BuildContext context, AuthProvider authProvider) {
    final sellerValid = _validateSellerInfoStep(context, authProvider);
    final shopValid = _validateShopInfoStep(context, authProvider);
    if (!sellerValid) {
      _tabController?.animateTo(0);
      selectedIndex = 0;
      authProvider.setIndexForTabBar(1);
      return;
    }
    if (!shopValid) {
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
      panNumber: authProvider.panNumberController.text.trim().toUpperCase(),
      aadharNumber: authProvider.aadharNumberController.text.trim(),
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
