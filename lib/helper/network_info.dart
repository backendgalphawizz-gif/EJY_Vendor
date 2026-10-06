import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';

class NetworkInfo {
  final Connectivity connectivity;
  NetworkInfo(this.connectivity);

  Future<bool> get isConnected async {
    ConnectivityResult result = await connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  static void checkConnectivity(BuildContext context) {
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      try {
        final splash = Provider.of<SplashProvider>(context, listen: false);
        if (splash.firstTimeConnectionCheck) {
          splash.setFirstTimeConnectionCheck(false);
          return;
        }
        final bool isNotConnected = result == ConnectivityResult.none;
        if (!isNotConnected) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
        final message = isNotConnected
            ? (getTranslated('no_connection', context) ?? 'No connection')
            : (getTranslated('connected', context) ?? 'Connected');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: isNotConnected ? Colors.red : Colors.green,
          duration: Duration(seconds: isNotConnected ? 3 : 2),
          content: Text(message, textAlign: TextAlign.center),
        ));
      } catch (_) {
        // Ignore if context is not ready / disposed.
      }
    });
  }
}
