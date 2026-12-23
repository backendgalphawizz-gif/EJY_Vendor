import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class CustomPasswordTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintTxt;
  final FocusNode? focusNode;
  final FocusNode? nextNode;
  final TextInputAction? textInputAction;
  final bool border;
  final String? prefixIconImage;
  final String? errorText;
  final Function(String text)? onChanged;

  const CustomPasswordTextField({Key? key, this.controller, this.hintTxt, this.focusNode, this.nextNode, this.textInputAction, this.border = false, this.prefixIconImage, this.errorText, this.onChanged}) : super(key: key);

  @override
  CustomPasswordTextFieldState createState() => CustomPasswordTextFieldState();
}

class CustomPasswordTextFieldState extends State<CustomPasswordTextField> {
  bool _obscureText = true;
  void _toggle() {
    setState(() { _obscureText = !_obscureText;
    });
  }

  OutlineInputBorder _outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final Color borderColor = widget.border
        ? Theme.of(context).hintColor.withOpacity(.45)
        : ColorResources.border(context);
    return SizedBox(
      width: double.infinity,
      child: TextFormField(
        cursorColor: Theme.of(context).primaryColor,
        controller: widget.controller,
        obscureText: _obscureText,
        focusNode: widget.focusNode,
        onChanged: widget.onChanged,
        style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault + 1,
            color: ColorResources.textPrimary(context)),
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        onFieldSubmitted: (v) {
          setState(() {
            widget.textInputAction == TextInputAction.done
                ? FocusScope.of(context).consumeKeyboardToken()
                : FocusScope.of(context).requestFocus(widget.nextNode);
          });
        },
        validator: (value) {
          return null;
        },
        decoration: InputDecoration(
            prefixIconConstraints: const BoxConstraints(
              minWidth: 20, minHeight: 20),
            prefixIcon: widget.prefixIconImage != null ?
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Dimensions.space8, Dimensions.space8, Dimensions.space12, Dimensions.space8),
              child: Container(padding: const EdgeInsets.all(Dimensions.space8),
                  decoration: BoxDecoration(
                      color: ColorResources.primaryTint(context),
                      borderRadius: BorderRadius.circular(Dimensions.radiusMedium)
                  ),
                  child: Image.asset(widget.prefixIconImage!,width: 18, height: 18,)),
            ) : null,
            suffixIcon: GestureDetector(onTap: _toggle,
                child: Icon(
                  _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: Theme.of(context).hintColor,
                )),
            suffixIconConstraints:  const BoxConstraints(
              minWidth: 48,
              minHeight: 20,
            ),
            hintText: widget.hintTxt ?? '',
            errorText: widget.errorText,
            errorMaxLines: 3,
            contentPadding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 14),
            isDense: true,
            filled: true,
            fillColor: Theme.of(context).highlightColor,
            hintStyle: titilliumRegular.copyWith(color: Theme.of(context).hintColor.withOpacity(.85)),
            errorStyle: robotoRegular.copyWith(
              color: ColorResources.danger,
              fontSize: Dimensions.fontSizeSmall,
              height: 1.3,
            ),
            border: _outline(borderColor),
            enabledBorder: _outline(borderColor),
            focusedBorder: _outline(Theme.of(context).primaryColor, width: 1.5),
            errorBorder: _outline(ColorResources.danger),
            focusedErrorBorder: _outline(ColorResources.danger, width: 1.5),
        ),
      ),
    );
  }
}
