import 'dart:async';
import 'package:flint/services/chat_service.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/views/shared_widgets.dart';
// Controllers
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../services/iap_service.dart';
import '../strings.dart';


class RandomChatPageController extends GetxController {
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  bool expired = false;

  Future<void> onEnterChannel() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.onEnterChannel(token).then((httpResponse) async {
      _logger.i(httpResponse);
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'onEnterChannel', obj: obj);
    });
  }

  Future<void> requestProfileExchange({required String channelId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.requestProfileExchange(token, channelId).then((httpResponse) async {
      final stone = httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
      EventService.to.logEvent(type: EventLogType.ranchat_profile_open_sent);
      _logger.i(httpResponse);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'requestProfileExchange', obj: obj);
    });
  }

  Future<void> replyToProfileExchangeRequest({required String channelId, required bool accept}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final String reply = accept ? 'Y' : 'N';

    await _retrofitClient.replyToProfileExchangeRequest(token, channelId, reply).then((httpResponse) async {
      _logger.i(httpResponse);
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'replyToProfileExchangeRequest', obj: obj);
    });
  }

  Future<void> requestOpenChat({required String channelId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.requestOpenChat(token, channelId).then((httpResponse) async {
      final stone = httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
      EventService.to.logEvent(type: EventLogType.ranchat_chat_open_sent);
      _logger.i(httpResponse);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'requestOpenChat', obj: obj);
    });
  }

  Future<void> replyToOpenChatRequest({required String channelId, required bool accept}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final String reply = accept ? 'Y' : 'N';

    await _retrofitClient.replyToOpenChatRequest(token, channelId, reply).then((httpResponse) async {
      _logger.i(httpResponse);
      if (httpResponse.data != null) {
        ChatService.to.handleData(httpResponse.data!);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'replyToOpenChatRequest', obj: obj);
    });
  }

  Future<void> extendTime() async {
    if (expired) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.timeExtensionNotAllowed);
      return;
    }

    final token = UserInfoService.to.findToken();
    await _retrofitClient.extendTime(token!).then((httpResponse) async {
      ChatService.to.expireAt = httpResponse.data;
      ChatService.to.update();

      final stone = httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'extendTime', obj: obj);
    });
  }
}