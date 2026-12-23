import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/location_picker_screen.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_pass_textfeild.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/code_picker_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/more/seller_page_screen.dart';
String? droopUplocation, droopLat, droopLong;

class InfoFieldVIew extends StatefulWidget {
  final bool isShopInfo;
  const InfoFieldVIew({Key? key, this.isShopInfo = false}) : super(key: key);

  @override
  State<InfoFieldVIew> createState() => _InfoFieldVIewState();
}

class _InfoFieldVIewState extends State<InfoFieldVIew> {
  String? lat;
  String? long;
  String? _countryDialCode = "+880";
  String currency = '', country = '', selectedTimeZone = '';
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    getUserCurrentLocation();
    super.initState();
    _countryDialCode = CountryCode.fromCountryCode(
            Provider.of<SplashProvider>(context, listen: false)
                .configModel!
                .countryCode!)
        .dialCode;
  }

  String? droopUplocation, droopLat, droopLong;

  TextEditingController shopAddressController = TextEditingController();

  static const EdgeInsets _fieldMargin = EdgeInsets.fromLTRB(
      Dimensions.space20, 0, Dimensions.space20, Dimensions.space16);

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.space20, Dimensions.space8,
          Dimensions.space20, Dimensions.space12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).primaryColor),
          const SizedBox(width: Dimensions.space8),
          Expanded(
            child: Text(
              title,
              style: ubuntuTitle.copyWith(
                  fontSize: 15, color: ColorResources.textPrimary(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadTile(
    BuildContext context, {
    required String title,
    required String ratio,
    required String? path,
    required VoidCallback onTap,
    bool square = false,
    String? errorText,
  }) {
    final Color primary = Theme.of(context).primaryColor;
    final bool hasError = errorText != null && errorText.isNotEmpty;
    final Widget preview = path != null
        ? Image.file(File(path), fit: BoxFit.cover)
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ColorResources.primaryTint(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add_a_photo_outlined, size: 20, color: primary),
              ),
              const SizedBox(height: Dimensions.space8),
              Text(
                'Tap to upload',
                style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context)),
              ),
            ],
          );

    final Widget tile = DottedBorder(
      color: hasError
          ? ColorResources.danger
          : path != null
              ? primary.withOpacity(.5)
              : Theme.of(context).hintColor.withOpacity(.6),
      dashPattern: const [8, 4],
      borderType: BorderType.RRect,
      radius: const Radius.circular(Dimensions.radiusDefault),
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Material(
          color: ColorResources.surfaceVariant(context),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: square ? 140 : double.infinity,
              child: AspectRatio(
                aspectRatio: square ? 1 : 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    preview,
                    if (path != null)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          Dimensions.space20, 0, Dimensions.space20, Dimensions.space20),
      child: Column(
        crossAxisAlignment:
            square ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (!square) ...[
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: robotoMedium.copyWith(
                          color: ColorResources.textPrimary(context))),
                ),
                Text('Ratio $ratio',
                    style: ubuntuCaption.copyWith(
                        color: ColorResources.textSecondary(context))),
              ],
            ),
            const SizedBox(height: Dimensions.space8),
          ],
          tile,
          if (square) ...[
            const SizedBox(height: Dimensions.space8),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: '$title '),
                TextSpan(
                  text: '($ratio)',
                  style: TextStyle(color: ColorResources.textSecondary(context)),
                ),
              ]),
              textAlign: TextAlign.center,
              style: robotoMedium.copyWith(
                  color: ColorResources.textPrimary(context)),
            ),
          ],
          if (hasError) ...[
            const SizedBox(height: Dimensions.space8),
            Text(
              errorText,
              textAlign: square ? TextAlign.center : TextAlign.start,
              style: robotoRegular.copyWith(
                color: ColorResources.danger,
                fontSize: Dimensions.fontSizeSmall,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(builder: (authContext, authProvider, _) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(top: Dimensions.space16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.isShopInfo)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: _uploadTile(
                      context,
                      title: getTranslated('profile_image', context)!,
                      ratio: '1:1',
                      path: authProvider.sellerProfileImage?.path,
                      square: true,
                      errorText: authProvider.registerFieldError('profileImage'),
                      onTap: () => authProvider.pickImage(
                          true, false, false, false, false,
                          context: context),
                    ),
                  ),
                  _sectionTitle(context, getTranslated('seller_info', context) ?? 'Seller info',
                      Icons.person_outline_rounded),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('first_name', context),
                        focusNode: authProvider.firstNameNode,
                        nextNode: authProvider.lastNameNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.firstNameController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('firstName'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('firstName'),
                      )),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('last_name', context),
                        focusNode: authProvider.lastNameNode,
                        nextNode: authProvider.emailNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.lastNameController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('lastName'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('lastName'),
                      )),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('email_address', context),
                        focusNode: authProvider.emailNode,
                        nextNode: authProvider.phoneNode,
                        textInputType: TextInputType.emailAddress,
                        controller: authProvider.emailController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('email'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('email'),
                      )),
                  Container(
                    margin: _fieldMargin,
                    child: Row(children: [
                      if (!authProvider.isRegisterPhoneVerified)
                        CodePickerWidget(
                          onChanged: (CountryCode countryCode) {
                            _countryDialCode = countryCode.dialCode;
                            authProvider.setCountryDialCode(_countryDialCode);
                          },
                          initialSelection: _countryDialCode,
                          favorite: [authProvider.countryDialCode!],
                          showDropDownButton: true,
                          padding: EdgeInsets.zero,
                          showFlagMain: true,
                          textStyle: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .color),
                        ),
                      Expanded(
                          child: CustomTextField(
                        hintText: getTranslated('enter_phone_number', context),
                        controller: authProvider.phoneController,
                        focusNode: authProvider.phoneNode,
                        nextNode: authProvider.passwordNode,
                        isPhoneNumber: true,
                        maxSize: 10,
                        border: true,
                        idDate: authProvider.isRegisterPhoneVerified,
                        textInputAction: TextInputAction.next,
                        textInputType: TextInputType.phone,
                        errorText: authProvider.registerFieldError('phone'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('phone'),
                      )),
                      if (authProvider.isRegisterPhoneVerified)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.verified_rounded,
                              color: ColorResources.success, size: 22),
                        ),
                    ]),
                  ),
                  _sectionTitle(context, getTranslated('password', context) ?? 'Password',
                      Icons.lock_outline_rounded),
                  Container(
                      margin: _fieldMargin,
                      child: CustomPasswordTextField(
                        border: true,
                        hintTxt: getTranslated('password', context),
                        textInputAction: TextInputAction.next,
                        focusNode: authProvider.passwordNode,
                        nextNode: authProvider.confirmPasswordNode,
                        controller: authProvider.passwordController,
                        errorText: authProvider.registerFieldError('password'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('password'),
                      )),
                  Container(
                      margin: _fieldMargin,
                      child: CustomPasswordTextField(
                        border: true,
                        hintTxt: getTranslated('confirm_password', context),
                        textInputAction: TextInputAction.done,
                        focusNode: authProvider.confirmPasswordNode,
                        controller: authProvider.confirmPasswordController,
                        errorText:
                            authProvider.registerFieldError('confirmPassword'),
                        onChanged: (_) => authProvider
                            .clearRegisterFieldError('confirmPassword'),
                      )),
                  const SizedBox(height: Dimensions.space8),
                ],
              ),
            if (widget.isShopInfo)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, getTranslated('shop_info', context) ?? 'Shop info',
                      Icons.storefront_outlined),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('shop_name', context),
                        focusNode: authProvider.shopNameNode,
                        nextNode: authProvider.gstNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.shopNameController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('shopName'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('shopName'),
                      )),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        maxSize: 15,
                        hintText: "GST Number (Optional)",
                        focusNode: authProvider.gstNode,
                        nextNode: authProvider.shopAddressNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.gstController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('gst'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('gst'),
                      )),
                  Container(
                    margin: _fieldMargin,
                    child: TextFormField(
                      readOnly: true,
                      onTap: () async {
                        FocusScope.of(context).unfocus();
                        final result = await LocationPickerScreen.open(
                          context,
                          latitude: double.tryParse(
                                  authProvider.latController.text) ??
                              double.tryParse(lat ?? ''),
                          longitude: double.tryParse(
                                  authProvider.longController.text) ??
                              double.tryParse(long ?? ''),
                        );
                        if (result == null || !mounted) return;
                        setState(() {
                          if (result.state.isNotEmpty) {
                            authProvider.stateController.text = result.state;
                          }
                          if (result.city.isNotEmpty) {
                            authProvider.cityController.text = result.city;
                          }
                          if (result.area.isNotEmpty) {
                            authProvider.areaController.text = result.area;
                          }
                          if (result.zipCode.isNotEmpty) {
                            authProvider.zipCodeController.text =
                                result.zipCode;
                          }
                          authProvider.shopAddressController.text =
                              result.address;
                          authProvider.latController.text =
                              result.latitude.toString();
                          authProvider.longController.text =
                              result.longitude.toString();
                          authProvider.clearRegisterFieldError('shopAddress');
                        });

                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => PlacePicker(
                        //       selectInitialPosition: true,
                        //       enableMyLocationButton: true,
                        //       apiKey: Platform.isAndroid
                        //           ? "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ"
                        //           : "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ",
                        //       onPlacePicked: (result) {
                        //         print(
                        //             'Full Address: ${result.formattedAddress}');
                        //
                        //         // Extract components from address
                        //         for (var component
                        //             in result.addressComponents!) {
                        //           if (component.types.contains(
                        //               'administrative_area_level_1')) {
                        //             authProvider.stateController.text =
                        //                 component.longName; // State
                        //           } else if (component.types
                        //               .contains('locality')) {
                        //             authProvider.cityController.text =
                        //                 component.longName; // City
                        //           } else if (component.types
                        //                   .contains('sublocality_level_1') ||
                        //               component.types
                        //                   .contains('neighborhood')) {
                        //             authProvider.areaController.text =
                        //                 component.longName; // Area
                        //           } else if (component.types
                        //               .contains('postal_code')) {
                        //             authProvider.zipCodeController.text =
                        //                 component.longName; // Pincode
                        //           }
                        //         }
                        //
                        //         setState(() {
                        //           authProvider.shopAddressController.text =
                        //               result.formattedAddress.toString();
                        //           authProvider.latController.text =
                        //               result.geometry!.location.lat.toString();
                        //           authProvider.longController.text =
                        //               result.geometry!.location.lng.toString();
                        //         });
                        //         Navigator.of(context).pop();
                        //       },
                        //       initialPosition:
                        //           const LatLng(22.719568, 75.857727),
                        //       useCurrentLocation: true,
                        //     ),
                        //
                        //     // const MapScreen(
                        //     //   mapKey: 'AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ',
                        //     // ),
                        //   ),
                        // );

                        // .then((value) {
                        //   if (value != null) {
                        //     setState(() {
                        //       droopUplocation = value[2];
                        //       authProvider.latController.text =
                        //           value[0].toString();
                        //       authProvider.longController.text =
                        //           value[1].toString();
                        //       authProvider.shopAddressController.text =
                        //           droopUplocation.toString();
                        //     });
                        //   }
                        //   // Navigator.pop(context);
                        // }
                        // );
                      },
                      controller: authProvider.shopAddressController,
                      minLines: 1,
                      maxLines: 3,
                      style: robotoRegular.copyWith(
                          fontSize: 15,
                          color: ColorResources.textPrimary(context)),
                      decoration: InputDecoration(
                        hintText: 'Shop Address',
                        filled: true,
                        fillColor: Theme.of(context).highlightColor,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 14),
                        prefixIcon: Icon(Icons.location_on_outlined,
                            color: Theme.of(context).primaryColor, size: 20),
                        suffixIcon: Icon(Icons.map_outlined,
                            color: ColorResources.textSecondary(context),
                            size: 20),
                        alignLabelWithHint: true,
                        counterText: '',
                        hintStyle: robotoRegular.copyWith(
                            color: Theme.of(context).hintColor),
                        errorText:
                            authProvider.registerFieldError('shopAddress'),
                        errorMaxLines: 3,
                        errorStyle: robotoRegular.copyWith(
                          color: ColorResources.danger,
                          fontSize: Dimensions.fontSizeSmall,
                          height: 1.3,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          borderSide:
                              BorderSide(color: ColorResources.border(context)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          borderSide:
                              BorderSide(color: ColorResources.border(context)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          borderSide: BorderSide(
                              color: Theme.of(context).primaryColor,
                              width: 1.5),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          borderSide:
                              const BorderSide(color: ColorResources.danger),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          borderSide: const BorderSide(
                              color: ColorResources.danger, width: 1.5),
                        ),
                      ),
                    ),
                  ),

                  // Container(
                  //     margin: const EdgeInsets.only(
                  //         left: Dimensions.paddingSizeLarge,
                  //         right: Dimensions.paddingSizeLarge,
                  //         bottom: Dimensions.paddingSizeSmall),
                  //     child: CustomTextField(
                  //       onChanged: (value) {
                  //         print("fsdfsdfsff");
                  //
                  //       },
                  //       border: true,
                  //       maxLine: 3,
                  //       hintText: getTranslated('shop_address', context),
                  //       focusNode: authProvider.shopAddressNode,
                  //       textInputType: TextInputType.name,
                  //       controller: authProvider.shopAddressController,
                  //       textInputAction: TextInputAction.done,
                  //     )),
                  _sectionTitle(context, 'Branding', Icons.image_outlined),
                  Center(
                    child: _uploadTile(
                      context,
                      title:
                          '${getTranslated('business_or_shop_logo', context)}',
                      ratio: '1:1',
                      path: authProvider.shopLogo?.path,
                      square: true,
                      errorText: authProvider.registerFieldError('shopLogo'),
                      onTap: () => authProvider.pickImage(
                          false, true, false, false, false,
                          context: context),
                    ),
                  ),
                  _uploadTile(
                    context,
                    title:
                        '${getTranslated('business_or_shop_banner', context)}',
                    ratio: '3:1',
                    path: authProvider.shopBanner?.path,
                    errorText: authProvider.registerFieldError('shopBanner'),
                    onTap: () => authProvider.pickImage(
                        false, false, false, false, false,
                        context: context),
                  ),
                  _uploadTile(
                    context,
                    title:
                        '${getTranslated('store_secondary_banner', context)}',
                    ratio: '3:1',
                    path: authProvider.secondaryBanner?.path,
                    errorText:
                        authProvider.registerFieldError('secondaryBanner'),
                    onTap: () => authProvider.pickImage(
                        false, false, false, false, false,
                        secondary: true, context: context),
                  ),
                  _sectionTitle(context, 'KYC documents',
                      Icons.badge_outlined),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        maxSize: 10,
                        hintText: 'PAN Card Number',
                        focusNode: authProvider.panNumberNode,
                        nextNode: authProvider.aadharNumberNode,
                        textInputType: TextInputType.text,
                        capitalization: TextCapitalization.characters,
                        controller: authProvider.panNumberController,
                        textInputAction: TextInputAction.next,
                        errorText: authProvider.registerFieldError('panNumber'),
                        onChanged: (_) =>
                            authProvider.clearRegisterFieldError('panNumber'),
                      )),
                  Container(
                      margin: _fieldMargin,
                      child: CustomTextField(
                        border: true,
                        maxSize: 12,
                        digitsOnly: true,
                        hintText: 'Aadhaar Number',
                        focusNode: authProvider.aadharNumberNode,
                        textInputType: TextInputType.number,
                        controller: authProvider.aadharNumberController,
                        textInputAction: TextInputAction.done,
                        errorText:
                            authProvider.registerFieldError('aadharNumber'),
                        onChanged: (_) => authProvider
                            .clearRegisterFieldError('aadharNumber'),
                      )),
                  _uploadTile(
                    context,
                    title: 'Aadhar Front',
                    ratio: '3:1',
                    path: authProvider.aadharFrontImage?.path,
                    errorText: authProvider.registerFieldError('aadharFront'),
                    onTap: () => authProvider.pickImage(
                        false, false, false, true, false,
                        context: context),
                  ),
                  _uploadTile(
                    context,
                    title: 'Aadhar Back',
                    ratio: '3:1',
                    path: authProvider.aadharBackImage?.path,
                    errorText: authProvider.registerFieldError('aadharBack'),
                    onTap: () => authProvider.pickImage(
                        false, false, false, false, false,
                        isAadharBack: true, context: context),
                  ),
                  _uploadTile(
                    context,
                    title: 'Pan card',
                    ratio: '3:1',
                    path: authProvider.panCard?.path,
                    errorText: authProvider.registerFieldError('panCard'),
                    onTap: () => authProvider.pickImage(
                        false, false, false, false, true,
                        context: context),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Dimensions.space8, 0,
                        Dimensions.space20, Dimensions.space24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                      children: [
                        Consumer<AuthProvider>(
                            builder: (context, authProvider, child) =>
                                Checkbox(
                                    checkColor: ColorResources.white,
                                    activeColor:
                                        Theme.of(context).primaryColor,
                                    value: authProvider.isTermsAndCondition,
                                    onChanged: authProvider
                                        .updateTermsAndCondition)),
                        Expanded(
                          child: InkWell(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => SellerPageScreen(
                                              pageUri: AppConstants
                                                  .termsConditionPageUri,
                                              fallbackTitle: getTranslated(
                                                  'terms_and_condition',
                                                  context),
                                            )));
                              },
                              child: Text.rich(
                                TextSpan(children: [
                                  TextSpan(
                                      text:
                                          '${getTranslated('i_agree_to_your', context)!} ',
                                      style: robotoRegular.copyWith(
                                          color: ColorResources.textSecondary(
                                              context))),
                                  TextSpan(
                                      text: getTranslated(
                                          'terms_and_condition', context)!,
                                      style: robotoMedium.copyWith(
                                        color: Theme.of(context).primaryColor,
                                        decoration: TextDecoration.underline,
                                        decorationColor:
                                            Theme.of(context).primaryColor,
                                      )),
                                ]),
                              )),
                        ),
                      ],
                        ),
                        if (authProvider.registerFieldError('terms') != null)
                          Padding(
                            padding: const EdgeInsets.only(
                                left: Dimensions.space12,
                                right: Dimensions.space8),
                            child: Text(
                              authProvider.registerFieldError('terms')!,
                              style: robotoRegular.copyWith(
                                color: ColorResources.danger,
                                fontSize: Dimensions.fontSizeSmall,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              )
          ],
        ),
          ),
        ),
      );
    });
  }

  Future<void> getUserCurrentLocation() async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      print("checking permission here $permission");
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location Not Available');
      }
    }
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    lat = position.latitude.toString();
    long = position.longitude.toString();

    List<Placemark> placemark = await placemarkFromCoordinates(
      double.parse(lat.toString()), double.parse(long.toString()),
      // localeIdentifier: "en",
    );
    if (mounted) {
      setState(() {
        lat = position.latitude.toString();
        long = position.longitude.toString();
      });
    }
  }
}
