import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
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

  const ServiceFormLabel({
    Key? key,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 2,
        bottom: Dimensions.space8,
      ),
      child: Text(
        label,
        style: robotoMedium.copyWith(
          fontSize: Dimensions.fontSizeSmall + 1,
          color: ColorResources.textSecondary(context),
        ),
      ),
    );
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

  const ServiceTextField({
    Key? key,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.hintText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
    final Color border = ColorResources.border(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          minLines: isMultiline ? (maxLines < 4 ? maxLines : 4) : 1,
          keyboardType: keyboardType,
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

  const ServiceDropdownField({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hintText,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label),
        Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color: ColorResources.surface(context),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: ColorResources.border(context)),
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
      ],
    );
  }
}

class ServiceImageUploadCard extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget preview;

  const ServiceImageUploadCard({
    Key? key,
    required this.label,
    required this.onTap,
    required this.preview,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label),
        Material(
          color: ColorResources.surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            side: BorderSide(color: ColorResources.border(context)),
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
      ],
    );
  }
}
