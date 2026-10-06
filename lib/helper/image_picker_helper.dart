import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

/// Uses the Android system photo picker (via [ImagePicker]) for gallery access.
/// Do not request READ_MEDIA_IMAGES / READ_MEDIA_VIDEO — Google Play policy.
class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickImageWithSourceSheet(
    BuildContext context, {
    int imageQuality = 50,
    double? maxHeight,
    double? maxWidth,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.paddingSizeDefault),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeSmall,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: Text(
                    getTranslated('choose_image_source', context) ??
                        'Choose image source',
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: Theme.of(context).primaryColor,
                  ),
                  title: Text(
                    getTranslated('camera', context) ?? 'Camera',
                    style: robotoRegular,
                  ),
                  onTap: () =>
                      Navigator.pop(sheetContext, ImageSource.camera),
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: Theme.of(context).primaryColor,
                  ),
                  title: Text(
                    getTranslated('gallery', context) ?? 'Gallery',
                    style: robotoRegular,
                  ),
                  onTap: () =>
                      Navigator.pop(sheetContext, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return null;

    // Gallery uses Android Photo Picker — no broad media permissions needed.
    return _picker.pickImage(
      source: source,
      imageQuality: imageQuality,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
    );
  }

  static Future<XFile?> pickFromGallery({
    int imageQuality = 50,
    double? maxHeight,
    double? maxWidth,
  }) {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: imageQuality,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
    );
  }

  static Future<List<XFile>> pickMultipleFromGallery({
    int imageQuality = 50,
  }) {
    return _picker.pickMultiImage(imageQuality: imageQuality);
  }

  static Future<XFile?> pickFromCamera({
    int imageQuality = 50,
    double? maxHeight,
    double? maxWidth,
  }) {
    return _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: imageQuality,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
    );
  }
}
