import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

extension EmailValidator on String {
  bool isValidEmail() {
    return RegExp(
            r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
        .hasMatch(this);
  }
}

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? textInputType;
  final int? maxLine;
  final FocusNode? focusNode;
  final FocusNode? nextNode;
  final TextInputAction? textInputAction;
  final bool isPhoneNumber;
  final bool digitsOnly;
  final bool isZipCode;
  final bool isValidator;
  final String? validatorMessage;
  final Color? fillColor;
  final TextCapitalization capitalization;
  final bool isAmount;
  final bool amountIcon;
  final bool border;
  final bool isDescription;
  final bool idDate;
  final bool isPassword;
  final Function(String text)? onChanged;
  final String? prefixIconImage;
  final bool isPos;
  final int? maxSize;
  final bool variant;
  final Icon? prefixIcon;
  final bool readOnly;
  final String? errorText;

  const CustomTextField({
    Key? key,
    this.controller,
    this.hintText,
    this.textInputType,
    this.maxLine,
    this.prefixIcon,
    this.focusNode,
    this.nextNode,
    this.textInputAction,
    this.isPhoneNumber = false,
    this.digitsOnly = false,
    this.isZipCode = false,
    this.isValidator = false,
    this.validatorMessage,
    this.capitalization = TextCapitalization.none,
    this.fillColor,
    this.isAmount = false,
    this.amountIcon = false,
    this.border = false,
    this.isDescription = false,
    this.onChanged,
    this.idDate = false,
    this.prefixIconImage,
    this.isPassword = false,
    this.isPos = false,
    this.maxSize,
    this.variant = false,
    this.readOnly = false,
    this.errorText,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;
  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  OutlineInputBorder _outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(context) {
    final Color borderColor = widget.border
        ? Theme.of(context).hintColor.withOpacity(.45)
        : ColorResources.border(context);
    return SizedBox(
      width: double.infinity,
      child: TextFormField(
        style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault + 1,
            color: ColorResources.textPrimary(context)),
        cursorColor: Theme.of(context).primaryColor,
        controller: widget.controller,
        maxLines: widget.maxLine ?? 1,
        textCapitalization: widget.capitalization,
        maxLength: widget.maxSize ?? (widget.isPhoneNumber ? 10 : null),
        focusNode: widget.focusNode,
        initialValue: null,
        obscureText: widget.isPassword ? _obscureText : false,
        onChanged: widget.onChanged,
        enabled: !widget.readOnly && !widget.idDate,
        inputFormatters: widget.isPhoneNumber || widget.digitsOnly
            ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
            : (widget.textInputType == TextInputType.phone)
                ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
                : widget.isAmount
                    ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
                    : null,
        keyboardType: widget.isAmount
            ? TextInputType.number
            : widget.textInputType ?? TextInputType.text,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        onFieldSubmitted: (v) {
          FocusScope.of(context).requestFocus(widget.nextNode);
        },
        validator: (input) {
          if (input!.isEmpty) {
            if (widget.isValidator) {
              return widget.validatorMessage ?? "";
            }
          }
          return null;
        },
        decoration: InputDecoration(
          prefixIconConstraints: BoxConstraints(
            minWidth: widget.variant ? 5 : 20,
            minHeight: widget.variant ? 5 : 20,
          ),
          prefixIcon: widget.prefixIconImage != null
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Dimensions.space8, Dimensions.space8, Dimensions.space12, Dimensions.space8),
                  child: Container(
                      padding: const EdgeInsets.all(Dimensions.space8),
                      decoration: BoxDecoration(
                          color: ColorResources.primaryTint(context),
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusMedium)),
                      child: Image.asset(
                        widget.prefixIconImage!,
                        width: 18,
                        height: 18,
                      )),
                )
              : widget.prefixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.space12),
                      child: IconTheme(
                        data: IconThemeData(
                            color: Theme.of(context).hintColor, size: 20),
                        child: widget.prefixIcon!,
                      ),
                    )
                  : null,
          suffixIconConstraints: BoxConstraints(
            minWidth: widget.variant
                ? 5
                : widget.isPos
                    ? 0
                    : 40,
            minHeight: widget.variant ? 5 : 20,
          ),
          suffixIcon: widget.isPassword
              ? GestureDetector(
                  onTap: _toggle,
                  child: Icon(
                      _obscureText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: Theme.of(context).hintColor))
              : const SizedBox.shrink(),
          hintText: widget.hintText ?? '',
          errorText: widget.errorText,
          errorMaxLines: 3,
          filled: true,
          fillColor: widget.fillColor ?? Theme.of(context).highlightColor,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
              vertical: 14.0, horizontal: widget.variant ? 0 : 14),
          alignLabelWithHint: true,
          counterText: '',
          hintStyle: titilliumRegular.copyWith(
              color: Theme.of(context).hintColor.withOpacity(.85)),
          errorStyle: robotoRegular.copyWith(
            color: ColorResources.danger,
            fontSize: Dimensions.fontSizeSmall,
            height: 1.3,
          ),
          border: _outline(borderColor),
          enabledBorder: _outline(borderColor),
          disabledBorder: _outline(borderColor.withOpacity(.6)),
          focusedBorder:
              _outline(Theme.of(context).primaryColor, width: 1.5),
          errorBorder: _outline(Theme.of(context).colorScheme.error),
          focusedErrorBorder:
              _outline(Theme.of(context).colorScheme.error, width: 1.5),
        ),
      ),
    );
  }
}
