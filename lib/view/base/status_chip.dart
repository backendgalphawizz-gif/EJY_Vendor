import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;

  const StatusChip({
    Key? key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
  }) : super(key: key);

  factory StatusChip.booking(
    dynamic status, {
    Key? key,
    String? statusLabel,
  }) {
    final style = BookingStatusHelper.styleFor(
      status,
      statusLabel: statusLabel,
    );
    return StatusChip(
      key: key,
      label: style.label,
      color: style.color,
      backgroundColor: style.backgroundColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withOpacity(.12),
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: ubuntuLabel.copyWith(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
