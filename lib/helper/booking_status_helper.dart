import 'package:flutter/material.dart';

class BookingStatusStyle {
  final String label;
  final Color color;
  final Color backgroundColor;

  const BookingStatusStyle({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });
}

class BookingStatusHelper {
  static int normalizeCode(dynamic raw) {
    if (raw == null) return 0;
    if (raw is int) return raw;

    final value = raw.toString().trim().toLowerCase();
    if (value.isEmpty || value == 'null') return 0;

    final asInt = int.tryParse(value);
    if (asInt != null) return asInt;

    switch (value) {
      case 'pending':
        return 0;
      case 'confirm':
      case 'confirmed':
      case 'accepted':
        return 1;
      case 'completed':
      case 'complete':
        return 2;
      case 'cancelled':
      case 'canceled':
        return 4;
      default:
        return 0;
    }
  }

  static bool isPending(dynamic status) => normalizeCode(status) == 0;

  static bool isConfirmed(dynamic status) => normalizeCode(status) == 1;

  static bool isCompleted(dynamic status) => normalizeCode(status) == 2;

  static bool isCancelled(dynamic status) {
    final code = normalizeCode(status);
    return code == 3 || code == 4;
  }

  static bool isTerminal(dynamic status) =>
      isCompleted(status) || isCancelled(status);

  static String labelFor(dynamic status) {
    switch (normalizeCode(status)) {
      case 1:
        return 'Confirm';
      case 2:
        return 'Completed';
      case 3:
      case 4:
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  static BookingStatusStyle styleFor(dynamic status) {
    switch (normalizeCode(status)) {
      case 1:
        return BookingStatusStyle(
          label: 'Confirm',
          color: Colors.green,
          backgroundColor: Colors.green.withOpacity(0.12),
        );
      case 2:
        return BookingStatusStyle(
          label: 'Completed',
          color: Colors.blue,
          backgroundColor: Colors.blue.withOpacity(0.12),
        );
      case 3:
      case 4:
        return BookingStatusStyle(
          label: 'Cancelled',
          color: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.12),
        );
      default:
        return BookingStatusStyle(
          label: 'Pending',
          color: Colors.orange,
          backgroundColor: Colors.orange.withOpacity(0.12),
        );
    }
  }
}
