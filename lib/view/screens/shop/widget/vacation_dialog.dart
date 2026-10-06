
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';
import 'package:sixvalley_vendor_app/view/screens/shop/widget/vacation_calender.dart';


class VacationDialog extends StatelessWidget {
  final String icon;
  final String? title;
  final TextEditingController vacationNote;
  final Function onYesPressed;


  final TextEditingController? note;
  const VacationDialog({Key? key, required this.icon, this.title, required this.vacationNote, required this.onYesPressed, this.note,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Consumer<ShopProvider>(
          builder: (context, shop,_) {
            return ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Dimensions.space24),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(Dimensions.space8),
                        decoration: BoxDecoration(
                          color: ColorResources.primaryTint(context),
                          borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                        ),
                        child: Icon(Icons.beach_access_outlined, size: 20, color: Theme.of(context).primaryColor),
                      ),
                      const SizedBox(width: Dimensions.space12),
                      Expanded(
                        child: Text(getTranslated('please_select_vacation_date_range', context)!,
                            style: ubuntuTitle.copyWith(fontSize: 15, color: ColorResources.textPrimary(context))),
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimensions.space16),
                  Material(
                    color: ColorResources.primaryTint(context),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      onTap: ()=> showDialog(context: context, builder: (_)=> const VacationCalender()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical : Dimensions.space12, horizontal: Dimensions.space16),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 16, color: Theme.of(context).primaryColor),
                            const SizedBox(width: Dimensions.space8),
                            Flexible(child: Text(shop.startDate, style: robotoMedium.copyWith(color: ColorResources.textPrimary(context)))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.space8),
                              child: Icon(Icons.arrow_forward_rounded,size: 18,
                                  color:  Theme.of(context).primaryColor),
                            ),
                            Flexible(child: Text(shop.endDate, style: robotoMedium.copyWith(color: ColorResources.textPrimary(context)))),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: Dimensions.space20),

                  Text(getTranslated('vacation_note', context)!,
                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall + 1, color: ColorResources.textSecondary(context))),
                  const SizedBox(height: Dimensions.space8),
                  CustomTextField(border: true,
                    hintText: 'note',
                    maxLine: 2,
                    controller: vacationNote,
                  ),

                  const SizedBox(height: Dimensions.space24),

                  Row(children: [
                    Expanded(child: CustomButton(
                      btnTxt: getTranslated('no',context),
                      isOutlined: true,
                      backgroundColor: ColorResources.textSecondary(context),
                      onTap: () => Navigator.pop(context),
                    )),
                    const SizedBox(width: Dimensions.space12),
                    Expanded(child: CustomButton(
                      btnTxt: getTranslated('yes',context),
                      onTap: () =>  onYesPressed(),
                    )),

                  ])
                ]),
              ),
            );
          }
        ));
  }
}