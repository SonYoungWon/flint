import 'dart:async';
import 'package:flutter/cupertino.dart';
// UI
import 'package:flint/views/shared_app_bar/notification/notification_item.dart';
import 'package:flint/views/shared_widgets.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';


class NotificationPageController extends GetxController {
  static NotificationPageController get to => Get.find();
  static const int chunkSize = 30;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  final now = DateTime.now();
  late final _today = DateTime(now.year, now.month, now.day);
  late final _thisMonday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  late final _thisMonth = DateTime(now.year, now.month);
  List<Noti> notifications = [];
  int _currentPage = 0;
  int _nextPage = 0;
  bool hasToday = false;
  bool hasThisWeek = false;
  bool hasThisMonth = false;
  bool hasOlderMonth = false;

  void handleScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.85) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      fetchNotifications(page: _nextPage);
    }
  }

  Map prepareData(int index) {
    final notification = notifications[index];
    Map<String, String?> data = {};
    data['type'] = notification.data?['type'];
    data['postId'] = notification.data?['postId'];
    data['replyId'] = notification.data?['replyId'];
    data['action'] = notification.data?['action'];
    return data;
  }

  Future<void> fetchNotifications({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchNotifications(token, page, chunkSize).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) notifications.clear();
      if (httpResponse.data.content.isNotEmpty) {
        notifications.addAll(httpResponse.data.content);
        _nextPage++;
      }
      _setHeaderInfo();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchNotifications', obj: obj);
    });
  }

  Future<void> deleteNotification({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    final idToDelete = notifications[index].id;
    _retrofitClient.deleteNotification(token, idToDelete).then((httpResponse) {
      _logger.i(httpResponse);
      notifications.removeAt(index);
      _setHeaderInfo();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteNotification', obj: obj);
    });
  }

  void _setHeaderInfo() {
    hasToday = false;
    hasThisWeek = false;
    hasThisMonth = false;
    hasOlderMonth = false;

    for (int i = 0; i < notifications.length; i++) {
      notifications[i].hasHeader = false;
      notifications[i].headerType = null;

      if (!hasToday && _isToday(notifications[i].createdAt)) {
        hasToday = true;
        notifications[i].showElapsedTime = true;
        notifications[i].hasHeader = true;
        notifications[i].headerType = SectionHeaderType.today.name;
        continue;
      }
      // Display elapsed time for today's notifications, otherwise display date
      if (_isToday(notifications[i].createdAt)) {
        notifications[i].showElapsedTime = true;
        continue;
      }
      if (!hasThisWeek && !_isToday(notifications[i].createdAt) && _isThisWeek(notifications[i].createdAt)) {
        hasThisWeek = true;
        notifications[i].hasHeader = true;
        notifications[i].headerType = SectionHeaderType.thisWeek.name;
        continue;
      }
      if (!hasThisMonth && !_isThisWeek(notifications[i].createdAt) && _isThisMonth(notifications[i].createdAt)) {
        hasThisMonth = true;
        notifications[i].hasHeader = true;
        notifications[i].headerType = SectionHeaderType.thisMonth.name;
        continue;
      }
      if (!hasOlderMonth && !_isThisMonth(notifications[i].createdAt)) {
        hasOlderMonth = true;
        notifications[i].hasHeader = true;
        notifications[i].headerType = SectionHeaderType.olderMonth.name;
        continue;
      }
    }
  }

  bool _isToday(int milliseconds) {
    final timeStamp = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return timeStamp.isAfter(_today);
  }

  bool _isThisWeek(int milliseconds) {
    final timeStamp = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return timeStamp.isAfter(_thisMonday);
  }

  bool _isThisMonth(int milliseconds) {
    final timeStamp = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return timeStamp.isAfter(_thisMonth);
  }
}