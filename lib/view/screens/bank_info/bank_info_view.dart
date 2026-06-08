
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/bank_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/theme_provider.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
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
      appBar: CustomAppBar(title:getTranslated('bank_info', context), isBackButtonExist: true,),
        body: Consumer<BankInfoProvider>(
          builder: (context, bankProvider, child) {
            if (bankProvider.bankInfo == null) {
              return const Center(child: CircularProgressIndicator());
            }
            String name = bankProvider.bankInfo!.holderName?? '';
            String bank = bankProvider.bankInfo!.bankName?? '';
            String branch = bankProvider.bankInfo!.branch?? '';
            String accountNo = bankProvider.bankInfo!.accountNo?? '';
            String ifsc = bankProvider.bankInfo!.ifsc?? '';
            return Column(
              children: [
                GestureDetector(
                  onTap: ()=>Navigator.push(context,
                      MaterialPageRoute(builder: (_) => BankEditingScreen(sellerModel: bankProvider.bankInfo))),
                  child: Padding(
                    padding:  const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Text(getTranslated('edit_info', context)!, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge,
                          color: Provider.of<ThemeProvider>(context, listen: false).darkTheme?
                          Theme.of(context).hintColor: Theme.of(context).primaryColor)),
                      Icon(Icons.edit, color: Provider.of<ThemeProvider>(context, listen: false).darkTheme?
                      Theme.of(context).hintColor: Theme.of(context).primaryColor)
                    ],),
                  ),
                ),
                BankInfoWidget(name: name,bank: bank,branch: branch,accountNo: accountNo,ifsc: ifsc,),

              ],
            );
          }
        ));
  }
}


