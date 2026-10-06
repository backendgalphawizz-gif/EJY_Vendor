import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/title_row.dart';
import 'package:sixvalley_vendor_app/view/screens/transaction/transaction_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/fund_transaction.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/wallet_card.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/wallet_transaction_list_view.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/withdraw_balance_widget.dart';

import '../../../utill/styles.dart';
import '../wallettransaction/walletTransacTab.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshWalletData());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _refreshWalletData();
    }
  }

  Future<void> _refreshWalletData() async {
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

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(title: getTranslated('wallet', context)),
      body: RefreshIndicator(
        onRefresh: _refreshWalletData,
        color: Theme.of(context).primaryColor,
        backgroundColor: ColorResources.surface(context),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
                child: Center(
              child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  const WithdrawBalanceWidget(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.space12),
                    child: Material(
                      color: ColorResources.surface(context),
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      FundTransactionScreen()));
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.space16, vertical: Dimensions.space12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            border: Border.all(color: ColorResources.border(context)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(Dimensions.space8),
                                decoration: BoxDecoration(
                                  color: ColorResources.primaryTint(context),
                                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                                ),
                                child: Icon(Icons.history_rounded,
                                    size: 18, color: Theme.of(context).primaryColor),
                              ),
                              const SizedBox(width: Dimensions.space12),
                              Expanded(
                                child: Text('Add Money History',
                                    style: robotoMedium.copyWith(
                                        color: ColorResources.textPrimary(context),
                                        fontSize: Dimensions.fontSizeDefault)),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  color: ColorResources.textSecondary(context)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Consumer<ProfileProvider>(builder: (context, seller, child) {
                    return Column(
                      children: [
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: Dimensions.paddingSizeExtraSmall),
                        //   child: Row(
                        //     children: [
                        //       Expanded(
                        //           child: WalletCard(
                        //         amount: PriceConverter.convertPrice(
                        //             context,
                        //             seller.userInfoModel?.wallet != null
                        //                 ? seller
                        //                     .userInfoModel?.wallet?.withdrawn
                        //                 : 0),
                        //         title: '${getTranslated('withdrawn', context)}',
                        //         color:
                        //             ColorResources.withdrawCardColor(context),
                        //       )),
                        //       Expanded(
                        //           child: WalletCard(
                        //         amount: PriceConverter.convertPrice(
                        //             context,
                        //             seller.userInfoModel?.wallet != null
                        //                 ? seller.userInfoModel?.wallet
                        //                     ?.pendingWithdraw
                        //                 : 0),
                        //         title:
                        //             '${getTranslated('pending_withdrawn', context)}',
                        //         color: ColorResources.pendingCardColor(context),
                        //       )),
                        //     ],
                        //   ),
                        // ),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: Dimensions.paddingSizeExtraSmall),
                        //   child: Row(
                        //     children: [
                        //       Expanded(
                        //           child: WalletCard(
                        //         amount: PriceConverter.convertPrice(
                        //             context,
                        //             seller.userInfoModel?.wallet != null
                        //                 ? seller.userInfoModel?.wallet
                        //                     ?.commissionGiven
                        //                 : 0),
                        //         title:
                        //             '${getTranslated('commission_given', context)}',
                        //         color:
                        //             ColorResources.commissionCardColor(context),
                        //       )),
                        //       Visibility(
                        //         visible: false,
                        //         child: Expanded(
                        //             child: WalletCard(
                        //           amount: PriceConverter.convertPrice(
                        //               context,
                        //               seller.userInfoModel!.wallet != null
                        //                   ? seller.userInfoModel!.wallet!
                        //                       .deliveryChargeEarned
                        //                   : 0),
                        //           title:
                        //               '${getTranslated('delivery_charge_earned', context)}',
                        //           color: ColorResources.deliveryChargeCardColor(
                        //               context),
                        //         )),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: Dimensions.paddingSizeExtraSmall),
                        //   child: Row(
                        //     children: [
                        //       Expanded(
                        //           child: WalletAddCard(
                        //         amount: PriceConverter.convertPrice(
                        //             context,
                        //             seller.userInfoModel!.earning_wallet != null
                        //                 ? seller.userInfoModel!.earning_wallet
                        //                 : 0),
                        //         title: 'Subscription commission',
                        //         color: ColorResources.collectedCashCardColor(
                        //             context),
                        //       )),
                        //       // Expanded(
                        //       //     child: WalletCard(
                        //       //   amount: PriceConverter.convertPrice(
                        //       //       context,
                        //       //       seller.userInfoModel!.wallet != null
                        //       //           ? seller.userInfoModel!.wallet!
                        //       //               .totalTaxCollected
                        //       //           : 0),
                        //       //   title:
                        //       //       '${getTranslated('total_collected_tax', context)}',
                        //       //   color: ColorResources.collectedTaxCardColor(
                        //       //       context),
                        //       // )),
                        //     ],
                        //   ),
                        // ),
                      ],
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        Dimensions.paddingSizeMedium,
                        Dimensions.paddingSizeDefault,
                        Dimensions.paddingSizeMedium,
                        Dimensions.paddingSizeSmall),
                    child: TitleRow(
                      title: getTranslated('withdraw_history', context),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const WalletTransactionTab())),
                    ),
                  ),
                  Consumer<TransactionProvider>(
                      builder: (context, transactionProvider, child) {
                    final hasWalletHistory =
                        transactionProvider.walletList.isNotEmpty;
                    final hasFallbackHistory =
                        transactionProvider.transactionList?.isNotEmpty == true;
                    final isLoading = transactionProvider.walletLoading &&
                        !hasWalletHistory &&
                        transactionProvider.transactionList == null;

                    if (isLoading) {
                      return const AppLoading(
                        padding: EdgeInsets.symmetric(vertical: Dimensions.space32),
                      );
                    }

                    if (hasWalletHistory || hasFallbackHistory) {
                      return WalletTransactionListView(
                        transactionProvider: transactionProvider,
                      );
                    }

                    return const NoDataScreen(
                      message: 'No withdraw history yet',
                      icon: Icons.receipt_long_outlined,
                    );
                  }),
                  const SizedBox(height: Dimensions.space24),
                ],
              ),
            )))
          ],
        ),
      ),
    );
  }
}
