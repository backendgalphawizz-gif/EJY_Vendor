import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class BankInfoWidget extends StatelessWidget {
  final String? name;
  final String? bank;
  final String? branch;
  final String? accountNo;
  final String? ifsc;
  const BankInfoWidget({Key? key, this.name, this.bank, this.branch, this.accountNo, this.ifsc}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  const EdgeInsets.all(Dimensions.space16),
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
              right: -40,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 30,
              bottom: -60,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.space8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: CardItem(title: 'ac_holder', value: name, emphasize: true)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.space16),
                    child: Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(Dimensions.space8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.15),
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      ),
                      child: Image.asset(Images.bankInfo),
                    ),
                  )
                ],),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.space16),
                  child: Divider(color: Colors.white.withOpacity(.25), thickness: 1),
                ),

                CardItem(title: 'bank', value: bank),
                CardItem(title: 'branch', value: branch),
                CardItem(title: 'account_no' ,value: accountNo),
                if (ifsc != null && ifsc!.isNotEmpty)
                  CardItem(title: 'ifsc_code', value: ifsc),
                const SizedBox(height: Dimensions.space8),
              ],),
            ),
          ],
        ),),
    );
  }
}

class CardItem extends StatelessWidget {
  final String? title;
  final String? value;
  final bool emphasize;
  const CardItem({Key? key, this.title, this.value, this.emphasize = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  const EdgeInsets.fromLTRB(Dimensions.space16, Dimensions.space8,
          Dimensions.space16, Dimensions.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${getTranslated(title, context)}',
              style: ubuntuCaption.copyWith(color: Colors.white.withOpacity(.75))),
          const SizedBox(height: 2),
          Text(value!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (emphasize ? ubuntuTitle : robotoMedium).copyWith(
                  color: Colors.white, letterSpacing: emphasize ? 0 : .3)),
        ],
      ),
    );
  }
}
