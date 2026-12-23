import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class AppErrorState extends StatelessWidget {
  final String title;
  final String? message;
  final String retryText;
  final VoidCallback? onRetry;
  final IconData icon;

  const AppErrorState({
    Key? key,
    this.title = 'Something went wrong',
    this.message,
    this.retryText = 'Try again',
    this.onRetry,
    this.icon = Icons.cloud_off_rounded,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: ColorResources.danger.withOpacity(.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: ColorResources.danger),
            ),
            const SizedBox(height: Dimensions.space16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: ubuntuTitle.copyWith(
                  color: ColorResources.textPrimary(context)),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: Dimensions.space8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: ubuntuBody.copyWith(
                    color: ColorResources.textSecondary(context)),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: Dimensions.space20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(retryText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
