import 'dart:async';

/// Broadcasts when booking list should reload (e.g. FCM booking notification).
class BookingRefreshNotifier {
  BookingRefreshNotifier._();

  static final StreamController<void> _controller =
      StreamController<void>.broadcast();

  static Stream<void> get stream => _controller.stream;

  static void notify() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }
}
