import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/get_wallet_model.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/view/screens/transaction/widget/transaction_widget.dart';

class WalletTransactionListView extends StatelessWidget {
  final TransactionProvider? transactionProvider;
  const WalletTransactionListView({Key? key, this.transactionProvider})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final walletItems = transactionProvider!.walletList
        .whereType<WalletData>()
        .toList();

    if (walletItems.isNotEmpty) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: walletItems.length,
        itemBuilder: (context, index) => TransactionGetWalletWidget(
          transactionModel: walletItems[index],
        ),
      );
    }

    final fallbackList = transactionProvider!.transactionList;
    if (fallbackList == null || fallbackList.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: fallbackList.length,
      itemBuilder: (context, index) =>
          TransactionWidget(transactionModel: fallbackList[index]),
    );
  }
}
