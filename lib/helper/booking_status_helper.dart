import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';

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
  static const int pending = 0;
  static const int confirmed = 1;
  static const int completed = 2;
  static const int rescheduled = 3;
  static const int cancelled = 4;
  static const int onTheWay = 5;
  static const int started = 6;

  static const List<int> primaryFlowOrder = [
    confirmed,
    onTheWay,
    started,
    completed,
  ];

  static int normalizeCode(dynamic raw) {
    if (raw == null) return pending;
    if (raw is int) return raw;

    final value = raw.toString().trim().toLowerCase();
    if (value.isEmpty || value == 'null') return pending;

    final asInt = int.tryParse(value);
    if (asInt != null) return asInt;

    switch (value) {
      case 'pending':
        return pending;
      case 'confirm':
      case 'confirmed':
      case 'accepted':
        return confirmed;
      case 'completed':
      case 'complete':
        return completed;
      case 'rescheduled':
        return rescheduled;
      case 'cancelled':
      case 'canceled':
        return cancelled;
      case 'on the way':
      case 'on_the_way':
      case 'ontheway':
        return onTheWay;
      case 'started':
      case 'start':
        return started;
      default:
        return pending;
    }
  }

  static bool isPending(dynamic status) => normalizeCode(status) == pending;

  static bool isConfirmed(dynamic status) => normalizeCode(status) == confirmed;

  static bool isCompleted(dynamic status) => normalizeCode(status) == completed;

  static bool isRescheduled(dynamic status) =>
      normalizeCode(status) == rescheduled;

  static bool isCancelled(dynamic status) => normalizeCode(status) == cancelled;

  static bool isOnTheWay(dynamic status) => normalizeCode(status) == onTheWay;

  static bool isStarted(dynamic status) => normalizeCode(status) == started;

  static bool isTerminal(dynamic status) =>
      isCompleted(status) || isCancelled(status);

  static String labelFor(dynamic status) {
    switch (normalizeCode(status)) {
      case confirmed:
        return 'Confirmed';
      case completed:
        return 'Completed';
      case rescheduled:
        return 'Rescheduled';
      case cancelled:
        return 'Cancelled';
      case onTheWay:
        return 'On The Way';
      case started:
        return 'Started';
      default:
        return 'Pending';
    }
  }

  static String actionLabelFor(int statusCode, {required int currentStatus}) {
    switch (statusCode) {
      case 1:
        return 'Accept';
      case 4:
        return isPending(currentStatus) || isRescheduled(currentStatus)
            ? 'Reject'
            : 'Cancel';
      case 5:
        return 'On The Way';
      case 6:
        return 'Start Service';
      case 2:
        return 'Complete Service';
      default:
        return labelFor(statusCode);
    }
  }

  static String confirmTitleFor(int statusCode, {required int currentStatus}) {
    switch (statusCode) {
      case 1:
        return 'Accept Booking';
      case 4:
        return isPending(currentStatus) || isRescheduled(currentStatus)
            ? 'Reject Booking'
            : 'Cancel Booking';
      case 5:
        return 'On The Way';
      case 6:
        return 'Start Service';
      case 2:
        return 'Complete Service';
      default:
        return 'Update Booking';
    }
  }

  static String confirmMessageFor(int statusCode) {
    switch (statusCode) {
      case 1:
        return 'Are you sure you want to accept this booking?';
      case 4:
        return 'Are you sure you want to cancel this booking?';
      case 5:
        return 'Mark this booking as on the way?';
      case 6:
        return 'Mark this service as started?';
      case 2:
        return 'Mark this booking as completed?';
      default:
        return 'Apply this status change?';
    }
  }

  /// Complete is only offered after the service has been started.
  static List<int> actionableStatuses(List<int> nextStatuses, int currentStatus) {
    if (isStarted(currentStatus)) return nextStatuses;
    return nextStatuses.where((code) => code != completed).toList();
  }

  /// Next step in Accept -> On The Way -> Start -> Complete, if allowed.
  static int? primaryNextStatus(List<int> nextStatuses) {
    for (final code in primaryFlowOrder) {
      if (nextStatuses.contains(code)) return code;
    }
    return null;
  }

  static List<int> sortActionsForDisplay(
    List<int> nextStatuses,
    int currentStatus,
  ) {
    final primary = primaryNextStatus(nextStatuses);
    final others = nextStatuses.where((c) => c != cancelled).toList();
    others.sort((a, b) {
      final ai = primaryFlowOrder.indexOf(a);
      final bi = primaryFlowOrder.indexOf(b);
      if (ai == -1 && bi == -1) return a.compareTo(b);
      if (ai == -1) return 1;
      if (bi == -1) return -1;
      return ai.compareTo(bi);
    });
    if (primary != null) {
      others.remove(primary);
      others.insert(0, primary);
    }
    if (nextStatuses.contains(cancelled)) {
      others.add(cancelled);
    }
    return others;
  }

  static BookingStatusStyle styleFor(
    dynamic status, {
    String? statusLabel,
  }) {
    final code = normalizeCode(status);
    final label = (statusLabel != null && statusLabel.trim().isNotEmpty)
        ? statusLabel.trim()
        : labelFor(code);

    Color color;
    switch (code) {
      case confirmed:
        color = ColorResources.warning;
        break;
      case completed:
        color = ColorResources.success;
        break;
      case cancelled:
        color = ColorResources.danger;
        break;
      case onTheWay:
        color = const Color(0xFF7B1FA2);
        break;
      case started:
        color = const Color(0xFF00695C);
        break;
      case rescheduled:
        color = ColorResources.info;
        break;
      default:
        color = ColorResources.info;
    }

    return BookingStatusStyle(
      label: label,
      color: color,
      backgroundColor: color.withOpacity(0.12),
    );
  }
}
