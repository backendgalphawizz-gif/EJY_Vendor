
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/bank_info_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/app_loading.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/screens/bank_info/bank_editing_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/bank_info/widget/bank_info_widget.dart';

class BankInfoView extends StatefulWidget {
  const BankInfoView({Key? key}) : super(key: key);

  @override
  State<BankInfoView> createState() => _BankInfoViewState();
}

class _BankInfoViewState extends State<BankInfoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BankInfoProvider>(context, listen: false).getBankInfo(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getHomeBg(context),
      appBar: CustomAppBar(title:getTranslated('bank_info', context), isBackButtonExist: true,),
        body: Consumer<BankInfoProvider>(
          builder: (context, bankProvider, child) {
            if (bankProvider.bankInfo == null) {
              return const AppLoading();
            }
            String name = bankProvider.bankInfo!.holderName?? '';
            String bank = bankProvider.bankInfo!.bankName?? '';
            String branch = bankProvider.bankInfo!.branch?? '';
            String accountNo = bankProvider.bankInfo!.accountNo?? '';
            String ifsc = bankProvider.bankInfo!.ifsc?? '';
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Dimensions.space16, Dimensions.space16, Dimensions.space16, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(getTranslated('bank_info', context)!,
                                  style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context))),
                            ),
                            TextButton.icon(
                              onPressed: ()=>Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => BankEditingScreen(sellerModel: bankProvider.bankInfo))),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(getTranslated('edit_info', context)!, style: robotoMedium),
                            ),
                          ],
                        ),
                      ),
                      BankInfoWidget(name: name,bank: bank,branch: branch,accountNo: accountNo,ifsc: ifsc,),
                    ],
                  ),
                ),
              ),
            );
          }
        ));
  }
}


