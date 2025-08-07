import 'dart:async';

// External packages
import 'package:dio/dio.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ChatPageController extends GetxController {
  static ChatPageController get to => Get.find();

  final _retrofitClient = RetrofitClient(Dio());
  List<Like> matchingList = [];
  int newMessageCount = 0;
  String? focusedChannelId;

  // Matching list
  Future<void> fetchMatchingList() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    await _retrofitClient.fetchMatchingList(token).then((httpResponse) {
      matchingList.clear();
      matchingList.addAll(httpResponse.data);
      update();
    }).catchError((obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchMatchingList', obj: obj);
    });
  }

  Future<void> deleteMatchingItem(int index) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.deleteMatchingItem(token, matchingList[index].id).then((_) {
      matchingList.removeAt(index);
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteMatchingItem', obj: obj);
    });
  }

  // Stream Chat
  int? findPartnerId(Channel channel) {
    final members = channel.extraData["chatMembers"] ?? [];
    final memberIdsDynamic = tryCast<List<dynamic>>(members) ?? [];
    final memberIds = List<String>.from(memberIdsDynamic);
    final myId = UserInfoService.to.user.value.id!.toString();
    final partnerId =
        memberIds.firstWhereOrNull((memberId) => memberId != myId);
    if (partnerId == null) return null;
    return int.parse(partnerId);
  }

  void onTapChannelAvatar(Channel channel) async {
    HapticFeedback.selectionClick();
    final userId = findPartnerId(channel);
    if (userId == null) return;
    final user = await UserInfoService.to.lookupUserInfo(userId);
    if (user != null) {
      SharedWidgets.onTapProfileImage(user: user);
    }
  }

  T? tryCast<T>(dynamic object) => object is T ? object : null;
}
