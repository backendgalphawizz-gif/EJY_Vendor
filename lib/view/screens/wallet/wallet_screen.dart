import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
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
      appBar: CustomAppBar(title: getTranslated('wallet', context)),
      body: RefreshIndicator(
        onRefresh: _refreshWalletData,
        backgroundColor: Theme.of(context).primaryColor,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
                child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeExtraSmall),
              child: Column(
                children: [
                  const WithdrawBalanceWidget(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        child: Text('Add Money History',
                            style: titilliumRegular.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontSize: Dimensions.fontSizeDefault,
                                decoration: TextDecoration.underline)),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      FundTransactionScreen()));
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5,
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
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      );
                    }

                    if (hasWalletHistory || hasFallbackHistory) {
                      return WalletTransactionListView(
                        transactionProvider: transactionProvider,
                      );
                    }

                    return const NoDataScreen();
                  }),
                ],
              ),
            ))
          ],
        ),
      ),
    );
  }
}
