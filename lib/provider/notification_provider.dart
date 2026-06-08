import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/notification_model.dart';
import 'package:sixvalley_vendor_app/data/repository/notification_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepo? notificationRepo;

  NotificationProvider({required this.notificationRepo});

  NotificationModel? _notificationModel;
  NotificationModel? get notificationModel => _notificationModel;

  final List<NotificationItem> _notificationList = [];
  List<NotificationItem> get notificationList => _notificationList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCountLoading = false;
  bool get isCountLoading => _isCountLoading;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  int get totalCount => _notificationModel?.totalSize ?? _notificationList.length;

  Future<void> getNotificationCount() async {
    _isCountLoading = true;
    notifyListeners();

    final ApiResponse apiResponse =
        await notificationRepo!.getNotificationCount();

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _unreadCount =
          NotificationCountModel.fromJson(apiResponse.response!.data).count;
    }

    _isCountLoading = false;
    notifyListeners();
  }

  Future<void> getNotificationList(
    BuildContext context,
    int offset, {
    bool reload = true,
    bool fetchCount = true,
  }) async {
    if (reload) {
      _notificationList.clear();
      _notificationModel = null;
    }
    _isLoading = true;
    notifyListeners();

    if (fetchCount && reload) {
      await getNotificationCount();
    }

    final ApiResponse apiResponse =
        await notificationRepo!.getNotificationList(offset);

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final body = apiResponse.response!.data;
      if (body is Map) {
        _notificationModel =
            NotificationModel.fromJson(Map<String, dynamic>.from(body));
        _notificationList.addAll(_notificationModel!.notifications);
      }
    } else {
      ApiChecker.checkApi(apiResponse);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshAll(BuildContext context) async {
    await getNotificationList(context, 1, reload: true, fetchCount: true);
  }

  Future<void> markAsSeen(BuildContext context, int index) async {
    final item = _notificationList[index];
    if (item.id == null || !item.isUnread) return;

    final ApiResponse apiResponse =
        await notificationRepo!.markAsSeen(item.id!);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _notificationList[index] = item.copyWith(isSeen: 1);
      if (_unreadCount > 0) {
        _unreadCount--;
      }
      notifyListeners();
      await getNotificationCount();
    }
  }
}
