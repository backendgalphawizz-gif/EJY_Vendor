import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../provider/transaction_provider.dart';
import '../../../utill/color_resources.dart';
import '../../base/app_loading.dart';
import '../../base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paged_list_view.dart';
import '../transaction/widget/transaction_widget.dart';

class AalletaddTransaction extends StatefulWidget {
  const AalletaddTransaction();

  @override
  State<AalletaddTransaction> createState() => _AalletaddTransactionState();
}

class _AalletaddTransactionState extends State<AalletaddTransaction> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false)
          .initget_wallet_transaction();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      body: Consumer<TransactionProvider>(
          builder: (context, transactionProvider, child) {
        return transactionProvider.walletLoading
            ? const AppLoading()
            : transactionProvider.walletList.isNotEmpty
                ? PagedListView(
                    itemCount: transactionProvider.walletList.length,
                    hasMore: transactionProvider.walletPaging.hasMore,
                    loadingMore: transactionProvider.walletPaging.loadingMore,
                    onLoadMore: transactionProvider.loadMoreWallet,
                    itemBuilder: (context, index) => TransactionGetWalletWidget(
                        transactionModel: transactionProvider.walletList[index]))
                : const NoDataScreen(icon: Icons.receipt_long_outlined);
      }),
    );
  }
}
