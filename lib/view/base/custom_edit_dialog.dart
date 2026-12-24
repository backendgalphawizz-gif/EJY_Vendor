import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/bank_info/bank_info_view.dart';

class CustomEditDialog extends StatefulWidget {
  final type;
  CustomEditDialog({Key? key, this.type}) : super(key: key);

  @override
  CustomEditDialogState createState() => CustomEditDialogState();
}

class CustomEditDialogState extends State<CustomEditDialog> {
  final TextEditingController _balanceController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _balanceController.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProfileProvider>(context, listen: false);
      provider.resetWithdrawLoading();
      await provider.getSellerInfo();
      final userId = provider.userInfoModel?.id?.toString();
      if (userId != null && userId.isNotEmpty) {
        await provider.getUserKYC(context, userId);
      }
      if (provider.methodList.isEmpty) {
        await provider.getWithdrawMethods(context);
      } else {
        provider.setMethodTypeIndex(provider.methodSelectedIndex ?? 0);
      }
    });
  }

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxSheetHeight = mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.viewInsets.bottom -
        Dimensions.paddingSizeSmall;
    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ColorResources.getBottomSheetColor(context),
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25), topRight: Radius.circular(25)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxSheetHeight),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.keyboard_arrow_down)),
                  const SizedBox(
                    height: Dimensions.paddingSizeExtraSmall,
                  ),
                  Consumer<ProfileProvider>(builder: (context, withdraw, _) {
                    final isBankTransfer =
                        withdraw.isBankTransferMethodSelected();
                    final hasBankInfo = withdraw.hasSavedBankInfoForWithdraw;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: Dimensions.paddingSizeDefault,
                        horizontal: Dimensions.paddingSizeSmall,
                      ),
                      child: Column(
                        children: [
                          if (isBankTransfer && !hasBankInfo)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(
                                bottom: Dimensions.paddingSizeDefault,
                              ),
                              padding: const EdgeInsets.all(
                                Dimensions.paddingSizeDefault,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .error
                                    .withOpacity(0.08),
                                borderRadius: BorderRadius.circular(
                                  Dimensions.paddingSizeExtraSmall,
                                ),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .error
                                      .withOpacity(0.35),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        color:
                                            Theme.of(context).colorScheme.error,
                                        size: 20,
                                      ),
                                      const SizedBox(
                                        width: Dimensions.paddingSizeExtraSmall,
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Bank details required',
                                          style: robotoMedium.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeDefault,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraSmall,
                                  ),
                                  Text(
                                    'Please go to Profile > Bank Info and save your bank details first. After updating, your bank fields will auto-fill here as read-only.',
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeSmall,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const BankInfoView(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Go to Bank Info',
                                      style: robotoMedium.copyWith(
                                        color: Theme.of(context).primaryColor,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (isBankTransfer && hasBankInfo)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(
                                bottom: Dimensions.paddingSizeDefault,
                              ),
                              padding: const EdgeInsets.all(
                                Dimensions.paddingSizeSmall,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.08),
                                borderRadius: BorderRadius.circular(
                                  Dimensions.paddingSizeExtraSmall,
                                ),
                              ),
                              child: Text(
                                'Bank details are loaded from your profile and cannot be edited here.',
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                border: Border.all(
                                    width: .5,
                                    color: Theme.of(context)
                                        .hintColor
                                        .withOpacity(.7)),
                                borderRadius: BorderRadius.circular(
                                    Dimensions.paddingSizeExtraSmall)),
                            child: DropdownButton<int>(
                              value: withdraw.methodSelectedIndex,
                              items: withdraw.methodsIds.map((int? value) {
                                return DropdownMenuItem<int>(
                                  value: withdraw.methodsIds.indexOf(value),
                                  child: Text(withdraw
                                      .methodList[
                                          (withdraw.methodsIds.indexOf(value))]
                                      .methodName ??
                                      ''),
                                );
                              }).toList(),
                              onChanged: (int? value) {
                                withdraw.setMethodTypeIndex(value);
                              },
                              isExpanded: true,
                              underline: const SizedBox(),
                            ),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          if (withdraw.methodList.isNotEmpty &&
                              withdraw.methodList[withdraw.methodSelectedIndex!]
                                      .methodFields !=
                                  null &&
                              withdraw.inputFieldControllerList.isNotEmpty &&
                              withdraw.methodList[withdraw.methodSelectedIndex!]
                                  .methodFields!.isNotEmpty &&
                              (!isBankTransfer || hasBankInfo))
                            ListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: withdraw
                                    .methodList[withdraw.methodSelectedIndex!]
                                    .methodFields!
                                    .length,
                                itemBuilder: (context, index) {
                                  final field = withdraw
                                      .methodList[withdraw.methodSelectedIndex!]
                                      .methodFields![index];
                                  String? type = field.inputType;
                                  final inputName = field.inputName;
                                  final isReadOnly = withdraw
                                      .isWithdrawFieldReadOnly(inputName);

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: Dimensions.paddingSizeSmall),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (field.placeholder != null &&
                                            field.placeholder!
                                                .trim()
                                                .isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 2,
                                              bottom: 6,
                                            ),
                                            child: Text(
                                              field.placeholder!,
                                              style: robotoMedium.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeSmall,
                                              ),
                                            ),
                                          ),
                                        CustomTextField(
                                          textInputType: (type == 'number' ||
                                                  type == "phone")
                                              ? TextInputType.number
                                              : TextInputType.text,
                                          border: true,
                                          readOnly: isReadOnly,
                                          maxSize: inputName == 'account_number'
                                              ? 18
                                              : inputName == 'ifsc_code'
                                                  ? 11
                                                  : null,
                                          controller: withdraw
                                              .inputFieldControllerList[index],
                                          hintText: field.placeholder,
                                        ),
                                      ],
                                    ),
                                  );
                                })
                        ],
                      ),
                    );
                  }),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Maintain minimum balance is ${PriceConverter.convertPrice(context, double.tryParse(Provider.of<ProfileProvider>(context).userInfoModel?.wallet_maintain ?? '') ?? 0)}",
                    style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: Dimensions.fontSizeDefault),
                  ),
                  const SizedBox(
                    height: Dimensions.paddingSizeExtraSmall,
                  ),
                  Text(
                    getTranslated('enter_Amount', context)!,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: Dimensions.fontSizeDefault),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                          Provider.of<SplashProvider>(context, listen: false)
                                  .myCurrency
                                  ?.symbol ??
                              '₹',
                          style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeExtraLargeTwenty)),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _balanceController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            hintText: 'Ex: 500',
                          ),
                        ),
                      ),
                    ],
                  ),
                  Image.asset(Images.inputLine),
                  const SizedBox(
                    height: 35,
                  ),
                  !_isSubmitting
                      ? Consumer<ProfileProvider>(
                          builder: (context, withdraw, _) {
                          final seller = withdraw.userInfoModel;
                          final maxWithdraw = seller?.withdrawableAmount ?? 0;
                          final entered =
                              double.tryParse(_balanceController.text.trim()) ??
                                  0;
                          final overLimit =
                              _balanceController.text.trim().isNotEmpty &&
                                  entered > maxWithdraw;
                          return Column(
                            children: [
                              if (overLimit)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    seller?.withdrawLimitMessage() ??
                                        'Amount is above the withdrawable balance.',
                                    textAlign: TextAlign.center,
                                    style: robotoRegular.copyWith(
                                      color: ColorResources.danger,
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                  ),
                                ),
                              InkWell(
                                onTap: _isSubmitting || overLimit
                                    ? null
                                    : () {
                                        bool haveBlankTitle = false;

                                        if (_balanceController.text.isEmpty) {
                                          showCustomSnackBar(
                                              getTranslated(
                                                  'please_fill_all_the_field',
                                                  context),
                                              context,
                                              isToaster: true);
                                          return;
                                        }

                                        final kyc = withdraw.kycInfoModel;
                                        if (kyc != null && kyc.status != 1) {
                                          showCustomSnackBar(
                                              kyc.status == 2
                                                  ? 'Your KYC was rejected. Please submit it again from Menu > KYC.'
                                                  : 'Your KYC is not approved yet. Submit it from Menu > KYC and wait for admin approval.',
                                              context,
                                              isToaster: true);
                                          return;
                                        }

                                        if (withdraw.methodList.isEmpty) {
                                          showCustomSnackBar(
                                              ProfileProvider
                                                  .noWithdrawMethodMessage,
                                              context,
                                              isToaster: true);
                                          return;
                                        }

                                        final selectedMethod =
                                            withdraw.methodList[
                                                withdraw.methodSelectedIndex ??
                                                    0];
                                        final isBankTransfer = selectedMethod
                                                .methodName
                                                ?.toLowerCase()
                                                .contains('bank') ==
                                            true;

                                        if (isBankTransfer &&
                                            !withdraw
                                                .hasSavedBankInfoForWithdraw) {
                                          showCustomSnackBar(
                                              'Please update your bank information in Profile > Bank Info first',
                                              context,
                                              isToaster: true);
                                          return;
                                        }

                                        if (entered > maxWithdraw) {
                                          showCustomSnackBar(
                                              seller?.withdrawLimitMessage() ??
                                                  'Amount is above the withdrawable balance.',
                                              context,
                                              isToaster: true);
                                          return;
                                        }

                                        final fields =
                                            selectedMethod.methodFields ?? [];
                                        final controllers =
                                            withdraw.inputFieldControllerList;
                                        for (int i = 0;
                                            i < controllers.length;
                                            i++) {
                                          final optional = i < fields.length &&
                                              fields[i].isRequired == 0;
                                          if (!optional &&
                                              controllers[i]
                                                  .text
                                                  .trim()
                                                  .isEmpty) {
                                            haveBlankTitle = true;
                                            break;
                                          }
                                        }

                                        if (haveBlankTitle) {
                                          showCustomSnackBar(
                                              getTranslated(
                                                  'please_fill_all_the_field',
                                                  context),
                                              context,
                                              isToaster: true);
                                        } else {
                                          withdrawBalance();
                                        }
                                      },
                                child: Card(
                                  color: overLimit
                                      ? ColorResources.hintTextColor
                                      : Theme.of(context).primaryColor,
                                  child: SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: Text(
                                          getTranslated('withdraw', context)!,
                                          style: const TextStyle(
                                              fontSize:
                                                  Dimensions.fontSizeLarge,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white)),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        })
                      : Center(
                          child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> withdrawBalance() async {
    String balance = '0';
    double bal = 0;
    balance = _balanceController.text.trim();
    if (balance.isNotEmpty) {
      bal = double.tryParse(balance) ?? 0;
    }
    if (balance.isEmpty) {
      showCustomSnackBar(getTranslated('enter_balance', context), context,
          isToaster: true);
      return;
    }
    final seller =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
    if (bal > (seller?.withdrawableAmount ?? 0)) {
      showCustomSnackBar(
          seller?.withdrawLimitMessage() ??
              getTranslated('insufficient_balance', context),
          context,
          isToaster: true);
      return;
    }
    if (bal <= 1) {
      showCustomSnackBar(getTranslated('minimum_amount', context), context,
          isToaster: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await Provider.of<ProfileProvider>(context, listen: false)
          .updateBalance(bal.toString(), context);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
