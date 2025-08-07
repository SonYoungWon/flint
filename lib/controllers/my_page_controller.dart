import 'dart:async';
import 'package:flutter/cupertino.dart';
import '../services/iap_service.dart';
import '../strings.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/constants.dart' as Constants;
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'certify_page_controller.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';


// Which page triggered MyPage?
enum ComingFrom {
  my,
  find,
  like,
  others,
}

enum MenuItemType {
  editProfile,
  stoneShop,
  certify,
  settings,
  report,
  block
}

enum PostType {
  myQuestions,
  answeredQuestions,
}

class MenuItem {
  final MenuItemType type;
  final String title;

  MenuItem({
    required this.type,
    required this.title
  });
}

class MyPageController extends GetxController {
  final FlintUser user;
  final Function updateHeightListener;

  MyPageController(
    this.user,
    this.updateHeightListener,
  );

  static MyPageController get to => Get.find();
  static const int chunkSize = 20;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  int receivedLikeCount = 0;
  List<Like> likeListReceived = [];
  List<Like> likeListSent = [];
  MenuItemType? selectedType;
  List<Post> myQuestions = [];
  List<Post> answeredQuestions = [];
  List<CertItem> certItems = [];
  int myQuestionCount = 0;
  int answeredQuestionCount = 0;
  int anonymousQuestionCount = 0;
  int _currentMyQuestionPage = 0;
  int _nextMyQuestionPage = 0;
  int _currentAnsweredQuestionPage = 0;
  int _nextAnsweredQuestionPage = 0;


  List<MenuItem> dropdownItems({required bool isMe}) {
    if (isMe) {
      return [
        MenuItem(type: MenuItemType.editProfile, title: Strings.editProfile),
        MenuItem(type: MenuItemType.stoneShop, title: Strings.stoneShop),
        MenuItem(type: MenuItemType.certify, title: Strings.certify),
        MenuItem(type: MenuItemType.settings, title: Strings.settings),
      ];
    } else {
      return [
        MenuItem(type: MenuItemType.certify, title: Strings.certifyInfo),
        MenuItem(type: MenuItemType.report, title: Strings.reportLong),
        MenuItem(type: MenuItemType.block, title: Strings.confirmBan),
      ];
    }
  }

  Future<void> fetchMyQuestionCount({required int userId}) async {
    _retrofitClient.fetchMyQuestionCount(userId).then((httpResponse) {
      _logger.i(httpResponse);
      myQuestionCount = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchMyQuestionCount', obj: obj);
    });
  }

  Future<void> fetchAnsweredQuestionCount({required int userId}) async {
    _retrofitClient.fetchAnsweredQuestionCount(userId).then((httpResponse) {
      _logger.i(httpResponse);
      answeredQuestionCount = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchAnsweredQuestionCount', obj: obj);
    });
  }

  Future<void> fetchMyQuestions({required int userId, required int page, int? size}) async {
    _retrofitClient.fetchMyQuestions(page, size ?? chunkSize, userId).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) {
        _currentMyQuestionPage = 0;
        _nextMyQuestionPage = 0;
        myQuestions.clear();
      }
      if (httpResponse.data.content.isNotEmpty) {
        myQuestions.addAll(httpResponse.data.content);
        _nextMyQuestionPage++;
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchMyQuestions', obj: obj);
    });
  }

  Future<void> fetchAnsweredQuestions({required int userId, required int page, int? size}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchAnsweredQuestions(token, page, size ?? chunkSize, userId).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) {
        _currentAnsweredQuestionPage = 0;
        _nextAnsweredQuestionPage = 0;
        answeredQuestions.clear();
      }
      if (httpResponse.data.content.isNotEmpty) {
        answeredQuestions.addAll(httpResponse.data.content);
        _nextAnsweredQuestionPage++;
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchAnsweredQuestions', obj: obj);
    });
  }

  Future<void> refreshQuestionLists({required bool isMe, required int userId}) async {
    fetchMyQuestions(userId: userId, page: 0);
    if (isMe) {
      fetchAnsweredQuestions(userId: userId, page: 0);
    }
  }

  /// Returns true when success
  Future<bool> deleteQuestion({required int id}) async {
    final token = UserInfoService.to.findToken();

    final httpResponse = await _retrofitClient.deleteQuestion(token!, id)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteQuestion', obj: obj);
    });

    _logger.i(httpResponse);
    // Stone can be collected due to question removal
    IapService.to.checkAvailableStone();
    return httpResponse.response.statusCode == 200;
  }

  void removeMyQuestion(int index) {
    myQuestions.removeAt(index);
    update();
  }

  void handleScrollEvent({required ScrollNotification scroll, required PostType type, required int userId}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.9) return;

    switch (type) {
      case PostType.myQuestions:
        if (_nextMyQuestionPage > _currentMyQuestionPage) {
          _currentMyQuestionPage = _nextMyQuestionPage;
          fetchMyQuestions(userId: userId, page: _nextMyQuestionPage);
        }
        break;

      case PostType.answeredQuestions:
        if (_nextAnsweredQuestionPage > _currentAnsweredQuestionPage) {
          _currentAnsweredQuestionPage = _nextAnsweredQuestionPage;
          fetchAnsweredQuestions(userId: userId, page: _nextAnsweredQuestionPage);
        }
        break;
    }
  }


  // Cert info
  void updateCertStats({required int userId}) async {
    final httpResponse = await _retrofitClient.fetchCertItems(userId);
    final certifiedItems = httpResponse.data.where((item) => item.status == CertStatus.CERTIFIED.name);
    for (final item in certifiedItems) {
      item.icon = Constants.s3UrlPrefix + (item.icon ?? '');
    }
    certItems.clear();
    certItems = certifiedItems.toList();
    update();
    updateHeightListener.call();
  }
}