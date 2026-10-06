import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/view/screens/transaction/transaction_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallettransaction/earningbonusScreen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallettransaction/walletaddtransaction.dart';

import '../../../localization/language_constrants.dart';
import '../../../provider/auth_provider.dart';
import '../../../utill/color_resources.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../base/custom_app_bar.dart';

class WalletTransactionTab extends StatefulWidget {
  const WalletTransactionTab();

  @override
  State<WalletTransactionTab> createState() => _WalletTransactionTabState();
}

class _WalletTransactionTabState extends State<WalletTransactionTab>
    with TickerProviderStateMixin {
  TabController? _tabController;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, initialIndex: 0, vsync: this);

    _tabController?.addListener(() {
      switch (_tabController!.index) {
        case 0:
          Provider.of<AuthProvider>(context, listen: false)
              .setIndexForTabBar(1, isNotify: true);
          break;
        case 1:
          Provider.of<AuthProvider>(context, listen: false)
              .setIndexForTabBar(0, isNotify: true);
          break;
        case 2:
          Provider.of<AuthProvider>(context, listen: false)
              .setIndexForTabBar(0, isNotify: true);
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(
          title: getTranslated('transactions', context), isAction: true),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: ColorResources.surface(context),
            padding: const EdgeInsets.fromLTRB(Dimensions.space16,
                Dimensions.space12, Dimensions.space16, Dimensions.space12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  padding: const EdgeInsets.all(Dimensions.space4),
                  decoration: BoxDecoration(
                    color: ColorResources.surfaceVariant(context),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: Colors.white,
                    unselectedLabelColor: ColorResources.textSecondary(context),
                    indicator: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    unselectedLabelStyle: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                    ),
                    labelStyle: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                    ),
                    physics: const ScrollPhysics(),
                    tabs: const [
                      Tab(height: 36, text: "Wallet"),
                      Tab(height: 36, text: "Withdrawal"),
                      Tab(height: 36, text: "Earning Bonus"),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(height: 1, color: ColorResources.border(context)),
          Expanded(
              child: TabBarView(
            controller: _tabController,
            children: const [
              AalletaddTransaction(),
              TransactionScreen(),
              EarningbonusScreen(),
            ],
          )),
        ],
      ),
    );
  }
}
