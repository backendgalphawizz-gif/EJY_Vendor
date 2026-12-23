import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:url_launcher/url_launcher.dart';

import 'custom_button.dart';

class ForceUpdateDialog extends StatefulWidget {
  final String storeUrl;
  const ForceUpdateDialog({Key? key, required this.storeUrl}) : super(key: key);

  @override
  State<ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<ForceUpdateDialog> {
  bool _isLoading = false;

  Future<void> _onUpdatePressed() async {
    setState(() => _isLoading = true);
    try {
      if (Platform.isAndroid) {
        AppUpdateResult result;
        try {
          result = await InAppUpdate.performImmediateUpdate();
        } catch (_) {
          result = AppUpdateResult.inAppUpdateFailed;
        }
        if (result == AppUpdateResult.inAppUpdateFailed) {
          await _openStore();
        }
      } else {
        await _openStore();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openStore() async {
    try {
      await launchUrl(Uri.parse(widget.storeUrl),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Unable to open store: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
        insetPadding: const EdgeInsets.all(Dimensions.space24),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Dimensions.space24,
                Dimensions.space24, Dimensions.space24, Dimensions.space20),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(Dimensions.space16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.system_update_rounded,
                      size: 40, color: Theme.of(context).primaryColor),
                ),
                const SizedBox(height: Dimensions.space16),
                Text(
                  'Update Available',
                  textAlign: TextAlign.center,
                  style: ubuntuTitle.copyWith(
                    fontSize: Dimensions.fontSizeExtraLargeTwenty - 2,
                    color: ColorResources.textPrimary(context),
                  ),
                ),
                const SizedBox(height: Dimensions.space12),
                Text(
                  'A new version of the app is available. Please update to continue using the app.',
                  textAlign: TextAlign.center,
                  style: ubuntuBody.copyWith(
                    fontSize: Dimensions.fontSizeDefault + 1,
                    color: ColorResources.textSecondary(context),
                  ),
                ),
                const SizedBox(height: Dimensions.space20),
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    btnTxt: 'Update Now',
                    isLoading: _isLoading,
                    onTap: _onUpdatePressed,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
