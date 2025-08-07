import 'dart:async';

import "package:collection/collection.dart";
// External packages
import 'package:dio/dio.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../strings.dart';
import '../services/iap_service.dart';
import '../utilities.dart';
import 'chat_page_controller.dart';

class LikePageController extends GetxController {
  static LikePageController get to => Get.find();

  static const watchInterval = Duration(seconds: 30);
  static const int chunkSize = 30;
  final _retrofitClient = RetrofitClient(Dio());

  List<List<Like>> likeListReceived2d = [];
  List<List<Like>> likeListSent2d = [];
  List<List<ProfileOpenRequest>> anonymousListSent2d = [];
  List<List<ProfileOpenRequest>> anonymousListReceived2d = [];
  List<List<ProfileLookup>> profileLookupList2d = [];

  List<Like> likeListReceived = [];
  List<Like> likeListSent = [];
  List<ProfileOpenRequest> anonymousListSent = [];
  List<ProfileOpenRequest> anonymousListReceived = [];
  List<ProfileLookup> profileLookupList = [];
  Timer? _watchTimer;
  int currentTabIndex = 0;
  int likeCountSent = 0;
  int likeCountReceived = 0;
  int anonymousCountSent = 0;
  int anonymousCountReceived = 0;
  int profileLookupCount = 0;
  int _currentLikeListPageSent = 0;
  int _nextLikeListPageSent = 0;
  int _currentLikeListPageReceived = 0;
  int _nextLikeListPageReceived = 0;
  int _currentAnonymousSentPage = 0;
  int _nextAnonymousSentPage = 0;
  int _currentAnonymousReceivedPage = 0;
  int _nextAnonymousReceivedPage = 0;
  int _currentProfileLookupPage = 0;
  int _nextProfileLookupPage = 0;
  bool hasNewLike = false;
  bool hasNewProfileOpenRequest = false;
  bool hasNewProfileLookup = false;
  bool showAnonymousSent = false;
  bool showAnonymousReceived = false;

  // Likes
  Future<void> sendLike(
      {required int targetId,
      required String targetGender,
      required bool isPremium,
      String? message}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .sendLike(token, targetId, isPremium, message)
        .then((httpResponse) {
      SharedWidgets.showSnackBar(Strings.likeSentTitle, Strings.likeSentGuide);
      final stone =
          httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
      refreshLikeSent();
      EventService.to.logEvent(
          type: isPremium ? EventLogType.premium_friend : EventLogType.friend,
          params: {'targetGender': targetGender});
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'sendLike', obj: obj);
    });
  }

  Future<void> acceptLike({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    final likeIdToAccept = likeListReceived[index].id;
    _retrofitClient.acceptLike(token, likeIdToAccept).then((httpResponse) {
      likeListReceived.removeAt(index);
      _arrangeLikeListReceived2d();
      update();
      fetchLikeCountReceived();
      ChatPageController.to.fetchMatchingList();
      SharedWidgets.showSnackBar(
          Strings.acceptSuccessTitle, Strings.chatTabSubtitle);
      EventService.to.logEvent(type: EventLogType.match);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'acceptLike', obj: obj);
    });
  }

  Future<void> rejectLike({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    final likeIdToDelete = likeListReceived[index].id;
    _retrofitClient.rejectLike(token, likeIdToDelete).then((httpResponse) {
      likeListReceived.removeAt(index);
      _arrangeLikeListReceived2d();
      update();
      fetchLikeCountReceived();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'rejectLike', obj: obj);
    });
  }

  Future<void> deleteLikeSent({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    final likeIdToDelete = likeListSent[index].id;
    _retrofitClient.deleteLikeSent(token, likeIdToDelete).then((httpResponse) {
      likeListSent.removeAt(index);
      _arrangeLikeListSent2d();
      update();
      fetchLikeCountSent();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteLikeSent', obj: obj);
    });
  }

  Future<void> fetchLikeCountSent() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchLikeCountSent(token).then((httpResponse) {
      likeCountSent = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: '_fetchLikeCountSent', obj: obj);
    });
  }

  Future<void> fetchLikeCountReceived() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchLikeCount(token).then((httpResponse) {
      likeCountReceived = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: '_fetchLikeCountReceived', obj: obj);
    });
  }

  void _arrangeLikeListSent2d() {
    likeListSent2d.clear();
    final grouped = likeListSent.groupListsBy((item) {
      return Utilities.groupByDateFormatter
          .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));
    });
    for (final value in grouped.values) {
      likeListSent2d.addAll(value.slices(2));
    }
    if (likeListSent2d.isNotEmpty) {
      likeListSent2d.insert(0, []);
    }
  }

  Future<void> fetchLikeListSent({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchLikeListSent(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) likeListSent.clear();
      if (httpResponse.data.content.isNotEmpty) {
        likeListSent.addAll(httpResponse.data.content);
        _nextLikeListPageSent++;
      }
      _arrangeLikeListSent2d();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchLikeListSent', obj: obj);
    });
  }

  void _arrangeLikeListReceived2d() {
    likeListReceived2d.clear();
    final grouped = likeListReceived.groupListsBy((item) {
      return Utilities.groupByDateFormatter
          .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));
    });
    for (final value in grouped.values) {
      likeListReceived2d.addAll(value.slices(2));
    }
    if (likeListReceived2d.isNotEmpty) {
      likeListReceived2d.insert(0, []);
    }
  }

  Future<void> fetchLikeListReceived({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchLikeListReceived(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) likeListReceived.clear();
      if (httpResponse.data.content.isNotEmpty) {
        likeListReceived.addAll(httpResponse.data.content);
        _nextLikeListPageReceived++;
      }
      _arrangeLikeListReceived2d();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchLikeListReceived', obj: obj);
    });
  }

  // Profile open request
  Future<void> fetchAnonymousCountSent() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchProfileOpenRequestCountSent(token)
        .then((httpResponse) {
      anonymousCountSent = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchAnonymousCountSent', obj: obj);
    });
  }

  Future<void> fetchAnonymousCountReceived() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchProfileOpenRequestCountReceived(token)
        .then((httpResponse) {
      anonymousCountReceived = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger()
          .logError(methodName: 'fetchAnonymousCountReceived', obj: obj);
    });
  }

  void _arrangeAnonymousListSent2d() {
    anonymousListSent2d.clear();
    final grouped = anonymousListSent.groupListsBy((item) {
      return Utilities.groupByDateFormatter
          .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));
    });
    for (final value in grouped.values) {
      anonymousListSent2d.addAll(value.slices(2));
    }
    if (anonymousListSent2d.isNotEmpty) {
      anonymousListSent2d.insert(0, []);
    }
  }

  Future<void> fetchAnonymousListSent({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchProfileOpenRequestsSent(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) anonymousListSent.clear();
      if (httpResponse.data.content.isNotEmpty) {
        anonymousListSent.addAll(httpResponse.data.content);
        _nextAnonymousSentPage++;
      }
      _arrangeAnonymousListSent2d();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchAnonymousListSent', obj: obj);
    });
  }

  void _arrangeAnonymousListReceived2d() {
    anonymousListReceived2d.clear();
    final grouped = anonymousListReceived.groupListsBy((item) {
      return Utilities.groupByDateFormatter
          .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));
    });
    for (final value in grouped.values) {
      anonymousListReceived2d.addAll(value.slices(2));
    }
    if (anonymousListReceived2d.isNotEmpty) {
      anonymousListReceived2d.insert(0, []);
    }
  }

  Future<void> fetchAnonymousListReceived({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchProfileOpenRequestsReceived(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) anonymousListReceived.clear();
      if (httpResponse.data.content.isNotEmpty) {
        anonymousListReceived.addAll(httpResponse.data.content);
        _nextAnonymousReceivedPage++;
      }
      _arrangeAnonymousListReceived2d();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger()
          .logError(methodName: 'fetchAnonymousListReceived', obj: obj);
    });
  }

  Future<void> requestProfileOpen({
    required int targetId,
    required String randomName,
    int? postId,
  }) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .requestProfileOpen(token, targetId, postId ?? -1, randomName)
        .then((httpResponse) {
      final stone =
          httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
      SharedWidgets.showSnackBar(
          Strings.complete, Strings.requestProfileOpenSuccess);
      refreshAnonymousSent();
      EventService.to.logEvent(type: EventLogType.profile_open_request);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'requestProfileOpen', obj: obj);
    });
  }

  Future<void> acceptProfileOpenRequest({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .acceptProfileOpenRequest(token, anonymousListReceived[index].id)
        .then((httpResponse) {
      anonymousListReceived[index] = httpResponse.data;
      update();
      SharedWidgets.showSnackBar(
          Strings.success, Strings.profileOpenRequestAccepted);
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'acceptProfileOpenRequest', obj: obj);
    });
  }

  Future<void> deleteProfileOpenRequest(
      {required int index, required bool isSent}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .deleteProfileOpenRequest(
            token,
            isSent
                ? anonymousListSent[index].id
                : anonymousListReceived[index].id)
        .then((httpResponse) {
      isSent
          ? anonymousListSent.removeAt(index)
          : anonymousListReceived.removeAt(index);

      if (isSent) {
        _arrangeAnonymousListSent2d();
      } else {
        _arrangeAnonymousListReceived2d();
      }
      update();
      isSent ? fetchAnonymousCountSent() : fetchAnonymousCountReceived();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'deleteProfileOpenRequest', obj: obj);
    });
  }

  // Profile lookup list
  Future<void> fetchProfileLookupCount() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchProfileLookupCount(token).then((httpResponse) {
      profileLookupCount = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: '_fetchProfileLookupCount', obj: obj);
    });
  }

  void _arrangeProfileLookup2d() {
    profileLookupList2d.clear();
    final grouped = profileLookupList.groupListsBy((item) {
      return Utilities.groupByDateFormatter
          .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));
    });
    for (final value in grouped.values) {
      profileLookupList2d.addAll(value.slices(2));
    }
    if (profileLookupList2d.isNotEmpty) {
      profileLookupList2d.insert(0, []);
    }
  }

  Future<void> fetchProfileLookupList({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchProfileLookupList(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) profileLookupList.clear();
      if (httpResponse.data.content.isNotEmpty) {
        profileLookupList.addAll(httpResponse.data.content);
        _nextProfileLookupPage++;
      }
      _arrangeProfileLookup2d();
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchProfileLookupList', obj: obj);
    });
  }

  Future<void> deleteProfileLookup({required int index}) async {
    final userId = profileLookupList[index].user.id!;
    profileLookupList.removeAt(index);
    _arrangeProfileLookup2d();
    profileLookupCount--;
    update();

    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient
        .deleteProfileLookup(token, userId)
        .then((httpResponse) {})
        .catchError((Object obj) {
      ErrorLogger().logError(methodName: 'deleteProfileLookup', obj: obj);
    });
  }

  // ScrollNotification handlers
  void handleLikeListSentScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextLikeListPageSent > _currentLikeListPageSent) {
      _currentLikeListPageSent = _nextLikeListPageSent;
      fetchLikeListSent(page: _nextLikeListPageSent);
    }
  }

  void handleLikeListReceivedScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextLikeListPageReceived > _currentLikeListPageReceived) {
      _currentLikeListPageReceived = _nextLikeListPageReceived;
      fetchLikeListReceived(page: _nextLikeListPageReceived);
    }
  }

  void handleProfileLookupListScrollEvent(
      {required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextProfileLookupPage > _currentProfileLookupPage) {
      _currentProfileLookupPage = _nextProfileLookupPage;
      fetchProfileLookupList(page: _nextProfileLookupPage);
    }
  }

  void handleAnonymousSentScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextAnonymousSentPage > _currentAnonymousSentPage) {
      _currentAnonymousSentPage = _nextAnonymousSentPage;
      fetchAnonymousListSent(page: _nextAnonymousSentPage);
    }
  }

  void handleAnonymousReceivedScrollEvent(
      {required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextAnonymousReceivedPage > _currentAnonymousReceivedPage) {
      _currentAnonymousReceivedPage = _nextAnonymousReceivedPage;
      fetchAnonymousListReceived(page: _nextAnonymousReceivedPage);
    }
  }

  // Watchers
  void checkNewLikes({required bool shouldMark}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final response = await _retrofitClient.hasNewLike(token);
    if (!hasNewLike) hasNewLike = response.data;

    if (hasNewLike) {
      hasNewLike = shouldMark;
      _currentLikeListPageReceived = 0;
      _nextLikeListPageReceived = 0;
      fetchLikeListReceived(page: 0);
    }
    update();
  }

  void checkNewProfileOpenRequest({required bool shouldMark}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final response = await _retrofitClient.hasNewProfileOpenRequest(token);
    hasNewProfileOpenRequest = response.data;

    if (hasNewProfileOpenRequest) {
      hasNewProfileOpenRequest = shouldMark;
      _currentAnonymousReceivedPage = 0;
      _nextAnonymousReceivedPage = 0;
      fetchAnonymousListReceived(page: 0);
    }
    update();
  }

  void checkNewProfileLookups({required bool shouldMark}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final response = await _retrofitClient.hasNewProfileLookup(token);
    hasNewProfileLookup = response.data;

    if (hasNewProfileLookup) {
      hasNewProfileLookup = shouldMark;
      _currentProfileLookupPage = 0;
      _nextProfileLookupPage = 0;
      fetchProfileLookupList(page: 0);
    }
    update();
  }

  void watchNewData() {
    _watchTimer?.cancel();
    _watchTimer = Timer.periodic(watchInterval, (_) {
      checkNewLikes(shouldMark: true);
      checkNewProfileOpenRequest(shouldMark: true);
      checkNewProfileLookups(shouldMark: true);
    });
  }

  // Refreshers
  void refreshLikeSent() {
    fetchLikeCountSent();
    _currentLikeListPageSent = 0;
    _nextLikeListPageSent = 0;
    fetchLikeListSent(page: 0);
  }

  void refreshLikeReceived() {
    fetchLikeCountReceived();
    _currentLikeListPageReceived = 0;
    _nextLikeListPageReceived = 0;
    fetchLikeListReceived(page: 0);
  }

  void refreshProfileLookup() {
    fetchProfileLookupCount();
    _currentProfileLookupPage = 0;
    _nextProfileLookupPage = 0;
    fetchProfileLookupList(page: 0);
  }

  void refreshAnonymousSent() {
    fetchAnonymousCountSent();
    _currentAnonymousSentPage = 0;
    _nextAnonymousSentPage = 0;
    fetchAnonymousListSent(page: 0);
  }

  void refreshAnonymousReceived() {
    fetchAnonymousCountReceived();
    _currentAnonymousReceivedPage = 0;
    _nextAnonymousReceivedPage = 0;
    fetchAnonymousListReceived(page: 0);
  }

  @override
  void onClose() {
    _watchTimer?.cancel();
    super.onClose();
  }
}
