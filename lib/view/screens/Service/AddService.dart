import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/helper/image_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/ServiceCategoryModel.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_form_widgets.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/utility_hlepar.dart';
import 'package:http/http.dart' as http;

class AddServices extends StatefulWidget {
  const AddServices({
    Key? key,
    // this.profileResponse
  }) : super(key: key);

  // final GetProfileResponse? profileResponse;

  @override
  State<AddServices> createState() => _AddServicesState();
}

class _AddServicesState extends State<AddServices> {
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

  List<XFile>? imagePathList = [];

  XFile? thumnailImage;
  bool isLoading = false;
  bool _submitAttempted = false;

  String? get _categoryError => _submitAttempted && categoryIdValue.text.isEmpty
      ? 'Please select category'
      : null;

  String? get _thumbnailError => _submitAttempted && thumnailImage == null
      ? 'Please upload thumbnail image'
      : null;

  String? get _serviceImagesError =>
      _submitAttempted && (imagePathList == null || imagePathList!.isEmpty)
          ? 'Please upload at least one service image'
          : null;
  late Future<List<ServiceCategoryModel>?> _categoryFuture;
  @override
  void initState() {
    super.initState();
    tax.text = '0';
    _categoryFuture = getServiceCategory();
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
        title: 'Add Services',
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
            isRequired: true,
            validator: ServiceFieldValidators.requiredText(
                'Please enter service name'),
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Service Description',
            controller: serviceDescription,
            maxLines: 5,
            hintText: 'Describe your service',
            isRequired: true,
            validator: ServiceFieldValidators.requiredText(
                'Please enter service description'),
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Unit Price',
            isRequired: true,
            controller: unitPrice,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: 'Enter price',
            inputFormatters: ServiceFieldValidators.amountFormatters(),
            validator: ServiceFieldValidators.price,
          ),
          const ServiceFormGap(),
          ServiceTextField(
            label: 'Discount',
            isRequired: true,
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
            isRequired: true,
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
            isRequired: true,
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
            isRequired: true,
            errorText: _thumbnailError,
            onTap: _pickThumbnail,
            preview: _buildThumbnailPreview(),
          ),
          const ServiceFormGap(),
          ServiceImageUploadCard(
            label: 'Service Images',
            isRequired: true,
            errorText: _serviceImagesError,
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
                      btnTxt: 'Submit',
                      icon: Icons.check_rounded,
                      onTap: () async {
                        setState(() => _submitAttempted = true);
                        final isFormValid =
                            _formKey.currentState?.validate() ?? false;
                        if (!isFormValid ||
                            _categoryError != null ||
                            _thumbnailError != null ||
                            _serviceImagesError != null) {
                          UtilityHlepar.getToast(
                              'Please correct the highlighted fields');
                          return;
                        }
                        if (serviceName.text != '' &&
                            serviceDescription.text != '' &&
                            unitPrice.text != '' &&
                            discountValue.text != '' &&
                            categoryIdValue.text != '' &&
                            thumnailImage != null &&
                            imagePathList!.isNotEmpty) {
                          Map<String, String> param = {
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
                            'shipping_cost': shippingCostTextField.text.trim().isEmpty
                                ? '0'
                                : shippingCostTextField.text.trim(),
                          };

                          await addServices(param, context: context);
                        } else if (thumnailImage == null) {
                          UtilityHlepar.getToast(
                              'Please upload thumbnail image');
                        } else if (imagePathList == null ||
                            imagePathList!.isEmpty) {
                          UtilityHlepar.getToast(
                              'Please upload service images');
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
                isRequired: true,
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
                isRequired: true,
              ),
              Container(
                height: 50,
                alignment: Alignment.center,
                decoration: _placeholderDecoration(context),
                child: const Icon(Icons.error_outline,
                    color: ColorResources.danger),
              ),
              ServiceFieldError(
                errorText: _categoryError ?? 'Failed to load categories',
              ),
            ],
          );
        }

        final serviceList = snapshot.data!;
        return ServiceDropdownField(
          label: 'Select Category',
          isRequired: true,
          errorText: _categoryError,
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
        return jsonData
            .map((item) => ServiceCategoryModel.fromJson(item))
            .toList();
      } else {
        print('Error: ${response.statusCode} - ${response.reasonPhrase}');
        return null;
      }
    } catch (e) {
      print('Exception occurred: $e');
      return null;
    }
  }

  Future<bool> addServices(
    Map<String, String> param, {
    required BuildContext context,
  }) async {
    setState(() {
      isLoading = true;
    });
    try {
      print("ADD SERVICE PARAM: $param");

      // Create the request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/api/v3/seller/services/add'),
      );
      request.fields.addAll(param);

      // Retrieve the token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Add authorization header
      request.headers.addAll({'Authorization': 'Bearer $token'});

      // // Add image files if present
      // if (imagePathList != null) {
      //   for (var file in imagePathList!) {
      //     Uint8List fileBytes = await file.readAsBytes();
      //     var multipartFile = http.MultipartFile(
      //       'images',
      //       file.readAsBytes().asStream(),
      //       fileBytes.length,
      //       filename: basename(file.path),
      //     );
      //     request.files.add(multipartFile);
      //   }
      // }

      // Add images to the request under the key 'images'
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

//       request.files.add(await http.MultipartFile.fromPath('images[]', '/C:/Users/windows 11/Downloads/Skype_Picture_2024_11_22T11_59_03_976Z.jpeg'));
// request.files.add(await http.MultipartFile.fromPath('thumbnail', '/C:/Users/windows 11/Downloads/Group 50932 1.png'));

      // Log request details for debugging
      print("Request Files: ${request.files}");
      print("Request Fields: ${request.fields}");

      // Send the request
      http.StreamedResponse response = await request.send();

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        print("Service added successfully.");
        UtilityHlepar.getToast('Service added successfully');

        setState(() {
          isLoading = false;
        });
        if (context.mounted) {
          Navigator.pop(context, true);
        }

        return true;
      } else {
        setState(() {
          isLoading = false;
        });
        print(
            "Failed to add service. Status Code: ${response.statusCode} Body: $responseBody");
        if (response.statusCode == 413) {
          UtilityHlepar.getToast(
              'Images are too large. Please use smaller photos and try again.');
        } else {
          UtilityHlepar.getToast('Failed to add service. Please try again.');
        }
        return false;
      }
    } catch (e) {
      print("Exception occurred: $e");
      setState(() {
        isLoading = false;
      });
      return false;
    }
  }

  Widget _buildThumbnailPreview() {
    if (thumnailImage == null) {
      return Text(
        getTranslated('upload_thumbnail', context) ?? 'Tap to upload thumbnail',
        style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: ColorResources.textSecondary(context),
        ),
      );
    }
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

  Widget _buildServiceImagesPreview() {
    if (imagePathList == null || imagePathList!.isEmpty) {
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
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: imagePathList!
            .map(
              (file) => Padding(
                padding: const EdgeInsets.only(right: 6),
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
            )
            .toList(),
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
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined,
                    color: Theme.of(context).primaryColor),
                title: Text(getTranslated('gallery', context) ?? 'Gallery'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    try {
      if (source == ImageSource.camera) {
        final image = await ImagePickerHelper.pickFromCamera(
          imageQuality: 50,
          maxWidth: 1200,
          maxHeight: 1200,
        );
        if (image != null) {
          setState(() {
            imagePathList ??= [];
            imagePathList!.add(image);
          });
        }
      } else {
        // System photo picker — no READ_MEDIA_* permission.
        final images = await ImagePickerHelper.pickMultipleFromGallery(
          imageQuality: 50,
        );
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
}
