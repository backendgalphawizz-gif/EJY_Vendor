import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class OtpResendTimer extends StatefulWidget {
  final int sessionId;
  final int initialSeconds;
  final bool isLoading;
  final Future<void> Function()? onResend;

  const OtpResendTimer({
    Key? key,
    required this.sessionId,
    this.initialSeconds = 60,
    this.isLoading = false,
    this.onResend,
  }) : super(key: key);

  @override
  State<OtpResendTimer> createState() => _OtpResendTimerState();
}

class _OtpResendTimerState extends State<OtpResendTimer> {
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _remainingSeconds =
        widget.initialSeconds > 0 ? widget.initialSeconds : 60;
    _startTimer();
  }

  @override
  void didUpdateWidget(OtpResendTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionId != widget.sessionId) {
      _remainingSeconds =
          widget.initialSeconds > 0 ? widget.initialSeconds : 60;
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _remainingSeconds <= 0 && !widget.isLoading;

    return Column(
      children: [
        Text(
          getTranslated('i_didnt_receive_the_code', context) ?? '',
          style: robotoRegular.copyWith(
              color: ColorResources.textSecondary(context)),
        ),
        const SizedBox(height: Dimensions.space4),
        InkWell(
          onTap: canResend ? () => widget.onResend?.call() : null,
          borderRadius: BorderRadius.circular(Dimensions.radiusPill),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.space12, vertical: Dimensions.space8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _remainingSeconds > 0
                      ? Icons.timer_outlined
                      : Icons.refresh_rounded,
                  size: 16,
                  color: _remainingSeconds > 0
                      ? ColorResources.textSecondary(context)
                      : Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  _remainingSeconds > 0
                      ? 'Resend OTP in ${_remainingSeconds}s'
                      : getTranslated('resend_code', context) ?? 'Resend OTP',
                  style: robotoMedium.copyWith(
                    color: _remainingSeconds > 0
                        ? ColorResources.textSecondary(context)
                        : Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
