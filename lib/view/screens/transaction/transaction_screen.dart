import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paged_list_view.dart';
import 'package:sixvalley_vendor_app/view/screens/transaction/widget/transaction_widget.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({Key? key}) : super(key: key);

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  void _loadData(BuildContext context) {
    Provider.of<TransactionProvider>(context, listen: false)
        .setIndex(context, 0);
    Provider.of<TransactionProvider>(context, listen: false)
        .initMonthTypeList();
    Provider.of<TransactionProvider>(context, listen: false).initYearList();
  }

  double filterHeight = 45;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      // appBar: CustomAppBar(
      //     title: getTranslated('transactions', context), isAction: true),
      body: Consumer<TransactionProvider>(
          builder: (context, transactionProvider, child) {
        return Column(
          children: [
            SizedBox(
                height: 64,
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.space8),
                  scrollDirection: Axis.horizontal,
                  children: const [
                    TransactionTypeButton(text: 'all', index: 0),
                    TransactionTypeButton(text: 'pending', index: 1),
                    TransactionTypeButton(text: 'approved', index: 2),
                    TransactionTypeButton(text: 'denied', index: 3),
                  ],
                )),
            Expanded(
              child: transactionProvider.transactionList != null
                  ? transactionProvider.transactionList!.isNotEmpty
                      ? PagedListView(
                    itemCount: transactionProvider.transactionList!.length,
                    hasMore: transactionProvider.transactionPaging.hasMore,
                    loadingMore: transactionProvider.transactionPaging.loadingMore,
                    onLoadMore: transactionProvider.loadMoreTransactions,
                    itemBuilder: (context, index) => TransactionWidget(
                        transactionModel:
                            transactionProvider.transactionList![index]))
                      : const NoDataScreen(icon: Icons.receipt_long_outlined)
                  : const AppLoading(),
            ),
          ],
        );
      }),
    );
  }
}

class TransactionTypeButton extends StatelessWidget {
  final String text;
  final int index;
  const TransactionTypeButton({
    Key? key,
    required this.text,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.space4,
            vertical: Dimensions.space12),
        child: InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radiusPill),
          onTap: () {
            Provider.of<TransactionProvider>(context, listen: false)
                .setIndex(context, index);
          },
          child: Consumer<TransactionProvider>(
            builder: (context, transactionProvider, child) {
              final bool selected = transactionProvider.transactionTypeIndex == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.space20,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).primaryColor
                      : ColorResources.surface(context),
                  borderRadius: BorderRadius.circular(Dimensions.radiusPill),
                  border: Border.all(
                      color: selected
                          ? Theme.of(context).primaryColor
                          : ColorResources.border(context)),
                ),
                child: Text(getTranslated(text, context) ?? text,
                    style: (selected ? robotoMedium : robotoRegular).copyWith(
                        color: selected
                            ? Colors.white
                            : ColorResources.textPrimary(context))),
              );
            },
          ),
        ),
      ),
    );
  }
}
