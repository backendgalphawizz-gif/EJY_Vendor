import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_edit_dialog.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/fund_screen.dart';

import '../../../../provider/splash_provider.dart';
import '../../wallettransaction/walletdialog.dart';

class WithdrawBalanceWidget extends StatefulWidget {
  const WithdrawBalanceWidget({Key? key}) : super(key: key);

  @override
  State<WithdrawBalanceWidget> createState() => _WithdrawBalanceWidgetState();
}

class _WithdrawBalanceWidgetState extends State<WithdrawBalanceWidget> {
  Razorpay? _razorpay;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.getSellerInfo();
      await profileProvider.getWithdrawMethods(context);
    });
    _razorpay = Razorpay();
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    super.initState();
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);

    await transactionProvider.addMoney(context, response.paymentId, pricerazorpayy);
    await Future.wait([
      profileProvider.getSellerInfo(),
      transactionProvider.getTransactionList(context, 'all', '', ''),
      transactionProvider.initget_wallet_transaction(),
    ]);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(msg: "Payment cancelled by user");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  double pricerazorpayy = 0.0;

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  Future<void> _onAddMoneyTap() async {
    final amount = await showDialog<double>(
      context: context,
      builder: (BuildContext context) => AddMoneyDialog(),
    );

    if (amount != null && amount > 0 && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openCheckout(amount);
      });
    }
  }

  Future<void> _openWithdrawSheet() async {
    await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (_) => CustomEditDialog(type: 2),
    );
    if (!mounted) return;
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    await Future.wait([
      profileProvider.getSellerInfo(),
      transactionProvider.getTransactionList(context, 'all', '', ''),
      transactionProvider.initget_wallet_transaction(),
    ]);
  }

  void openCheckout(amount) {
    double res = double.parse(amount.toString());
    pricerazorpayy = int.parse(res.toStringAsFixed(0)) * 100;
    // Navigator.of(context).pop();
    var options = {
      'key': AppConstants.razorpayTestKey,
      'amount': "$pricerazorpayy",
      'name': AppConstants.razorpayMerchantName,
      'image': AppConstants.razorpayLogoUrl,
      'description': AppConstants.razorpayMerchantName,
    };
    try {
      _razorpay?.open(options);
    } catch (e) {
      debugPrint('Error: e');
    }
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool filled = true,
  }) {
    return Material(
      color: filled ? Colors.white : Colors.white.withOpacity(.12),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Container(
          height: Dimensions.buttonHeightSmall + 4,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.space12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: filled ? null : Border.all(color: Colors.white.withOpacity(.6)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: filled ? ColorResources.brandPrimary : Colors.white),
              const SizedBox(width: Dimensions.space8),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                      color: filled ? ColorResources.brandPrimary : Colors.white,
                      fontSize: Dimensions.fontSizeDefault,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.space12, Dimensions.space16, Dimensions.space12, Dimensions.space12),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ColorResources.brandPrimary, ColorResources.brandPrimaryDark],
          ),
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          boxShadow: ThemeShadow.raised(context),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -70,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Consumer<ProfileProvider>(builder: (context, seller, child) {
              final userInfo = seller.userInfoModel;
              final balance = userInfo?.displayWalletBalance ?? 0;
              final reserved = userInfo?.reservedCash ?? 0;
              final withdrawable = userInfo?.withdrawableAmount ?? 0;

              if (userInfo == null) {
                return const SizedBox(
                  height: 180,
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(Dimensions.space20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(Dimensions.space8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.15),
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                          ),
                          child: Image.asset(Images.cardWhite),
                        ),
                        const SizedBox(width: Dimensions.space12),
                        Expanded(
                          child: Text('Wallet balance',
                              style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                  color: Colors.white.withOpacity(.85))),
                        ),
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                content: const Text(
                                  'Commission for your accepted cash bookings is kept reserved and deducted when you complete them.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: Icon(Icons.info_outline,
                              color: Colors.white.withOpacity(.9)),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.space8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                          PriceConverter.convertPrice(context, balance),
                          style: ubuntuHeadingLarge.copyWith(
                              color: Colors.white,
                              fontSize: Dimensions.fontSizeWithdrawableAmount)),
                    ),
                    if (reserved > 0) ...[
                      const SizedBox(height: Dimensions.space8),
                      Text(
                        'Reserved for cash bookings: ${PriceConverter.convertPrice(context, reserved)}',
                        style: robotoRegular.copyWith(
                          color: Colors.white.withOpacity(.9),
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'Available to withdraw: ${PriceConverter.convertPrice(context, withdrawable)}',
                      style: robotoRegular.copyWith(
                        color: Colors.white.withOpacity(.9),
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                    if (balance < 0) ...[
                      const SizedBox(height: Dimensions.space12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.space12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You owe ${PriceConverter.convertPrice(context, balance.abs())} to admin. Add money to accept cash bookings and to withdraw.',
                              style: robotoMedium.copyWith(
                                color: ColorResources.danger,
                              ),
                            ),
                            const SizedBox(height: Dimensions.space8),
                            TextButton(
                              onPressed: _onAddMoneyTap,
                              child: const Text('Add Money'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: Dimensions.space20),
                    Row(
                      children: [
                        Expanded(
                          child: _actionButton(
                            label: 'Add Money',
                            icon: Icons.add_circle_outline_rounded,
                            onTap: _onAddMoneyTap,
                          ),
                        ),
                        const SizedBox(width: Dimensions.space12),
                        Expanded(
                          child: _actionButton(
                            label: 'Fund Request',
                            icon: Icons.upload_file_outlined,
                            filled: false,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FundScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.space12),
                    SizedBox(
                      width: double.infinity,
                      child: _actionButton(
                        label: 'Withdrawal',
                        icon: Icons.account_balance_outlined,
                        filled: false,
                        onTap: () {
                          if (withdrawable <= 0) {
                            Fluttertoast.showToast(
                              msg: userInfo.withdrawLimitMessage(),
                            );
                            return;
                          }
                          _openWithdrawSheet();
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

