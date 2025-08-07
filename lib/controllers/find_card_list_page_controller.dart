import 'dart:async';

import "package:collection/collection.dart";
// External packages
import 'package:dio/dio.dart';
import 'package:flint/controllers/find_page_controller.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../services/event_service.dart';
import '../services/iap_service.dart';

class FindCardListPageController extends GetxController {
  static FindCardListPageController get to => Get.find();
  static const int chunkSize = 30;

  final _retrofitClient = RetrofitClient(Dio());

  /// Default + More users
  List<RecommendedUser> defaultUsers = [];
  List<List<RecommendedUser>> defaultUsers2d = [];
  List<RecommendedUser> pastUsers = [];
  List<List<RecommendedUser>> pastUsers2d = [];
  int _currentPage = 0;
  int _nextPage = 0;

  Future<void> fetchDefaultUsers({required RecommendType type}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    defaultUsers.clear();

    void updateDefaultUsers(List<RecommendedUser> users) {
      if (users.isEmpty) return;
      defaultUsers.addAll(users);
      defaultUsers2d.clear();
      defaultUsers2d.addAll(defaultUsers.slices(2));
      update();

      fetchPastUsers(type: type, page: 0);
    }

    switch (type) {
      case RecommendType.active:
        _retrofitClient
            .fetchDefaultActiveUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultActiveUsers', obj: obj);
        });
        break;

      case RecommendType.authorized:
        _retrofitClient
            .fetchDefaultAuthorizedUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultAuthorizedUsers', obj: obj);
        });
        break;

      case RecommendType.nearby:
        _retrofitClient
            .fetchDefaultNearbyUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultNearbyUsers', obj: obj);
        });
        break;

      case RecommendType.tagMatching:
        _retrofitClient
            .fetchDefaultTagMatchingUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultTagMatchingUsers', obj: obj);
        });
        break;

      case RecommendType.newMember:
        _retrofitClient
            .fetchDefaultNewMembers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultNewMemberUsers', obj: obj);
        });
        break;

      case RecommendType.hotMember:
        _retrofitClient
            .fetchDefaultHotMembers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchDefaultHotMemberUsers', obj: obj);
        });
        break;
    }
  }

  Future<void> fetchMoreUsers({required RecommendType type}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    void updateDefaultUsers(List<RecommendedUser> users) {
      if (users.isEmpty) return;
      defaultUsers.addAll(users);
      defaultUsers2d.clear();
      defaultUsers2d.addAll(defaultUsers.slices(2));
      update();
    }

    void updateStone(String? stone) {
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
    }

    switch (type) {
      case RecommendType.active:
        _retrofitClient
            .fetchMoreActiveUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_active);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchMoreActiveUsers', obj: obj);
        });
        break;

      case RecommendType.authorized:
        _retrofitClient
            .fetchMoreAuthorizedUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_certified);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchMoreAuthorizedUsers', obj: obj);
        });
        break;

      case RecommendType.nearby:
        _retrofitClient
            .fetchMoreNearbyUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_nearby);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchMoreNearbyUsers', obj: obj);
        });
        break;

      case RecommendType.tagMatching:
        _retrofitClient
            .fetchMoreTagMatchingUsers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_tag_matching);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchMoreTagMatchingUsers', obj: obj);
        });
        break;

      case RecommendType.newMember:
        _retrofitClient
            .fetchMoreNewMembers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_new_member);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchMoreNewMemberUsers', obj: obj);
        });
        break;

      case RecommendType.hotMember:
        _retrofitClient
            .fetchMoreHotMembers(token, type.name)
            .then((httpResponse) {
          updateDefaultUsers(httpResponse.data);
          EventService.to.logEvent(type: EventLogType.more_hot_member);
          updateStone(
              httpResponse.response.headers[UserInfoService.stoneKey]?.first);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchMoreHotMemberUsers', obj: obj);
        });
        break;
    }
  }

  Future<void> fetchPastUsers(
      {required RecommendType type, required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    if (page == 0) {
      _nextPage = 0;
      pastUsers.clear();
    }

    void updatePastUsers(List<RecommendedUser> users) {
      if (users.isEmpty) return;
      pastUsers.addAll(users);
      pastUsers2d.clear();
      pastUsers2d.addAll(pastUsers.slices(2));
      _nextPage++;
      update();
    }

    switch (type) {
      case RecommendType.active:
        _retrofitClient
            .fetchPastActiveUsers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchPastActiveUsers', obj: obj);
        });
        break;

      case RecommendType.authorized:
        _retrofitClient
            .fetchPastAuthorizedUsers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchPastAuthorizedUsers', obj: obj);
        });
        break;

      case RecommendType.nearby:
        _retrofitClient
            .fetchPastNearbyUsers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchPastNearbyUsers', obj: obj);
        });
        break;

      case RecommendType.tagMatching:
        _retrofitClient
            .fetchPastTagMatchingUsers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger()
              .logError(methodName: 'fetchPastTagMatchingUsers', obj: obj);
        });
        break;

      case RecommendType.newMember:
        _retrofitClient
            .fetchPastNewMembers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchPastNewMembers', obj: obj);
        });
        break;

      case RecommendType.hotMember:
        _retrofitClient
            .fetchPastHotMembers(token, type.name, page, chunkSize)
            .then((httpResponse) {
          if (page == 0) pastUsers.clear();
          updatePastUsers(httpResponse.data.content);
        }).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchPastHotMembers', obj: obj);
        });
        break;
    }
  }

  void handleScrollEvent(
      {required RecommendType type, required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.90) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      fetchPastUsers(type: type, page: _nextPage);
    }
  }

  void changePermission({required int userId}) {
    final defaultUser = defaultUsers.firstWhereOrNull(
        (recommendedUser) => recommendedUser.user.id! == userId);
    if (defaultUser != null) {
      defaultUser.permission = true;
    }
    final pastUser = pastUsers.firstWhereOrNull(
        (recommendedUser) => recommendedUser.user.id! == userId);
    if (pastUser != null) {
      pastUser.permission = true;
    }
    update();
  }
}
