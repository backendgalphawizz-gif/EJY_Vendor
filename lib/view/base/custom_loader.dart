
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';


class CustomLoader extends StatelessWidget {
  final double height;
  const CustomLoader({Key? key, this.height = 1200}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height < 0 ? 200 : height,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
                height: 72,width: 72, decoration: BoxDecoration(
                color: ColorResources.surface(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                boxShadow: ThemeShadow.card(context),
                border: Border.all(color: ColorResources.border(context)),
            ),
                child: Center(
                  child: SpinKitFadingCircle(
                    color: Theme.of(context).primaryColor,
                    size: 36.0,
                  ),
                )),
          ),
        ],
      ),
    );
  }
}
