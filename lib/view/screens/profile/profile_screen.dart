import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/response_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/helper/image_picker_helper.dart';
import 'package:sixvalley_vendor_app/helper/image_url_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/bank_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/location_picker_screen.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  final FocusNode _shopNameFocus = FocusNode();
  final FocusNode _gstFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController shopAddressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController zipCodeController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController typeController = TextEditingController();

  File? profileFile;
  File? shopLogoFile;
  XFile? shopBannerFile;
  XFile? secondaryBannerFile;
  File? aadharFile;
  File? aadharBackFile;
  File? panCardFile;

  String? lat;
  String? long;
  String? _existingAadharUrl;
  String? _existingAadharBackUrl;
  String? _existingPanUrl;
  bool _pageLoading = true;
  int _imageCacheVersion = 0;

  final picker = ImagePicker();

  void _refreshImageCache([String? seed]) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (seed != null && seed.isNotEmpty) {
      _imageCacheVersion = seed.hashCode ^ now;
    } else {
      _imageCacheVersion = now;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    getUserCurrentLocation();
  }

  Future<void> _loadData() async {
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    await profileProvider.getSellerInfo();
    await shopProvider.getShopInfo();
    if (profileProvider.userId != null) {
      await profileProvider.getUserKYC(
          context, profileProvider.userId.toString());
    }

    if (mounted) {
      _refreshImageCache(profileProvider.userInfoModel?.updatedAt);
      _applyProfileData(profileProvider, shopProvider);
      setState(() => _pageLoading = false);
    }
  }

  void _applyProfileData(ProfileProvider profile, ShopProvider shop) {
    final user = profile.userInfoModel;
    if (user == null) return;

    _firstNameController.text = user.fName ?? '';
    _lastNameController.text = user.lName ?? '';
    _phoneController.text = _normalizePhone(user.phone ?? '');
    _emailController.text = user.email ?? '';
    _gstController.text = user.gst ?? '';
    typeController.text =
        (user.type == null || user.type!.isEmpty) ? 'service' : user.type!;
    shopAddressController.text = (user.address?.trim().isNotEmpty == true)
        ? user.address!.trim()
        : (shop.shopModel?.address?.trim() ?? '');
    cityController.text = user.city ?? '';
    areaController.text = user.area ?? '';
    zipCodeController.text = user.zipCode ?? '';
    stateController.text = user.state ?? '';
    _shopNameController.text =
        shop.shopModel?.name?.trim() ?? user.shopName?.trim() ?? '';

    if (user.latitude != null && user.latitude!.isNotEmpty) {
      lat = user.latitude;
    }
    if (user.longitude != null && user.longitude!.isNotEmpty) {
      long = user.longitude;
    }

    final kyc = profile.kycInfoModel;
    _existingAadharUrl = ImageUrlHelper.firstImagePath([
      user.aadharFrontImage,
      user.adharFrontFullUrl,
      kyc?.aadharfront,
      kyc?.adhar_front,
      ImageUrlHelper.looksLikeImagePath(user.aadhar) ? user.aadhar : null,
    ]);
    _existingAadharBackUrl = ImageUrlHelper.firstImagePath([
      user.aadharBackImage,
      user.adharBackFullUrl,
      kyc?.adhar_back,
      kyc?.aadharback,
    ]);
    _existingPanUrl = ImageUrlHelper.firstImagePath([
      user.panImage,
      kyc?.pan_image,
      ImageUrlHelper.looksLikeImagePath(user.panCard) ? user.panCard : null,
    ]);
  }

  String? _profileImageUrl(SellerModel user, String? sellerImageBase) {
    return ImageUrlHelper.resolveCached(
        user.image, sellerImageBase, _imageCacheVersion);
  }

  String? _shopLogoUrl(SellerModel user, ShopProvider shop, String? shopImageBase) {
    final url = ImageUrlHelper.resolveShopLogo(
      shop.shopModel?.image ?? user.shopLogo,
      shopImageBase,
    );
    return url == null
        ? null
        : ImageUrlHelper.appendCacheBuster(url, _imageCacheVersion);
  }

  String? _shopBannerUrl(SellerModel user, ShopProvider shop, String? shopImageBase) {
    final url = ImageUrlHelper.resolveShopBanner(
      shop.shopModel?.banner ?? user.shopBanner,
      shopImageBase,
    );
    return url == null
        ? null
        : ImageUrlHelper.appendCacheBuster(url, _imageCacheVersion);
  }

  String? _shopSecondaryBannerUrl(
      SellerModel user, ShopProvider shop, String? shopImageBase) {
    final url = ImageUrlHelper.resolveShopBanner(
      shop.shopModel?.bottomBanner ?? user.shopBottomBanner,
      shopImageBase,
    );
    return url == null
        ? null
        : ImageUrlHelper.appendCacheBuster(url, _imageCacheVersion);
  }

  String? _kycImageUrl(String? path, String? sellerImageBase) {
    return ImageUrlHelper.resolveCached(
        path, sellerImageBase, _imageCacheVersion);
  }

  Future<void> _pickImage(String type) async {
    final maxSize = type == 'profile' || type == 'shopLogo' ? 500.0 : null;
    final maxWidth = type == 'profile' || type == 'shopLogo'
        ? 500.0
        : type == 'shopBanner' || type == 'secondaryBanner'
            ? 1200.0
            : null;
    final maxHeight = type == 'profile' || type == 'shopLogo'
        ? 500.0
        : type == 'shopBanner' || type == 'secondaryBanner'
            ? 800.0
            : null;

    final picked = await ImagePickerHelper.pickImageWithSourceSheet(
      context,
      imageQuality: 50,
      maxHeight: maxHeight,
      maxWidth: maxWidth ?? maxSize,
    );
    if (picked == null) return;
    setState(() {
      switch (type) {
        case 'profile':
          profileFile = File(picked.path);
          break;
        case 'shopLogo':
          shopLogoFile = File(picked.path);
          break;
        case 'shopBanner':
          shopBannerFile = picked;
          break;
        case 'secondaryBanner':
          secondaryBannerFile = picked;
          break;
        case 'aadhar':
          aadharFile = File(picked.path);
          break;
        case 'aadharBack':
          aadharBackFile = File(picked.path);
          break;
        case 'panCard':
          panCardFile = File(picked.path);
          break;
      }
    });
  }


  String? _effectiveAddress(SellerModel user, ShopProvider shop) {
    if (user.address?.trim().isNotEmpty == true) {
      return user.address!.trim();
    }
    return shop.shopModel?.address?.trim() ?? '';
  }

  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  bool _hasChanges(SellerModel original, ShopProvider shop) {
    final effectiveAddress = _effectiveAddress(original, shop);
    return _firstNameController.text.trim() != (original.fName ?? '') ||
        _lastNameController.text.trim() != (original.lName ?? '') ||
        _normalizePhone(_phoneController.text) !=
            _normalizePhone(original.phone ?? '') ||
        _gstController.text.trim() != (original.gst ?? '') ||
        typeController.text.trim() != (original.type ?? 'service') ||
        shopAddressController.text.trim() != effectiveAddress ||
        cityController.text.trim() != (original.city ?? '') ||
        areaController.text.trim() != (original.area ?? '') ||
        zipCodeController.text.trim() != (original.zipCode ?? '') ||
        stateController.text.trim() != (original.state ?? '') ||
        _shopNameController.text.trim() != (shop.shopModel?.name ?? '') ||
        profileFile != null ||
        shopLogoFile != null ||
        shopBannerFile != null ||
        secondaryBannerFile != null ||
        aadharFile != null ||
        aadharBackFile != null ||
        panCardFile != null ||
        _passwordController.text.isNotEmpty ||
        _confirmPasswordController.text.isNotEmpty;
  }

  bool _hasShopChanges(SellerModel original, ShopProvider shop) {
    final effectiveAddress = _effectiveAddress(original, shop);
    return _shopNameController.text.trim() != (shop.shopModel?.name ?? '') ||
        shopAddressController.text.trim() != effectiveAddress ||
        _normalizePhone(_phoneController.text) !=
            _normalizePhone(shop.shopModel?.contact ?? original.phone ?? '') ||
        shopLogoFile != null ||
        shopBannerFile != null ||
        secondaryBannerFile != null;
  }

  Future<void> _updateUserAccount() async {
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = profileProvider.userInfoModel;
    if (user == null) {
      showCustomSnackBar(
          getTranslated('no_data_found', context) ?? 'Profile not loaded',
          context);
      return;
    }

    final token = authProvider.getUserToken();
    if (token.isEmpty) {
      showCustomSnackBar(
          getTranslated('session_expired', context) ??
              'Session expired. Please login again.',
          context);
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phoneNumber = _normalizePhone(_phoneController.text.trim());
    final password0 = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final shopName = _shopNameController.text.trim();
    final gst = _gstController.text.trim();

    if (!_hasChanges(user, shopProvider)) {
      showCustomSnackBar(
          getTranslated('change_something_to_update', context), context);
      return;
    }
    if (firstName.isEmpty) {
      showCustomSnackBar(getTranslated('enter_first_name', context), context);
      return;
    }
    if (lastName.isEmpty) {
      showCustomSnackBar(getTranslated('enter_last_name', context), context);
      return;
    }
    if (phoneNumber.isEmpty) {
      showCustomSnackBar(getTranslated('enter_phone_number', context), context);
      return;
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
      showCustomSnackBar(
          getTranslated('enter_valid_10_digit_mobile_number', context), context);
      return;
    }
    if (shopName.isEmpty) {
      showCustomSnackBar(getTranslated('shop_name_is_required', context), context);
      return;
    }
    if (gst.length > 15) {
      showCustomSnackBar('GST number must not exceed 15 characters', context);
      return;
    }
    if (shopAddressController.text.trim().isEmpty) {
      showCustomSnackBar(getTranslated('enter_address', context), context);
      return;
    }
    if (password0.isNotEmpty && password0.length < 8) {
      showCustomSnackBar(
          getTranslated('password_be_at_least', context), context);
      return;
    }
    if (password0.isNotEmpty && password0 != confirmPassword) {
      showCustomSnackBar(
          getTranslated('password_did_not_match', context), context);
      return;
    }

    final updateUserInfoModel = SellerModel.fromJson(user.toJson());
    updateUserInfoModel.fName = firstName;
    updateUserInfoModel.lName = lastName;
    updateUserInfoModel.phone = phoneNumber;
    updateUserInfoModel.type = typeController.text.trim();
    updateUserInfoModel.address = shopAddressController.text.trim();
    updateUserInfoModel.city = cityController.text.trim();
    updateUserInfoModel.state = stateController.text.trim();
    updateUserInfoModel.area = areaController.text.trim();
    updateUserInfoModel.zipCode = zipCodeController.text.trim();
    updateUserInfoModel.gst = gst;
    updateUserInfoModel.latitude = lat;
    updateUserInfoModel.longitude = long;

    final bank = Provider.of<BankInfoProvider>(context, listen: false).bankInfo;
    final sellerBody = SellerBody(
      sMethod: '_put',
      fName: firstName,
      lName: lastName,
      image: updateUserInfoModel.image,
      bankName: bank?.bankName,
      branch: bank?.branch,
      holderName: bank?.holderName,
      accountNo: bank?.accountNo,
      type: typeController.text.trim(),
    );

    final response = await profileProvider.updateUserInfo(
      updateUserInfoModel,
      sellerBody,
      profileFile,
      token,
      password0,
      shopName: shopName,
      latitude: lat,
      longitude: long,
      shopLogo: shopLogoFile,
      shopBanner: shopBannerFile,
      secondaryBanner: secondaryBannerFile,
      aadhar: aadharFile,
      aadharBack: aadharBackFile,
      panCard: panCardFile,
    );

    if (!mounted) return;
    if (response.isSuccess) {
      ResponseModel? shopUpdateResponse;
      if (_hasShopChanges(user, shopProvider)) {
        shopUpdateResponse = await shopProvider.updateShopFromProfile(
          shopName: shopName,
          address: shopAddressController.text.trim(),
          contact: phoneNumber,
          shopLogo: shopLogoFile,
          shopBanner: shopBannerFile,
          secondaryBanner: secondaryBannerFile,
        );
      }
      await profileProvider.getSellerInfo();
      await shopProvider.getShopInfo();
      if (profileProvider.userId != null) {
        await profileProvider.getUserKYC(
            context, profileProvider.userId.toString());
      }
      _refreshImageCache(profileProvider.userInfoModel?.updatedAt);
      _applyProfileData(profileProvider, shopProvider);
      setState(() {
        profileFile = null;
        shopLogoFile = null;
        shopBannerFile = null;
        secondaryBannerFile = null;
        aadharFile = null;
        aadharBackFile = null;
        panCardFile = null;
        _passwordController.clear();
        _confirmPasswordController.clear();
      });
      if (shopUpdateResponse != null &&
          !shopUpdateResponse.isSuccess &&
          shopUpdateResponse.message != null) {
        showCustomSnackBar(shopUpdateResponse.message!, context);
      }
      showCustomSnackBar(
          getTranslated('updated_successfully', context)!, context,
          isError: false);
    } else {
      showCustomSnackBar(response.message ?? 'Update failed', context);
    }
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: Dimensions.space12,
        top: Dimensions.space12,
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusPill),
            ),
          ),
          const SizedBox(width: Dimensions.space8),
          Expanded(
            child: Text(label,
                style: ubuntuTitle.copyWith(
                    fontSize: 15, color: ColorResources.textPrimary(context))),
          ),
        ],
      ),
    );
  }

  Widget _imagePickerBox({
    required String label,
    required String ratio,
    required VoidCallback onTap,
    Widget? child,
  }) {
    final bool isBanner = ratio == '3:1';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: robotoMedium.copyWith(
                      color: ColorResources.textPrimary(context))),
            ),
            Text('Ratio $ratio',
                style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context))),
          ],
        ),
        const SizedBox(height: Dimensions.space8),
        Align(
          alignment: Alignment.centerLeft,
          child: DottedBorder(
            dashPattern: const [8, 4],
            color: Theme.of(context).hintColor.withOpacity(.6),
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
                    width: isBanner ? double.infinity : 130,
                    child: AspectRatio(
                      aspectRatio: isBanner ? 3 : 1,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          child ??
                              Center(
                                child: Icon(Icons.add_a_photo_outlined,
                                    color: Theme.of(context).primaryColor),
                              ),
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit_rounded,
                                  size: 13, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressField() {
    final OutlineInputBorder outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      borderSide: BorderSide(color: ColorResources.border(context)),
    );
    return TextFormField(
      readOnly: true,
      onTap: _openMapPicker,
      controller: shopAddressController,
      minLines: 1,
      maxLines: 3,
      style: robotoRegular.copyWith(
          fontSize: 15, color: ColorResources.textPrimary(context)),
      decoration: InputDecoration(
        hintText: 'Shop Address',
        filled: true,
        fillColor: Theme.of(context).highlightColor,
        prefixIcon: Icon(Icons.location_on_outlined,
            color: Theme.of(context).primaryColor, size: 20),
        suffixIcon: Icon(Icons.map_outlined,
            color: ColorResources.textSecondary(context), size: 20),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide:
              BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        hintStyle:
            robotoRegular.copyWith(color: Theme.of(context).hintColor),
      ),
    );
  }

  Future<void> _openMapPicker() async {
    FocusScope.of(context).unfocus();
    final result = await LocationPickerScreen.open(
      context,
      latitude: double.tryParse(lat ?? ''),
      longitude: double.tryParse(long ?? ''),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.state.isNotEmpty) stateController.text = result.state;
      if (result.city.isNotEmpty) cityController.text = result.city;
      if (result.area.isNotEmpty) areaController.text = result.area;
      if (result.zipCode.isNotEmpty) zipCodeController.text = result.zipCode;
      shopAddressController.text = result.address;
      lat = result.latitude.toString();
      long = result.longitude.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final imageBase =
        Provider.of<SplashProvider>(context, listen: false).baseUrls;

    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
        isBackButtonExist: true,
        title: getTranslated('edit_profile', context),
      ),
      resizeToAvoidBottomInset: true,
      body: _pageLoading
          ? const AppLoading()
          : Consumer2<ProfileProvider, ShopProvider>(
              builder: (context, profile, shop, _) {
                if (profile.userInfoModel == null) {
                  return NoDataScreen(
                    message: getTranslated('no_data_found', context) ??
                        'No profile data',
                    icon: Icons.person_off_outlined,
                  );
                }

                final user = profile.userInfoModel!;
                final profileImageUrl =
                    _profileImageUrl(user, imageBase?.sellerImageUrl);
                final shopLogoUrl =
                    _shopLogoUrl(user, shop, imageBase?.shopImageUrl);
                final shopBannerUrl =
                    _shopBannerUrl(user, shop, imageBase?.shopImageUrl);
                final secondaryBannerUrl =
                    _shopSecondaryBannerUrl(user, shop, imageBase?.shopImageUrl);
                final aadharImageUrl =
                    _kycImageUrl(_existingAadharUrl, imageBase?.sellerImageUrl);
                final aadharBackImageUrl = _kycImageUrl(
                    _existingAadharBackUrl, imageBase?.sellerImageUrl);
                final panImageUrl =
                    _kycImageUrl(_existingPanUrl, imageBase?.sellerImageUrl);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(Dimensions.space16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Seller Information'),
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: ColorResources.surface(context),
                                    width: 3),
                                boxShadow: ThemeShadow.raised(context),
                              ),
                              child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: profileFile != null
                                  ? Image.file(profileFile!,
                                      width: 100, height: 100, fit: BoxFit.cover)
                                  : profileImageUrl != null
                                      ? CustomImage(
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          image: profileImageUrl,
                                        )
                                      : Image.asset(Images.cameraPlaceholder,
                                          width: 100, height: 100, scale: 3),
                            ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () => _pickImage('profile'),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: ColorResources.surface(context),
                                        width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt_outlined,
                                      color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        textInputType: TextInputType.name,
                        focusNode: _fNameFocus,
                        nextNode: _lNameFocus,
                        hintText: getTranslated('first_name', context),
                        controller: _firstNameController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        textInputType: TextInputType.name,
                        focusNode: _lNameFocus,
                        nextNode: _phoneFocus,
                        hintText: getTranslated('last_name', context),
                        controller: _lastNameController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        idDate: true,
                        hintText: getTranslated('email', context),
                        controller: _emailController,
                        border: true,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        textInputType: TextInputType.phone,
                        focusNode: _phoneFocus,
                        nextNode: _passwordFocus,
                        hintText: getTranslated('phone', context),
                        controller: _phoneController,
                        isPhoneNumber: true,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        hintText: getTranslated('password', context),
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        isPassword: true,
                        nextNode: _confirmPasswordFocus,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        hintText: getTranslated('confirm_password', context),
                        isPassword: true,
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),
                      _sectionLabel('Shop Information'),
                      CustomTextField(
                        border: true,
                        hintText: getTranslated('shop_name', context),
                        focusNode: _shopNameFocus,
                        nextNode: _gstFocus,
                        textInputType: TextInputType.name,
                        controller: _shopNameController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      CustomTextField(
                        border: true,
                        maxSize: 15,
                        hintText: 'GST Number',
                        focusNode: _gstFocus,
                        textInputType: TextInputType.text,
                        controller: _gstController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _buildAddressField(),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      CustomTextField(
                        border: true,
                        hintText: 'City',
                        controller: cityController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      CustomTextField(
                        border: true,
                        hintText: 'State',
                        controller: stateController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      CustomTextField(
                        border: true,
                        hintText: 'Area',
                        controller: areaController,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      CustomTextField(
                        border: true,
                        hintText: 'Pincode',
                        controller: zipCodeController,
                        textInputType: TextInputType.number,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _sectionLabel('Shop Images'),
                      _imagePickerBox(
                        label: getTranslated('business_or_shop_logo', context) ??
                            'Shop Logo',
                        ratio: '1:1',
                        onTap: () => _pickImage('shopLogo'),
                        child: shopLogoFile != null
                            ? Image.file(shopLogoFile!,
                                fit: BoxFit.cover, width: 130, height: 130)
                            : shopLogoUrl != null
                                ? CustomImage(
                                    image: shopLogoUrl,
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  )
                                : Image.asset(Images.cameraPlaceholder,
                                    scale: 3),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _imagePickerBox(
                        label: 'Shop Banner',
                        ratio: '3:1',
                        onTap: () => _pickImage('shopBanner'),
                        child: shopBannerFile != null
                            ? Image.file(File(shopBannerFile!.path),
                                fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                            : shopBannerUrl != null
                                ? CustomImage(
                                    image: shopBannerUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                : null,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _imagePickerBox(
                        label: 'Secondary Banner',
                        ratio: '3:1',
                        onTap: () => _pickImage('secondaryBanner'),
                        child: secondaryBannerFile != null
                            ? Image.file(File(secondaryBannerFile!.path),
                                fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                            : secondaryBannerUrl != null
                                ? CustomImage(
                                    image: secondaryBannerUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                : null,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),
                      _sectionLabel('KYC Documents'),
                      _imagePickerBox(
                        label: 'Aadhar Front',
                        ratio: '1:1',
                        onTap: () => _pickImage('aadhar'),
                        child: aadharFile != null
                            ? Image.file(aadharFile!,
                                fit: BoxFit.cover, width: 130, height: 130)
                            : aadharImageUrl != null
                                ? CustomImage(
                                    key: ValueKey(aadharImageUrl),
                                    image: aadharImageUrl,
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  )
                                : Image.asset(Images.cameraPlaceholder,
                                    scale: 3),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _imagePickerBox(
                        label: 'Aadhar Back',
                        ratio: '1:1',
                        onTap: () => _pickImage('aadharBack'),
                        child: aadharBackFile != null
                            ? Image.file(aadharBackFile!,
                                fit: BoxFit.cover, width: 130, height: 130)
                            : aadharBackImageUrl != null
                                ? CustomImage(
                                    key: ValueKey(aadharBackImageUrl),
                                    image: aadharBackImageUrl,
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  )
                                : Image.asset(Images.cameraPlaceholder,
                                    scale: 3),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _imagePickerBox(
                        label: 'Pan Card',
                        ratio: '1:1',
                        onTap: () => _pickImage('panCard'),
                        child: panCardFile != null
                            ? Image.file(panCardFile!,
                                fit: BoxFit.cover, width: 130, height: 130)
                            : panImageUrl != null
                                ? CustomImage(
                                    key: ValueKey(panImageUrl),
                                    image: panImageUrl,
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  )
                                : Image.asset(Images.cameraPlaceholder,
                                    scale: 3),
                      ),
                      const SizedBox(height: Dimensions.space32),
                    ],
                  ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Consumer<ProfileProvider>(
        builder: (context, profile, _) {
          return SafeArea(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.space16,
                vertical: Dimensions.space12,
              ),
              decoration: BoxDecoration(
                color: ColorResources.surface(context),
                border: Border(
                    top: BorderSide(color: ColorResources.border(context))),
              ),
              child: profile.isLoading
                  ? CustomButton(btnTxt: '', isLoading: true, onTap: () {})
                  : SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        backgroundColor: Theme.of(context).primaryColor,
                        icon: Icons.check_rounded,
                        onTap: () => _updateUserAccount(),
                        btnTxt: getTranslated('update_profile', context),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Future<void> getUserCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever) return;
      }
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      if (mounted) {
        setState(() {
          lat ??= position.latitude.toString();
          long ??= position.longitude.toString();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _shopNameController.dispose();
    _gstController.dispose();
    _emailController.dispose();
    shopAddressController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    stateController.dispose();
    areaController.dispose();
    typeController.dispose();
    _fNameFocus.dispose();
    _lNameFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _shopNameFocus.dispose();
    _gstFocus.dispose();
    super.dispose();
  }
}
