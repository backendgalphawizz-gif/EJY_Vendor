
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_button.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class SignOutConfirmationDialog extends StatelessWidget {
  final bool isDelete;
  const SignOutConfirmationDialog({Key? key, this.isDelete = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ColorResources.surface(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Dimensions.space24, Dimensions.space32, Dimensions.space24, Dimensions.space24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(Dimensions.space16),
                  decoration: BoxDecoration(
                    color: ColorResources.danger.withOpacity(.10),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(Images.logOutIcon),
                ),
                const SizedBox(height: Dimensions.space16),

                Text(isDelete? getTranslated('want_to_delete_account', context)!:
                getTranslated('want_to_sign_out', context)!,
                    style: ubuntuTitle.copyWith(color: ColorResources.textPrimary(context)),
                    textAlign: TextAlign.center),
                const SizedBox(height: Dimensions.space24),

                Row(children: [
                  Expanded(
                    child: CustomButton(
                      btnTxt: getTranslated('no', context),
                      isOutlined: true,
                      backgroundColor: ColorResources.textSecondary(context),
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: Dimensions.space12),
                  Expanded(
                    child: CustomButton(
                      btnTxt: getTranslated('yes', context),
                      backgroundColor: ColorResources.danger,
                      fontColor: Colors.white,
                      isColor: true,
                      onTap: ()  {

                        if(isDelete){
                          Provider.of<ProfileProvider>(context, listen: false).deleteCustomerAccount(context).then((condition) {
                            if(condition.response!.statusCode == 200){
                              Navigator.pop(context);
                              Provider.of<AuthProvider>(context,listen: false).clearSharedData();
                              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const AuthScreen()), (route) => false);
                            }

                          });
                        }
                        else{
                          Provider.of<AuthProvider>(context, listen: false).clearSharedData();
                          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const AuthScreen()), (route) => false);
                          // Provider.of<AuthProvider>(context, listen: false).clearSharedData().then((condition) {
                          //   Navigator.pop(context);
                          //   Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => AuthScreen()), (route) => false);
                          // });
                        }

                      },
                    ),
                  ),
                ]),
              ]),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: ColorResources.textSecondary(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
