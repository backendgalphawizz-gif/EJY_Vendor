import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/manage_service_model.dart';
import 'package:sixvalley_vendor_app/helper/image_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';

import 'package:sixvalley_vendor_app/view/screens/Service/ServiceCategoryModel.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_form_widgets.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/utility_hlepar.dart';
import 'package:http/http.dart' as http;

class EditServicePage extends StatefulWidget {
  final ManageServiceModel manageServiceModel;
  EditServicePage({Key? key, required this.manageServiceModel
      // this.profileResponse
      })
      : super(key: key);

  // final GetProfileResponse? profileResponse;

  @override
  State<EditServicePage> createState() => _EditServicePageState();
}

class _EditServicePageState extends State<EditServicePage> {
  TextEditingController serviceName = new TextEditingController();
  TextEditingController serviceDescription = new TextEditingController();
  TextEditingController unitPrice = new TextEditingController();
  TextEditingController tax = TextEditingController();
  TextEditingController videoLinkTextField = new TextEditingController();
  TextEditingController shippingCostTextField = new TextEditingController();
  TextEditingController selectedTexModel =
      new TextEditingController(text: "include");
  TextEditingController discountType = new TextEditingController(text: "flat");
  TextEditingController discountValue = new TextEditingController();
  TextEditingController categoryIdValue = new TextEditingController();
  TextEditingController thumbnailValue = new TextEditingController();

  GlobalKey<FormState> _formKey = GlobalKey();

  bool buttonLogin = false;
  String? selectedCategory;
  String? selectedCategoryID;
  List<XFile>? imagePathList = [];
  XFile? thumnailImage;
  List<String> existingImageUrls = [];
  String? existingThumbnailUrl;
  bool isLoading = false;
  late Future<List<ServiceCategoryModel>?> _categoryFuture;

  @override
  void initState() {
    super.initState();
    _applyServiceData();
    _categoryFuture = getServiceCategory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveExistingMediaUrls();
      _loadCategorySelection();
    });
  }

  void _applyServiceData() {
    final service = widget.manageServiceModel;
    serviceName.text = service.name ?? '';
    serviceDescription.text = service.plainDetails;
    unitPrice.text =
        service.unitPrice != null ? service.unitPrice.toString() : '';
    discountValue.text =
        service.discount != null ? service.discount.toString() : '0';
    discountType.text = service.discountType ?? 'flat';
    tax.text = service.tax != null ? service.tax.toString() : '';
    videoLinkTextField.text = service.videoUrl?.toString() ?? '';
    if (videoLinkTextField.text == 'null') videoLinkTextField.text = '';
    shippingCostTextField.text =
        service.shippingCost != null ? service.shippingCost.toString() : '';
    thumbnailValue.text = service.thumbnailPath ?? '';
    categoryIdValue.text = service.categoryId ?? '';
    final taxModelRaw = (service.taxModel ?? 'include').toString().toLowerCase();
    selectedTexModel.text = taxModelRaw == 'exclude' ? 'exclude' : 'include';
    if (tax.text.isEmpty) tax.text = '0';
  }

  String? _resolveMediaUrl(String? path) {
    if (path == null || path.isEmpty || path == 'null') return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = Provider.of<SplashProvider>(context, listen: false)
        .baseUrls
        ?.productImageUrl;
    if (base == null || base.isEmpty) return path;
    final cleanBase =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$cleanBase/$cleanPath';
  }

  void _resolveExistingMediaUrls() {
    final service = widget.manageServiceModel;
    existingThumbnailUrl = _resolveMediaUrl(service.thumbnailPath);
    existingImageUrls = service.serviceImagePaths
        .map(_resolveMediaUrl)
        .whereType<String>()
        .toList();
    setState(() {});
  }

  Future<void> _loadCategorySelection() async {
    final categories = await _categoryFuture;
    if (!mounted || categories == null) return;
    for (final category in categories) {
      if (category.id.toString() == categoryIdValue.text) {
        setState(() => selectedCategory = category.name);
        break;
      }
    }
  }

  Widget _buildNetworkThumb(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CustomImage(
        image: url,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        placeholder: Images.placeholderImage,
      ),
    );
  }

  Widget _buildThumbnailPreview() {
    if (thumnailImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(thumnailImage!.path),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
      );
    }
    if (existingThumbnailUrl != null) {
      return _buildNetworkThumb(existingThumbnailUrl!);
    }
    return Text(
      getTranslated('upload_thumbnail', context) ?? 'Tap to upload thumbnail',
      style: robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall,
        color: ColorResources.textSecondary(context),
      ),
    );
  }

  Widget _buildServiceImagesPreview() {
    final hasNew = imagePathList != null && imagePathList!.isNotEmpty;
    final hasExisting = existingImageUrls.isNotEmpty;
    if (!hasNew && !hasExisting) {
      return Text(
        getTranslated('upload_image', context) ?? 'Tap to upload service images',
        style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: ColorResources.textSecondary(context),
        ),
      );
    }

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...existingImageUrls.map(
            (url) => Padding(
              padding: const EdgeInsets.all(4),
              child: _buildNetworkThumb(url),
            ),
          ),
          if (hasNew)
            ...imagePathList!.map(
              (file) => Padding(
                padding: const EdgeInsets.all(4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(file.path),
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickThumbnail() async {
    final picked = await ImagePickerHelper.pickImageWithSourceSheet(
      context,
      imageQuality: 50,
      maxHeight: 800,
      maxWidth: 800,
    );
    if (picked != null) {
      setState(() => thumnailImage = picked);
    }
  }

  Future<void> _pickServiceImages() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: ColorResources.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_outlined,
                    color: Theme.of(context).primaryColor),
                title: Text(getTranslated('camera', context) ?? 'Camera'),
                onTap: () =>
                    Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined,
                    color: Theme.of(context).primaryColor),
                title: Text(getTranslated('gallery', context) ?? 'Gallery'),
                onTap: () =>
                    Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    try {
      if (source == ImageSource.camera) {
        final image = await ImagePickerHelper.pickFromCamera(imageQuality: 50);
        if (image != null) {
          setState(() {
            imagePathList ??= [];
            imagePathList!.add(image);
          });
        }
      } else {
        // System photo picker — no READ_MEDIA_* permission.
        final images =
            await ImagePickerHelper.pickMultipleFromGallery(imageQuality: 50);
        if (images.isNotEmpty) {
          setState(() {
            imagePathList = List<XFile>.from(images);
          });
        }
      }
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
      UtilityHlepar.getToast('Failed to pick image');
    }
  }

  @override
  void dispose() {
    serviceName.dispose();
    serviceDescription.dispose();
    unitPrice.dispose();
    tax.dispose();
    videoLinkTextField.dispose();
    shippingCostTextField.dispose();
    selectedTexModel.dispose();
    discountType.dispose();
    discountValue.dispose();
    categoryIdValue.dispose();
    thumbnailValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
        title: 'Edit Service',
        isBackButtonExist: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidthPadding(context),
            vertical: Dimensions.space8,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: secondSign(context),
            ),
          ),
        ),
      ),
    );
  }

  double screenWidthPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < 360 ? Dimensions.paddingSizeSmall : Dimensions.paddingSize;
  }

  Widget secondSign(BuildContext context) {
    final taxModelValue = selectedTexModel.text.trim().isEmpty
        ? 'include'
        : selectedTexModel.text.trim();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Dimensions.paddingSizeSmall),
          ServiceTextField(
            label: 'Service Name',
            controller: serviceName,
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Service Description',
            controller: serviceDescription,
            maxLines: 5,
            hintText: 'Describe your service',
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Unit Price',
            controller: unitPrice,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: 'Enter price',
            inputFormatters: ServiceFieldValidators.amountFormatters(),
            validator: ServiceFieldValidators.price,
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Discount',
            controller: discountValue,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: 'Enter discount',
            inputFormatters: ServiceFieldValidators.amountFormatters(),
            validator: (value) => ServiceFieldValidators.discount(
              value,
              priceText: unitPrice.text,
              discountType: discountType.text,
            ),
          ),
          const ServiceFormGap(),
          ServiceDropdownField(
            label: 'Discount Type',
            value: discountType.text,
            items: const ['flat', 'percent'],
            onChanged: (value) {
              setState(() => discountType.text = value ?? 'flat');
              if (discountValue.text.isNotEmpty) {
                _formKey.currentState?.validate();
              }
            },
          ),
          const ServiceFormGap(),
          ServiceDropdownField(
            label: 'Tax Model',
            value: taxModelValue,
            items: const ['include', 'exclude'],
            onChanged: (value) {
              setState(() {
                selectedTexModel.text = value ?? 'include';
              });
            },
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Tax (%)',
            controller: tax,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: 'Enter tax percentage',
            inputFormatters:
                ServiceFieldValidators.amountFormatters(maxIntegerDigits: 3),
            validator: ServiceFieldValidators.taxPercent,
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Youtube Video Link',
            controller: videoLinkTextField,
            hintText: 'Paste video URL (optional)',
          ),
          const ServiceFormGap(),
          _buildCategoryDropdown(),
          const ServiceFormGap(),
          ServiceImageUploadCard(
            label: 'Thumbnail Image',
            onTap: _pickThumbnail,
            preview: _buildThumbnailPreview(),
          ),
          const ServiceFormGap(),
          ServiceImageUploadCard(
            label: 'Service Images',
            onTap: _pickServiceImages,
            preview: _buildServiceImagesPreview(),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeExtraSmall,
            ),
            child: isLoading
                ? CustomButton(btnTxt: '', isLoading: true, onTap: () {})
                : CustomButton(
                      btnTxt: 'Update',
                      icon: Icons.check_rounded,
                      onTap: () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          UtilityHlepar.getToast(
                              'Please correct the highlighted fields');
                          return;
                        }
                        final hasImages =
                            (imagePathList != null &&
                                imagePathList!.isNotEmpty) ||
                            existingImageUrls.isNotEmpty;

                        if (serviceName.text != '' &&
                            serviceDescription.text != '' &&
                            unitPrice.text != '' &&
                            discountValue.text != '' &&
                            categoryIdValue.text != '' &&
                            hasImages) {
                          Map<String, String> param = {
                            'service_id':
                                widget.manageServiceModel.id.toString(),
                            'name': serviceName.text.toString(),
                            'description': serviceDescription.text,
                            'unit_price': unitPrice.text,
                            'discount': discountValue.text,
                            'discount_type': discountType.text,
                            'tax': tax.text.trim().isEmpty ? '0' : tax.text.trim(),
                            'tax_model': selectedTexModel.text.trim().isEmpty
                                ? 'include'
                                : selectedTexModel.text.trim(),
                            'category_id': categoryIdValue.text,
                            'lang': 'en',
                            'video_url': videoLinkTextField.text,
                            'shipping_cost':
                                shippingCostTextField.text.trim().isEmpty
                                    ? '0'
                                    : shippingCostTextField.text.trim(),
                            '_method': 'put',
                          };

                          await updateServices(param, context: context);
                        } else {
                          UtilityHlepar.getToast('Please enter all the value');
                        }
                      },
                    ),
          ),
          const SizedBox(height: Dimensions.space12),
          Container(
            padding: const EdgeInsets.all(Dimensions.space12),
            decoration: BoxDecoration(
              color: ColorResources.primaryTint(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: Theme.of(context).primaryColor),
                const SizedBox(width: Dimensions.space8),
                Expanded(
                  child: Text(
                    'Note: Please add time availability to start booking on your service',
                    style: robotoRegular.copyWith(
                      color: ColorResources.textPrimary(context),
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return FutureBuilder<List<ServiceCategoryModel>?>(
      future: _categoryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ServiceFormLabel(
                label: 'Select Category',
              ),
              Container(
                height: 50,
                alignment: Alignment.center,
                decoration: _placeholderDecoration(context),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ServiceFormLabel(
                label: 'Select Category',
              ),
              Container(
                height: 50,
                alignment: Alignment.center,
                decoration: _placeholderDecoration(context),
                child: const Icon(Icons.error_outline,
                    color: ColorResources.danger),
              ),
            ],
          );
        }

        final serviceList = snapshot.data!;
        return ServiceDropdownField(
          label: 'Select Category',
          value: selectedCategory,
          items: serviceList.map((e) => e.name ?? '').where((n) => n.isNotEmpty).toList(),
          hintText: 'Choose category',
          onChanged: (value) {
            for (final category in serviceList) {
              if (category.name == value) {
                categoryIdValue.text = category.id.toString();
                break;
              }
            }
            setState(() => selectedCategory = value);
          },
        );
      },
    );
  }

  BoxDecoration _placeholderDecoration(BuildContext context) {
    return BoxDecoration(
      color: ColorResources.surface(context),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      border: Border.all(color: ColorResources.border(context)),
    );
  }

  List<ServiceCategoryModel>? serviceModelList;

  Future<List<ServiceCategoryModel>?> getServiceCategory() async {
    try {
      // Retrieve token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Make GET request
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v3/seller/services/service-category'),
        headers: {'Authorization': 'Bearer $token'},
      );

      // Check for successful response
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List; // Parse JSON
        List<ServiceCategoryModel> list = jsonData
            .map((item) => ServiceCategoryModel.fromJson(item))
            .toList();

        for (var i = 0; i < list.length; i++) {
          if (list[i].id.toString() == categoryIdValue.text) {
            selectedCategory = list[i].name;
          }
        }
        return list;
      } else {
        print('Error: ${response.statusCode} - ${response.reasonPhrase}');
        return null;
      }
    } catch (e) {
      print('Exception occurred: $e');
      return null;
    }
  }

  Future<bool> updateServices(
    Map<String, String> param, {
    required BuildContext context,
  }) async {
    setState(() {
      isLoading = true;
    });

    try {
      print("ADD SERVICE PARAM: $param");

      // Retrieve the token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString(AppConstants.token) ?? "";

      // Create the request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/update/${widget.manageServiceModel.id}',
        ),
      );

      request.fields.addAll(param);
      request.headers['Authorization'] = 'Bearer $token';

      // Add image files if available
      if (imagePathList != null && imagePathList!.isNotEmpty) {
        for (var file in imagePathList!) {
          // Convert file to bytes and attach it as a MultipartFile
          var multipartFile = await http.MultipartFile.fromPath(
            'images[]', // Key for the array
            file.path,
          );
          request.files.add(multipartFile);
        }
      }

      if (thumnailImage != null) {
        var multipartFile = await http.MultipartFile.fromPath(
          'thumbnail', // Key for the array
          thumnailImage!.path,
        );
        request.files.add(multipartFile);
      }
      // Log request details
      print("Request Files: ${request.files}");
      print("Request Fields: ${request.fields}");

      // Send the request
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseBody);

        print("Service updated successfully: $jsonResponse");
        UtilityHlepar.getToast('Service updated successfully');

        setState(() {
          isLoading = false;
        });
        if (context.mounted) {
          Navigator.pop(context, true);
        }
        return true;
      } else {
        print("Failed to update service. Status Code: ${response.statusCode}");
        setState(() {
          isLoading = false;
        });
        return false;
      }
    } catch (e, stackTrace) {
      print("Exception occurred: $e");
      print("Stack trace: $stackTrace");
      UtilityHlepar.getToast('An error occurred. Please try again.');

      setState(() {
        isLoading = false;
      });
      return false;
    }
  }
}
