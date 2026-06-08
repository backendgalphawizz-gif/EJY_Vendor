import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/widget.dart';

class ServiceFormGap extends StatelessWidget {
  const ServiceFormGap({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: Dimensions.paddingSizeDefault);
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
        bottom: Dimensions.paddingSizeExtraSmall,
      ),
      child: Text(
        label,
        style: robotoMedium.copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: const Color(0xFF2A2A2A),
        ),
      ),
    );
  }
}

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label),
        Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: isMultiline ? 120 : 52,
          ),
          decoration: boxDecoration(
            radius: 12,
            bgColor: Colors.white,
            color: const Color(0xFFE4E8F0),
          ),
          child: isMultiline
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: TextFormField(
                    controller: controller,
                    maxLines: maxLines,
                    keyboardType: keyboardType,
                    textAlignVertical: TextAlignVertical.top,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: const Color(0xFF1A1A1A),
                    ),
                    decoration: InputDecoration(
                      hintText: hintText ?? 'Enter $label',
                      hintStyle: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: const Color(0xFF9AA0A6),
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                )
              : TextFormField(
                  controller: controller,
                  maxLines: maxLines,
                  keyboardType: keyboardType,
                  textAlignVertical: TextAlignVertical.center,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: const Color(0xFF1A1A1A),
                  ),
                  decoration: InputDecoration(
                    hintText: hintText ?? 'Enter $label',
                    hintStyle: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: const Color(0xFF9AA0A6),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ServiceFormLabel(label: label),
        Container(
          width: double.infinity,
          height: 52,
          decoration: boxDecoration(
            radius: 12,
            bgColor: Colors.white,
            color: const Color(0xFFE4E8F0),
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
                    color: const Color(0xFF9AA0A6),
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
                          color: const Color(0xFF1A1A1A),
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
                            color: const Color(0xFF1A1A1A),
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
                height: 52,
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E8F0)),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 72),
              decoration: boxDecoration(
                radius: 12,
                bgColor: Colors.white,
                color: const Color(0xFFE4E8F0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(child: preview),
                  Icon(Icons.upload_rounded, color: primary, size: 22),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
