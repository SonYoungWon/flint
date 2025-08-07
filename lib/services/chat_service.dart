import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/event_service.dart';
import 'package:flint/services/iap_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/utilities.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// External packages
import 'package:get/get.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../models/data_model.dart';
import '../services/rest_client.dart';
import '../strings.dart';
import '../views/chat/channel_page.dart';
import '../views/shared_widgets.dart';
// Controllers
import '../views/talk/random_chat_page.dart';
import 'error_logger.dart';

enum ChatStates {
  // Talk page state
  STANDBY,
  WAITING,
  MATCHED,
  ENTERED,

  // Ranchat page state
  PROFILE_OPEN_STANDBY,
  PROFILE_OPEN_SENT,
  PROFILE_OPEN_RECEIVED,
  PROFILE_OPEN_ACCEPTED,

  OPEN_CHAT_STANDBY,
  OPEN_CHAT_SENT,
  OPEN_CHAT_RECEIVED,
  OPEN_CHAT_ACCEPTED,

  // event
  FORCE_OUT,
}

enum ChannelType {
  plain,
  random,
}

class ChatService extends GetxController {
  static ChatService get to => Get.find();
  static const Duration pollingInterval = Duration(seconds: 1);

  final _retrofitClient = RetrofitClient(Dio());
  final _restClient = RestClient();
  final totalUnreadCount = 0.obs;
  final channelIdJustRead = ''.obs;
  final noShow = 0.obs;

  late final StreamChatClient client;
  String? currentChannelId;
  Channel? pushChannel;

  String lastStandbyState = '';
  String lastRoomState = '';

  ChatState? chatState;
  Timer? _pollingTimer;
  Timer? _expirationTimer;
  int? _expireAt;
  int? get expireAt => _expireAt;

  set expireAt(int? time) {
    _expireAt = time;
    _expirationTimer?.cancel();

    if (time != null) {
      final now = DateTime.now();
      final expireAt = DateTime.fromMillisecondsSinceEpoch(time);
      final notifyAt = expireAt.subtract(const Duration(seconds: 29));
      final duration = notifyAt.difference(now);
      if (!duration.isNegative) {
        _expirationTimer = Timer(duration, () {
          SharedWidgets.showSnackBar(
              Strings.expireSoonTitle, Strings.expireSoonContent);
        });
      }
    }
  }

  Future<Channel?> findChannelById(String channelId) async {
    debugPrint('channelId : $channelId');

    final filter = Filter.equal('id', channelId);
    final channels = await client
        .queryChannels(
          filter: filter,
        )
        .last;

    return channels.isEmpty ? null : channels.first;
  }

  Future<Channel?> findChannelByMember(String userId) async {
    final filter = Filter.equal(
        'members', [UserInfoService.to.user.value.id.toString(), userId]);
    final channels = await client
        .queryChannels(
          filter: filter,
        )
        .last;

    return channels.isEmpty ? null : channels.first;
  }

  Future<Channel?> openChat(int targetUserId) async {
    final token = UserInfoService.to.findToken() ?? '';

    final httpResponse = await _retrofitClient
        .openChannel(token, targetUserId)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'openChannel', obj: obj);
    });

    final stone =
        httpResponse.response.headers[UserInfoService.stoneKey]?.first;
    if (stone != null) {
      IapService.to.availableStone.value = int.parse(stone);
    }

    EventService.to.logEvent(type: EventLogType.open_chat);
    final channel = await findChannelById(httpResponse.data);
    return channel;
  }

  Future<OwnUser?> connectChatUser() async {
    final flintToken = UserInfoService.to.findToken() ?? '';
    String userId = '';
    String streamToken = '';

    await Future.wait<void>([
      _retrofitClient
          .fetchUserInfo(flintToken)
          .then((response) => userId = response.data.id.toString()),
      _retrofitClient
          .getStreamToken(flintToken)
          .then((response) => streamToken = response.data)
    ]);

    OwnUser? ownUser;
    try {
      ownUser = await client.connectUser(
        User(id: userId),
        streamToken,
      );
    } catch (error) {
      debugPrint('Connect chat user error : ${error.toString()}');
    }

    _markReadRandomChannels();

    if (ownUser != null) {
      totalUnreadCount.value = ownUser.totalUnreadCount;
    }

    return ownUser;
  }

  void _markReadRandomChannels() async {
    final typeFilter = Filter.equal('type', 'random');
    final memberFilter = Filter.in_(
      'members',
      [UserInfoService.to.user.value.id.toString()],
    );

    final filter = Filter.and([memberFilter, typeFilter]);

    try {
      final channels = await client
          .queryChannels(
            filter: filter,
            watch: false,
            state: true,
          )
          .last;
      for (var channel in channels) {
        channel.markRead();
      }
    } catch (error) {
      debugPrint('MarkRead error : ${error.toString()}');
    }
  }

  void enterChannel({
    required int partnerId,
    required String partnerImage,
    FlintUser? counterpart,
    int? matchingIndex,
  }) {
    int myId = UserInfoService.to.user.value.id ?? 0;

    Get.to(() => ChannelPage(
        myId: myId,
        partnerId: partnerId,
        profileImage: partnerImage,
        matchingIndex: matchingIndex));
  }

  void enterChannelRandom(
      {required ChannelType type,
      required Channel channel,
      FlintUser? counterpart,
      String? randomName}) {
    int partnerId = int.parse(channel.state?.members
            .firstWhere((member) =>
                member.userId != UserInfoService.to.user.value.id.toString())
            .userId ??
        '0');
    int myId = UserInfoService.to.user.value.id ?? 0;

    Get.to(() => RandomChatPage(
          channel: channel,
          partner: counterpart!,
          randomName: randomName!,
        ));
  }

  Future<void> banChatMember(
      {required int userId, bool? isUnban = false}) async {
    final myId = UserInfoService.to.user.value.id.toString();

    final filter = Filter.equal('members', [myId, userId.toString()]);
    final channels = await client
        .queryChannels(
          filter: filter,
          memberLimit: 2,
        )
        .last;

    if (channels.isEmpty) return;

    if (isUnban!) {
      channels.first.unbanMember(userId.toString());
      channels.first.unbanMember(myId);
    } else {
      channels.first.banMember(userId.toString(), {});
      channels.first.banMember(myId, {});
    }
  }

  Future<String> uploadImage(Uint8List imageBytes) async {
    debugPrint(
        'Upload image size : ${Utilities.formatBytes(imageBytes.lengthInBytes)}');

    final token = UserInfoService.to.findToken();
    final media = UploadMedia(
        contentType: 'image', ext: 'png', size: imageBytes.lengthInBytes);

    final httpResponse = await _retrofitClient.fetchS3Signature(token!, media);
    final Map<String, String> signature = Map.from(httpResponse.response.data);
    await _restClient.uploadFile(signature: signature, data: imageBytes);

    final hostSplits = signature['Host']!.split('.');
    final prefix = '${hostSplits[0]}.${hostSplits[1]}';
    final suffix = '${hostSplits[2]}.${hostSplits[3]}';
    final path = signature['key']!;
    final url = 'https://$prefix.ap-northeast-2.$suffix/$path';
    debugPrint('imageUrl : $url');
    return path;
  }

  Future<bool> reportChat(
      {required String type, required int reporteeId, String? imageUrl}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return false;

    final httpResponse = await _retrofitClient
        .reportChat(token, type, reporteeId, imageUrl ?? '')
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'reportChat', obj: obj);
    });

    return httpResponse.response.statusCode == 200;
  }

  // RandomChat
  void handleData(ChatState data) async {
    debugPrint('DATA : ${data.toString()}');

    // Matched
    if (data.standbyState == ChatStates.MATCHED.name &&
        chatState?.standbyState == ChatStates.WAITING.name) {
      EventService.to.logEvent(type: EventLogType.ranchat_match);
      SharedWidgets.showSnackBar(
          Strings.matchedPopupTitle, Strings.matchedSubtitle);
      IapService.to.checkAvailableStone();
    }

    // No show
    if (data.standbyState == ChatStates.STANDBY.name &&
        chatState?.standbyState == ChatStates.ENTERED.name &&
        expireAt == null) {
      noShow.value++;
    }

    // Force out
    if (data.standbyState == ChatStates.FORCE_OUT.name &&
        chatState?.standbyState == ChatStates.ENTERED.name) {
      SharedWidgets.showSnackBar(
          Strings.forceOutTitle, Strings.forceOutContent);
      finishRandomChat();
      Get.back();
    }

    // User did not enter
    if (data.standbyState == ChatStates.STANDBY.name &&
        chatState?.standbyState == ChatStates.MATCHED.name) {
      stopPolling();
    }

    // Save in case it has a new value
    if (expireAt != data.expireAt) {
      expireAt = data.expireAt;
      EventService.to.logEvent(type: EventLogType.ranchat_time_extended);
    }

    chatState = data;
    update();
  }

  /// Also used when logout
  void resetChatState() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.resetChatState(token).then((httpResponse) {
      chatState = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'resetChatState', obj: obj);
    });

    expireAt = null;
  }

  void pollChatStateIfNeeded() {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.chatState(token).then((httpResponse) {
      if (httpResponse.data.standbyState == ChatStates.STANDBY.name) {
        stopPolling();
      } else {
        pollChatState();
      }
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'pollChatStateIfNeeded', obj: obj);
    });
  }

  void pollChatState() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(pollingInterval, (Timer t) {
      fetchChatState();
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
  }

  void fetchChatState() {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.chatState(token).then((httpResponse) {
      handleData(httpResponse.data);
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchChatState', obj: obj);
    });
  }

  void finishRandomChat() async {
    final token = UserInfoService.to.findToken();
    await _retrofitClient.onOutChannel(token!);
    stopPolling();
    resetChatState();
  }

  Future<void> enterRandomChannel() async {
    // if (chatState?.channelId == null) return;
    // final channel = await findChannelById(chatState!.channelId!);
    // if (channel != null && chatState?.user != null) {
    //   enterChannel(
    //       type: ChannelType.random,
    //       channel: channel,
    //       counterpart: chatState?.user,
    //       randomName: chatState?.randomName);
    //   debugPrint('RANCHAT ID : ${channel.id}');
    // }
  }

  @override
  void onInit() async {
    client = StreamChatClient(
      Constants.chatAccessKey,
      logLevel: Level.SEVERE,
    );

    // To update tabBar badge
    client
        .on()
        .where((Event event) => event.totalUnreadCount != null)
        .listen((Event event) {
      if (event.totalUnreadCount != null) {
        //debugPrint('TotalUnreadCount : ${event.totalUnreadCount}');
        totalUnreadCount.value = event.totalUnreadCount!;
      }
    });

    // When new message comes, there will be a channel id of the new message in the event.unreadChannels
    // and setting Obx value of readEventChannelId to '' will update read count of all channels
    client
        .on()
        .where((Event event) => event.unreadChannels != null)
        .listen((Event event) {
      channelIdJustRead.value = '';
    });

    // client.on(
    //   EventType.messageNew,
    //   EventType.notificationMessageNew,
    // ).listen((event) {
    //   if (event.channelId == currentChannelId) {
    //     debugPrint('Got message from current channel');
    //     return;
    //   }
    //   debugPrint('Got message from another channel');
    //   //_showLocalNotification(event, client.state.currentUser!.id, context);
    // });

    super.onInit();
  }
}
