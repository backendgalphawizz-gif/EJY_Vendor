import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';

class AddMoneyDialog extends StatefulWidget {
  final double? initialAmount;

  const AddMoneyDialog({Key? key, this.initialAmount}) : super(key: key);

  @override
  State<AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<AddMoneyDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAmount;
    final text = initial == null || initial <= 0
        ? ''
        : (initial == initial.roundToDouble()
            ? initial.toStringAsFixed(0)
            : initial.toStringAsFixed(2));
    _controller = TextEditingController(text: text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      // A snack bar would be hidden behind this dialog and the keyboard.
      setState(() => _error = 'Please enter a valid amount');
      return;
    }
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ColorResources.surface(context),
      insetPadding: const EdgeInsets.all(Dimensions.space24),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: ColorResources.primaryTint(context),
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                    child: Icon(Icons.account_balance_wallet_outlined,
                        color: Theme.of(context).primaryColor),
                  ),
                  const SizedBox(width: Dimensions.space12),
                  Expanded(
                    child: Text('Add Money to Wallet',
                        style: ubuntuTitle.copyWith(
                            color: ColorResources.textPrimary(context))),
                  ),
                ],
              ),
              const SizedBox(height: Dimensions.space20),
              TextField(
                controller: _controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                style: ubuntuHeading.copyWith(
                    color: ColorResources.textPrimary(context)),
                decoration: InputDecoration(
                  labelText: 'Enter amount',
                  errorText: _error,
                  prefixIcon: Icon(Icons.payments_outlined,
                      color: ColorResources.textSecondary(context)),
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: Dimensions.space24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'Cancel',
                      isOutlined: true,
                      backgroundColor: ColorResources.textSecondary(context),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: Dimensions.space12),
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'Add',
                      icon: Icons.add_rounded,
                      onTap: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
