import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/login_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).clearLoginErrorMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AuthProvider>(context, listen: false).isActiveRememberMe;
    return Scaffold(
      body: Consumer<AuthProvider>(builder: (context, auth, child) {
        return SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Dimensions.maxContentWidth),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: Dimensions.space32, bottom: Dimensions.space24),
                      child: Center(
                        child: Column(
                          children: [
                            Hero(
                                tag: 'logo',
                                child: Container(
                                  padding:
                                      const EdgeInsets.all(Dimensions.space12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusExtraLarge),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withOpacity(.10),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Image.asset(Images.logo, width: 72),
                                )),
                            const SizedBox(height: Dimensions.space16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(getTranslated('seller', context)!,
                                    style: ubuntuHeading.copyWith(
                                        color: ColorResources.textPrimary(
                                            context))),
                                const SizedBox(width: Dimensions.space4 + 2),
                                Text(getTranslated('app', context)!,
                                    style: ubuntuHeading.copyWith(
                                        color:
                                            Theme.of(context).primaryColor)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),

                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeLarge),
                        child: Text(getTranslated('login', context)!,
                            style: ubuntuHeadingLarge.copyWith(
                                color: ColorResources.textPrimary(context)))),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          Dimensions.paddingSizeLarge,
                          Dimensions.space4,
                          Dimensions.paddingSizeLarge,
                          Dimensions.space24),
                      child: Text(
                          getTranslated(
                              'manage_your_business_from_app', context)!,
                          style: ubuntuBody.copyWith(
                              color: ColorResources.textSecondary(context))),
                    ),

                    const SignInWidget()
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
