import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class ServiceFormGap extends StatelessWidget {
  const ServiceFormGap({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: Dimensions.space16);
  }
}

class ServiceFormLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const ServiceFormLabel({
    Key? key,
    required this.label,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final style = robotoMedium.copyWith(
      fontSize: Dimensions.fontSizeSmall + 1,
      color: ColorResources.textSecondary(context),
    );
    return Padding(
      padding: const EdgeInsets.only(
        left: 2,
        bottom: Dimensions.space8,
      ),
      child: Text.rich(
        TextSpan(
          text: label,
          style: style,
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: style.copyWith(color: ColorResources.danger),
              ),
          ],
        ),
      ),
    );
  }
}

class ServiceFieldError extends StatelessWidget {
  final String? errorText;

  const ServiceFieldError({Key? key, this.errorText}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (errorText == null || errorText!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 6),
      child: Text(
        errorText!,
        style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: ColorResources.danger,
        ),
      ),
    );
  }
}

class ServiceFieldValidators {
  ServiceFieldValidators._();

  static const double maxPrice = 9999999;

  static List<TextInputFormatter> amountFormatters({int maxIntegerDigits = 7}) {
    return [
      FilteringTextInputFormatter.allow(
        RegExp('^\\d{0,$maxIntegerDigits}(\\.\\d{0,2})?'),
      ),
    ];
  }

  static String? price(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter price';
    final price = double.tryParse(text);
    if (price == null) return 'Please enter a valid price';
    if (price <= 0) return 'Price must be greater than 0';
    if (price > maxPrice) return 'Price cannot be more than 9999999';
    return null;
  }

  static String? discount(
    String? value, {
    required String priceText,
    required String discountType,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter discount (0 for no discount)';
    final discount = double.tryParse(text);
    if (discount == null) return 'Please enter a valid discount';
    if (discount < 0) return 'Discount cannot be negative';
    if (discountType == 'percent') {
      if (discount >= 100) return 'Discount must be less than 100%';
    } else {
      final price = double.tryParse(priceText.trim());
      if (price != null && discount >= price) {
        return 'Discount must be less than price';
      }
    }
    return null;
  }

  static FormFieldValidator<String> requiredText(String message) {
    return (value) => (value?.trim() ?? '').isEmpty ? message : null;
  }

  static String? taxPercent(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final tax = double.tryParse(text);
    if (tax == null) return 'Please enter a valid tax';
    if (tax < 0) return 'Tax cannot be negative';
    if (tax > 100) return 'Tax cannot be more than 100%';
    return null;
  }
}

OutlineInputBorder _serviceBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      borderSide: BorderSide(color: color, width: width),
    );

class ServiceTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final int maxLines;
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final bool isRequired;

  const ServiceTextField({
    Key? key,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.hintText,
    this.inputFormatters,
    this.validator,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
    final Color border = ColorResources.border(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label, isRequired: isRequired),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          minLines: isMultiline ? (maxLines < 4 ? maxLines : 4) : 1,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          autovalidateMode: validator != null
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          textAlignVertical:
              isMultiline ? TextAlignVertical.top : TextAlignVertical.center,
          cursorColor: Theme.of(context).primaryColor,
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault + 1,
            color: ColorResources.textPrimary(context),
          ),
          decoration: InputDecoration(
            hintText: hintText ?? 'Enter $label',
            hintStyle: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Theme.of(context).hintColor.withOpacity(.85),
            ),
            filled: true,
            fillColor: ColorResources.surface(context),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 15),
            border: _serviceBorder(border),
            enabledBorder: _serviceBorder(border),
            focusedBorder:
                _serviceBorder(Theme.of(context).primaryColor, width: 1.5),
            errorBorder: _serviceBorder(ColorResources.danger),
            focusedErrorBorder:
                _serviceBorder(ColorResources.danger, width: 1.5),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class ServiceDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String? hintText;
  final bool isRequired;
  final String? errorText;

  const ServiceDropdownField({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hintText,
    this.isRequired = false,
    this.errorText,
  }) : super(key: key);

  String _displayLabel(String item) {
    if (item == 'flat') return 'Flat';
    if (item == 'percent') return 'Percent';
    if (item == 'include') return 'Include';
    if (item == 'exclude') return 'Exclude';
    if (item.isEmpty) return item;
    return item[0].toUpperCase() + item.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final Color textColor = ColorResources.textPrimary(context);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label, isRequired: isRequired),
        Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color: ColorResources.surface(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(
              color: hasError
                  ? ColorResources.danger
                  : ColorResources.border(context),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,
              value: value,
              hint: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  hintText ?? 'Select $label',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor.withOpacity(.85),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(
                        _displayLabel(item),
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: textColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
              selectedItemBuilder: (context) => items
                  .map(
                    (item) => Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: Text(
                          _displayLabel(item),
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              iconStyleData: IconStyleData(
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: primary),
                iconSize: 22,
              ),
              buttonStyleData: const ButtonStyleData(
                height: 50,
                padding: EdgeInsets.only(right: 10),
                elevation: 0,
              ),
              menuItemStyleData: const MenuItemStyleData(
                height: 44,
                padding: EdgeInsets.symmetric(horizontal: 14),
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 280,
                decoration: BoxDecoration(
                  color: ColorResources.surface(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  border: Border.all(color: ColorResources.border(context)),
                ),
                elevation: 4,
              ),
            ),
          ),
        ),
        ServiceFieldError(errorText: errorText),
      ],
    );
  }
}

class ServiceImageUploadCard extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget preview;
  final bool isRequired;
  final String? errorText;

  const ServiceImageUploadCard({
    Key? key,
    required this.label,
    required this.onTap,
    required this.preview,
    this.isRequired = false,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label, isRequired: isRequired),
        Material(
          color: ColorResources.surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            side: BorderSide(
              color: hasError
                  ? ColorResources.danger
                  : ColorResources.border(context),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(child: preview),
                  const SizedBox(width: Dimensions.space8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorResources.primaryTint(context),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusMedium),
                    ),
                    child: Icon(Icons.cloud_upload_outlined,
                        color: primary, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
        ServiceFieldError(errorText: errorText),
      ],
    );
  }
}
