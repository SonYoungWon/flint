// packages
import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
// services
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../views/shared_widgets.dart';

class CommunityPageController extends GetxController {
  static CommunityPageController get to => Get.find();

  final orderByReactionKey = 'GOOD';
  final orderByTimeKey = 'RECENT';

  static const int chunkSize = 20;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  List<Recommend> communityItems = [];
  int _currentPage = 0;
  int _nextPage = 0;
  int selectedTagIndex = 0;
  List<Post> questions = [];
  String orderBy = 'RECENT';

  // Questions
  void _reset() {
    questions.clear();
    _currentPage = 0;
    _nextPage = 0;
    update();
  }

  Future<void> fetchTagItems() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    _retrofitClient.fetchTagItems(token).then((httpResponse) {
      _logger.i(httpResponse);
      communityItems.clear();
      communityItems = httpResponse.data;
      communityItems.sort((a, b) => a.listOrder.compareTo(a.listOrder));
      for (final item in communityItems) {
        item.image = Constants.s3UrlPrefix + item.image;
      }
      update();
      updateHasNew();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchTagItems', obj: obj);
    });
  }

  Future<void> fetchAllQuestions({int? page}) async {
    if (page == null || page == 0) {
      _reset();
    }
    _currentPage = _nextPage;

    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final tagObjects = UserInfoService.to.user.value.tags;
    final tags =
        tagObjects.map((object) => object.name).toList(growable: false);

    final httpResponse = await _retrofitClient
        .fetchAllQuestions(token, tags, page ?? _nextPage, chunkSize, orderBy)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchAllQuestions', obj: obj);
    });

    _logger.i(httpResponse);
    if (httpResponse.data.content.isNotEmpty) {
      questions.addAll(httpResponse.data.content);
      _nextPage++;
      update();
    }
  }

  Future<void> fetchQuestionsByTag({int? page}) async {
    if (page == null || page == 0) _reset();
    _currentPage = _nextPage;

    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final recommendId = communityItems[selectedTagIndex - 1].id;

    final httpResponse = await _retrofitClient
        .fetchQuestionsByTag(
            token, recommendId, page ?? _nextPage, chunkSize, orderBy)
        .catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchQuestionsByTag', obj: obj);
    });

    _logger.i(httpResponse);
    if (httpResponse.data.content.isNotEmpty) {
      questions.addAll(httpResponse.data.content);
      _nextPage++;
      update();
    }
  }

  bool shouldFetchMoreFeed({required int currentIndex}) {
    return currentIndex == questions.length - 2 && _nextPage > _currentPage;
  }

  void removeQuestion(int index) {
    questions.removeAt(index);
    update();
  }

  void handleScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.9) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      if (selectedTagIndex == 0) {
        fetchAllQuestions(page: _nextPage);
      } else {
        fetchQuestionsByTag(page: _nextPage);
      }
    }
  }

  Future<void> updateHasNew() async {
    for (int i = 0; i < communityItems.length; i++) {
      if (i >= Constants.communityItemsCount - 1) continue;
      communityItems[i].hasNew =
          await _hasNewQuestion(recommendId: communityItems[i].id);
    }
    update();
  }

  Future<bool> _hasNewQuestion({required int recommendId}) async {
    final token = UserInfoService.to.findToken();
    final httpResponse = await _retrofitClient
        .hasNewQuestion(token!, recommendId)
        .catchError((Object obj) {
      ErrorLogger().logError(methodName: 'hasNewQuestion', obj: obj);
    });

    _logger.i(httpResponse);

    return httpResponse.data;
  }
}
