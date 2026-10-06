import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/shop_info_model.dart';
import 'package:sixvalley_vendor_app/helper/image_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/location_picker_screen.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';

class ShopUpdateScreen extends StatefulWidget {
  const ShopUpdateScreen({Key? key}) : super(key: key);

  @override
  ShopUpdateScreenState createState() => ShopUpdateScreenState();
}

class ShopUpdateScreenState extends State<ShopUpdateScreen> {
  final FocusNode _sNameFocus = FocusNode();
  final FocusNode _cNumberFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();

  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  File? file;
  final picker = ImagePicker();
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();

  void _choose() async {
    final pickedFile = await ImagePickerHelper.pickImageWithSourceSheet(
      context,
      imageQuality: 50,
      maxHeight: 500,
      maxWidth: 500,
    );
    setState(() {
      if (pickedFile != null) {
        file = File(pickedFile.path);
      }
    });
  }

  bool _controllersInitialized = false;

  Future<void> _pickAddressFromMap() async {
    FocusScope.of(context).unfocus();
    final result = await LocationPickerScreen.open(context);
    if (result == null || !mounted) return;
    setState(() => _addressController.text = result.address);
  }

  _updateShop() async {
    String shopName = _shopNameController.text.trim();
    String contactNumber = _contactNumberController.text.trim();
    String address = _addressController.text.trim();

    if (Provider.of<ShopProvider>(context, listen: false).shopModel!.name ==
            _shopNameController.text &&
        Provider.of<ShopProvider>(context, listen: false).shopModel!.contact ==
            _contactNumberController.text &&
        Provider.of<ShopProvider>(context, listen: false).shopModel!.address ==
            _addressController.text &&
        file == null &&
        Provider.of<AuthProvider>(context, listen: false).shopBanner == null &&
        Provider.of<AuthProvider>(context, listen: false).secondaryBanner ==
            null) {
      showCustomSnackBar(
          getTranslated('change_something_to_update', context), context);
    } else if (shopName.isEmpty) {
      showCustomSnackBar(getTranslated('enter_first_name', context), context);
    } else if (contactNumber.isEmpty) {
      showCustomSnackBar(
          getTranslated('enter_contact_number', context), context);
    } else if (address.isEmpty) {
      showCustomSnackBar(getTranslated('enter_address', context), context);
    } else {
      ShopModel updateShopModel =
          Provider.of<ShopProvider>(context, listen: false).shopModel!;
      updateShopModel.name = _shopNameController.text;
      updateShopModel.contact = _contactNumberController.text;
      updateShopModel.address = _addressController.text;

      await Provider.of<ShopProvider>(context, listen: false)
          .updateShopInfo(updateShopModel, file);
    }
  }

  @override
  void initState() {
    super.initState();
  }

  Widget _label(String? text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.space8),
      child: Text(text ?? '',
          style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: ColorResources.textPrimary(context))),
    );
  }

  Widget _sectionCard({required String? title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Dimensions.space16),
      padding: const EdgeInsets.all(Dimensions.space16),
      decoration: BoxDecoration(
        color: ColorResources.surface(context),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: ColorResources.border(context)),
        boxShadow: ThemeShadow.card(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.space8),
              decoration: BoxDecoration(
                color: ColorResources.primaryTint(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              ),
              child: Icon(icon, size: 18, color: Theme.of(context).primaryColor),
            ),
            const SizedBox(width: Dimensions.space12),
            Expanded(
              child: Text(title ?? '',
                  style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context))),
            ),
          ]),
          const SizedBox(height: Dimensions.space16),
          ...children,
        ],
      ),
    );
  }

  Widget _bannerPicker({
    required String? title,
    required String? localPath,
    required String networkImage,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: _label(title)),
          Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.space8),
            child: Text.rich(TextSpan(children: [
              TextSpan(text: '${getTranslated('image_size', context) ?? ''} '),
              TextSpan(text: '(3:1)', style: TextStyle(color: Theme.of(context).primaryColor)),
            ]), style: ubuntuCaption.copyWith(color: ColorResources.textSecondary(context))),
          ),
        ]),
        DottedBorder(
          dashPattern: const [8, 4],
          color: ColorResources.border(context),
          strokeWidth: 1.5,
          borderType: BorderType.RRect,
          radius: const Radius.circular(Dimensions.radiusDefault),
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: Material(
              color: ColorResources.surfaceVariant(context),
              child: InkWell(
                onTap: onTap,
                child: AspectRatio(
                  aspectRatio: 3,
                  child: Stack(fit: StackFit.expand, children: [
                    localPath != null
                        ? Image.file(File(localPath), fit: BoxFit.cover)
                        : CustomImage(image: networkImage),
                    Positioned(
                      right: Dimensions.space8,
                      bottom: Dimensions.space8,
                      child: _editBadge(),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _editBadge() {
    return Container(
      padding: const EdgeInsets.all(Dimensions.space8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        shape: BoxShape.circle,
        border: Border.all(color: ColorResources.surface(context), width: 2),
        boxShadow: ThemeShadow.raised(context),
      ),
      child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: getTranslated('shop_settings', context),
      ),
      key: _scaffoldKey,
      backgroundColor: ColorResources.getHomeBg(context),
      body: Consumer<ShopProvider>(
        builder: (context, shop, child) {
          if (!_controllersInitialized) {
            _shopNameController.text = shop.shopModel!.name ?? '';
            _contactNumberController.text = shop.shopModel!.contact ?? '';
            _addressController.text = shop.shopModel!.address ?? '';
            _controllersInitialized = true;
          }

          return Consumer<AuthProvider>(builder: (context, authProvider, _) {
            final String shopImageUrl = Provider.of<SplashProvider>(context, listen: false).baseUrls!.shopImageUrl ?? '';
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(Dimensions.space16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      _sectionCard(
                        title: getTranslated('update_logo', context),
                        icon: Icons.storefront_outlined,
                        children: [
                          Center(
                            child: GestureDetector(
                              onTap: _choose,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ColorResources.surfaceVariant(context),
                                      border: Border.all(color: ColorResources.surface(context), width: 3),
                                      boxShadow: ThemeShadow.raised(context),
                                    ),
                                    child: ClipOval(
                                      child: file == null
                                          ? CustomImage(
                                              height: 120,
                                              width: 120,
                                              image: '$shopImageUrl/${shop.shopModel!.image}')
                                          : Image.file(file!, width: 120, height: 120, fit: BoxFit.cover),
                                    ),
                                  ),
                                  Positioned(right: 0, bottom: 4, child: _editBadge()),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      _sectionCard(
                        title: getTranslated('shop_info', context),
                        icon: Icons.info_outline_rounded,
                        children: [
                          _label(getTranslated('shop_name', context)),
                          CustomTextField(
                            border: true,
                            isDescription: true,
                            textInputType: TextInputType.name,
                            focusNode: _sNameFocus,
                            nextNode: _cNumberFocus,
                            hintText: shop.shopModel!.name ?? '',
                            controller: _shopNameController,
                          ),
                          const SizedBox(height: Dimensions.space16),
                          _label(getTranslated('contact_number', context)),
                          CustomTextField(
                            border: true,
                            textInputType: TextInputType.number,
                            focusNode: _cNumberFocus,
                            nextNode: _addressFocus,
                            hintText: shop.shopModel!.contact,
                            controller: _contactNumberController,
                            isPhoneNumber: true,
                          ),
                          const SizedBox(height: Dimensions.space16),
                          _label(getTranslated('address', context)),
                          CustomTextField(
                            border: true,
                            maxLine: 4,
                            textInputType: TextInputType.text,
                            focusNode: _addressFocus,
                            hintText: shop.shopModel!.address ?? "",
                            controller: _addressController,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _pickAddressFromMap,
                              icon: const Icon(Icons.map_outlined, size: 18),
                              label: const Text('Select on map'),
                            ),
                          ),
                        ],
                      ),

                      _sectionCard(
                        title: getTranslated('business_or_shop_banner', context),
                        icon: Icons.photo_library_outlined,
                        children: [
                          _bannerPicker(
                            title: getTranslated('business_or_shop_banner', context),
                            localPath: authProvider.shopBanner?.path,
                            networkImage: '$shopImageUrl/banner/${shop.shopModel!.banner}',
                            onTap: () => authProvider.pickImage(
                                false, false, false, false, false,
                                context: context),
                          ),
                          const SizedBox(height: Dimensions.space20),
                          _bannerPicker(
                            title: getTranslated('store_secondary_banner', context),
                            localPath: authProvider.secondaryBanner?.path,
                            networkImage: '$shopImageUrl/banner/${shop.shopModel!.bottomBanner}',
                            onTap: () => authProvider.pickImage(
                                false, false, false, false, false,
                                secondary: true,
                                context: context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          });
        },
      ),
      bottomNavigationBar: Consumer<ShopProvider>(builder: (context, shopProvider, _) {
        return Container(
          decoration: BoxDecoration(
            color: ColorResources.surface(context),
            border: Border(top: BorderSide(color: ColorResources.border(context))),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Dimensions.space16, Dimensions.space12, Dimensions.space16, Dimensions.space12),
              child: shopProvider.isLoading
                  ? CustomButton(btnTxt: '', isLoading: true, onTap: () {})
                  : CustomButton(
                      btnTxt: getTranslated('update_shop', context),
                      icon: Icons.check_rounded,
                      onTap: () => _updateShop()),
            ),
          ),
        );
      }),
    );
  }
}
