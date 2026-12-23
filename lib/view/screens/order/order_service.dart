import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';

import '../../../data/model/response/order_model.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService(context) => _instance;

  OrderService._internal();

  final _orderCheckController = StreamController<bool>.broadcast();
  Stream<bool> get orderCheckStream => _orderCheckController.stream;
  Timer? _timer;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    _timer = Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        final ctx = Get.context;
        if (ctx == null) return;

        final List<Order>? orderList =
            Provider.of<OrderProvider>(ctx, listen: false).orderModel?.orders;
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final int previous = prefs.getInt('ordersList') ?? 0;
        final int length = orderList?.length ?? 0;
        if (length > previous) {
          await prefs.setInt('ordersList', length);
          if (!_orderCheckController.isClosed) {
            _orderCheckController.add(true);
          }
        } else if (!_orderCheckController.isClosed) {
          _orderCheckController.add(false);
        }
      } catch (e) {
        if (kDebugMode) {
          print('OrderService check skipped: $e');
        }
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  void dispose() {
    stop();
    if (!_orderCheckController.isClosed) {
      _orderCheckController.close();
    }
  }
}
