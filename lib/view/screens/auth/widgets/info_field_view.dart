import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:map_location_picker/map_location_picker.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_pass_textfeild.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/code_picker_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/more/seller_page_screen.dart';

import '../../../../utill/MapScreen.dart';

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

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(builder: (authContext, authProvider, _) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.isShopInfo)
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: Dimensions.paddingSizeSmall),
                    child: Align(
                        alignment: Alignment.center,
                        child: DottedBorder(
                          color: Theme.of(context).hintColor,
                          dashPattern: const [10, 5],
                          borderType: BorderType.RRect,
                          radius: const Radius.circular(
                              Dimensions.paddingSizeSmall),
                          child: Stack(children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  Dimensions.paddingSizeSmall),
                              child: authProvider.sellerProfileImage != null
                                  ? Image.file(
                                      File(authProvider
                                          .sellerProfileImage!.path),
                                      width: 150,
                                      height: 150,
                                      fit: BoxFit.cover,
                                    )
                                  : SizedBox(
                                      height: 150,
                                      width: 150,
                                      child: Image.asset(
                                          Images.cameraPlaceholder,
                                          scale: 3),
                                    ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              top: 0,
                              left: 0,
                              child: InkWell(
                                onTap: () => authProvider.pickImage(
                                    true, false, false, false, false,
                                    context: context),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .hintColor
                                        .withOpacity(.08),
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.paddingSizeSmall),
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        )),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeMedium,
                        bottom: Dimensions.paddingSizeExtraLarge),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('profile_image', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(1:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeSmall),
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('first_name', context),
                        focusNode: authProvider.firstNameNode,
                        nextNode: authProvider.lastNameNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.firstNameController,
                        textInputAction: TextInputAction.next,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeSmall),
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('last_name', context),
                        focusNode: authProvider.lastNameNode,
                        nextNode: authProvider.emailNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.lastNameController,
                        textInputAction: TextInputAction.next,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeSmall),
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('email_address', context),
                        focusNode: authProvider.emailNode,
                        nextNode: authProvider.phoneNode,
                        textInputType: TextInputType.emailAddress,
                        controller: authProvider.emailController,
                        textInputAction: TextInputAction.next,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Container(
                    margin: const EdgeInsets.only(
                        left: Dimensions.paddingSizeDefault,
                        right: Dimensions.paddingSizeDefault),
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
                      )),
                      if (authProvider.isRegisterPhoneVerified)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(Icons.verified,
                              color: Colors.green, size: 22),
                        ),
                    ]),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeMedium),
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeDefault),
                      child: CustomPasswordTextField(
                        border: true,
                        hintTxt: getTranslated('password', context),
                        textInputAction: TextInputAction.next,
                        focusNode: authProvider.passwordNode,
                        nextNode: authProvider.confirmPasswordNode,
                        controller: authProvider.passwordController,
                      )),
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeDefault),
                      child: CustomPasswordTextField(
                        border: true,
                        hintTxt: getTranslated('confirm_password', context),
                        textInputAction: TextInputAction.done,
                        focusNode: authProvider.confirmPasswordNode,
                        controller: authProvider.confirmPasswordController,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                ],
              ),
            if (widget.isShopInfo)
              Column(
                children: [
                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeSmall,
                          top: Dimensions.paddingSizeSmall),
                      child: CustomTextField(
                        border: true,
                        hintText: getTranslated('shop_name', context),
                        focusNode: authProvider.shopNameNode,
                        nextNode: authProvider.gstNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.shopNameController,
                        textInputAction: TextInputAction.next,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  Container(
                      margin: const EdgeInsets.only(
                          left: Dimensions.paddingSizeLarge,
                          right: Dimensions.paddingSizeLarge,
                          bottom: Dimensions.paddingSizeSmall,
                          top: Dimensions.paddingSizeSmall),
                      child: CustomTextField(
                        border: true,
                        maxSize: 15,
                        hintText: "Gst Number",
                        focusNode: authProvider.gstNode,
                        nextNode: authProvider.shopAddressNode,
                        textInputType: TextInputType.name,
                        controller: authProvider.gstController,
                        textInputAction: TextInputAction.next,
                      )),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  Container(
                    margin: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeSmall,
                        top: Dimensions.paddingSizeSmall),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border:
                            Border.all(color: Colors.grey.withOpacity(0.3))),
                    child: TextFormField(
                      readOnly: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => MapLocationPicker(
                                    config: MapLocationPickerConfig(
                                      apiKey: Platform.isAndroid
                                          ? "AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM"
                                          : "AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM",
                                      initialPosition: LatLng(
                                        double.tryParse(lat.toString()) ?? 0.0,
                                        double.tryParse(long.toString()) ?? 0.0,
                                      ),
                                      onNext: (result) {
                                        if (result != null) {
                                          print(
                                              'Full Address: ${result.formattedAddress}');

                                          // Extract components from address
                                          for (var component
                                              in result.addressComponents!) {
                                            if (component.types.contains(
                                                'administrative_area_level_1')) {
                                              authProvider
                                                      .stateController.text =
                                                  component.longName; // State
                                            } else if (component.types
                                                .contains('locality')) {
                                              authProvider.cityController.text =
                                                  component.longName; // City
                                            } else if (component.types.contains(
                                                    'sublocality_level_1') ||
                                                component.types
                                                    .contains('neighborhood')) {
                                              authProvider.areaController.text =
                                                  component.longName; // Area
                                            } else if (component.types
                                                .contains('postal_code')) {
                                              authProvider
                                                      .zipCodeController.text =
                                                  component.longName; // Pincode
                                            }
                                          }

                                          setState(() {
                                            authProvider.shopAddressController
                                                    .text =
                                                result.formattedAddress
                                                    .toString();
                                            authProvider.latController.text =
                                                result.geometry!.location.lat
                                                    .toString();
                                            authProvider.longController.text =
                                                result.geometry!.location.lng
                                                    .toString();
                                          });
                                          Navigator.of(context).pop();
                                        }
                                      },
                                    ),
                                  )),
                        );

                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => PlacePicker(
                        //       selectInitialPosition: true,
                        //       enableMyLocationButton: true,
                        //       apiKey: Platform.isAndroid
                        //           ? "AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM"
                        //           : "AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM",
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
                        //     //   mapKey: 'AIzaSyBWG0ZCi63QT7H6rDeP7FUTxP12GHhwrZM',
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
                      decoration: InputDecoration(
                        hintText: 'Shop Address',
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                          color: Theme.of(context).primaryColor,
                        )),
                        filled: false,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 10.0, horizontal: 10),
                        alignLabelWithHint: true,
                        counterText: '',
                        hintStyle: titilliumRegular.copyWith(
                            color: Theme.of(context).hintColor),
                        errorStyle: const TextStyle(height: 1.5),
                        border: InputBorder.none,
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
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text(
                            '${getTranslated('business_or_shop_logo', context)}',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.shopLogo != null
                                ? Image.file(
                                    File(authProvider.shopLogo!.path),
                                    width: 150,
                                    height: 150,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 150,
                                    width: 150,
                                    child: Image.asset(Images.cameraPlaceholder,
                                        scale: 3)),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, true, false, false, false,
                                  context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(1:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text(
                            '${getTranslated('business_or_shop_banner', context)}',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.shopBanner != null
                                ? Image.file(
                                    File(authProvider.shopBanner!.path),
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 120,
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    child: Image.asset(
                                      Images.cameraPlaceholder,
                                      scale: 3,
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, false, false, false, false,
                                  context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(3:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text(
                            '${getTranslated('store_secondary_banner', context)}',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.secondaryBanner != null
                                ? Image.file(
                                    File(authProvider.secondaryBanner!.path),
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 120,
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    child: Image.asset(
                                      Images.cameraPlaceholder,
                                      scale: 3,
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, false, false, false, false,
                                  secondary: true, context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(3:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),

                  // Aadhar Front
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text('Aadhar Front',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.aadharFrontImage != null
                                ? Image.file(
                                    File(authProvider.aadharFrontImage!.path),
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 120,
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    child: Image.asset(
                                      Images.cameraPlaceholder,
                                      scale: 3,
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, false, false, true, false,
                                  context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(3:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),

                  // Aadhar Back
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text('Aadhar Back',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.aadharBackImage != null
                                ? Image.file(
                                    File(authProvider.aadharBackImage!.path),
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 120,
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    child: Image.asset(
                                      Images.cameraPlaceholder,
                                      scale: 3,
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, false, false, false, false,
                                  isAadharBack: true, context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(3:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Dimensions.paddingSizeLarge,
                        right: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      children: [
                        Text('Pan card',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault)),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Align(
                      alignment: Alignment.center,
                      child: DottedBorder(
                        dashPattern: const [10, 5],
                        color: Theme.of(context).hintColor,
                        borderType: BorderType.RRect,
                        radius:
                            const Radius.circular(Dimensions.paddingSizeSmall),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Dimensions.paddingSizeSmall),
                            child: authProvider.panCard != null
                                ? Image.file(
                                    File(authProvider.panCard!.path),
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : SizedBox(
                                    height: 120,
                                    width:
                                        MediaQuery.of(context).size.width - 40,
                                    child: Image.asset(
                                      Images.cameraPlaceholder,
                                      scale: 3,
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => authProvider.pickImage(
                                  false, false, false, false, true,
                                  context: context),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .hintColor
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.paddingSizeSmall),
                                ),
                              ),
                            ),
                          ),
                        ]),
                      )),
                  Padding(
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeDefault),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(getTranslated('image_size', context)!,
                            style: robotoRegular),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          '(3:1)',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Container(
                    margin: const EdgeInsets.only(
                        right: Dimensions.paddingSizeSmall),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            InkWell(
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
                                child: Row(children: [
                                  Text(getTranslated(
                                      'i_agree_to_your', context)!),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeExtraSmall),
                                  Text(
                                      getTranslated(
                                          'terms_and_condition', context)!,
                                      style: robotoMedium),
                                ])),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              )
          ],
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
