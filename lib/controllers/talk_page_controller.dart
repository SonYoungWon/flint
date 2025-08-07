import 'dart:async';
import 'package:flint/views/shared_widgets.dart';
// Controllers
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import '../services/chat_service.dart';
import '../services/event_service.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';


class TalkPageController extends GetxController {
  static TalkPageController get to => Get.find();

  static const _notificationPollingInterval = Duration(seconds: 20);

  final _logger = Logger();
  final _retrofitClient = RetrofitClient(Dio());
  bool hasNewNoti = false;
  Timer? _timer;


  void _checkNewNotification() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final httpResponseNoti = await _retrofitClient.hasNewNotification(token);
    hasNewNoti = httpResponseNoti.data;
    update();
  }

  void watchNewNotification() {
    _timer?.cancel();
    _timer = Timer.periodic(_notificationPollingInterval, (_) {
      _checkNewNotification();
    });
  }

  Future<void> tryMatch() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.tryMatch(token).then((httpResponse) async {
      _logger.i(httpResponse);
      EventService.to.logEvent(type: EventLogType.ranchat_enqueue);
      ChatService.to.pollChatState();
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'tryMatch', obj: obj);
    });
  }

  Future<void> tryExpressMatch() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.tryExpressMatch(token).then((httpResponse) async {
      _logger.i(httpResponse);
      EventService.to.logEvent(type: EventLogType.ranchat_enqueue_express);
      ChatService.to.pollChatState();
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'tryExpressMatch', obj: obj);
    });
  }

  Future<void> cancelWaiting() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.cancelWaiting(token).then((httpResponse) async {
      _logger.i(httpResponse);
      EventService.to.logEvent(type: EventLogType.ranchat_cancel);
      ChatService.to.stopPolling();
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'cancelWaiting', obj: obj);
    });
  }

  Future<List<String>> fetchRandomProfileImages({required int count}) async {
    final token = UserInfoService.to.findToken();
    final httpResponse = await _retrofitClient.randomProfileImages(token!, count);
    return httpResponse.data;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}