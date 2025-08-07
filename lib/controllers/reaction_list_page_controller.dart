import 'package:flutter/cupertino.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../services/user_info_service.dart';


class ReactionListPageController extends GetxController  {
  static const int chunkSize = 30;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  final int postId;
  List<ReactionUser> reactionUsers = [];
  int _currentReactionUserListPage = 0;
  int _nextReactionUserListPage = 0;
  int reactionCount = 0;
  int? focusedItemId;

  ReactionListPageController(this.postId);

  Future<void> fetchReactionUserList({required int page}) async {
    const chunkSize = 30;

    await _retrofitClient.fetchReactionUserList(postId, page, chunkSize).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) reactionUsers.clear();
      if (httpResponse.data.content.isNotEmpty) {
        reactionUsers.addAll(httpResponse.data.content);
        _nextReactionUserListPage++;
      }
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchReactionUserList', obj: obj);
    });
  }

  void handleScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.85) return;

    if (_nextReactionUserListPage > _currentReactionUserListPage) {
      _currentReactionUserListPage = _nextReactionUserListPage;
      fetchReactionUserList(page: _nextReactionUserListPage);
    }
  }

  Future<void> fetchReactionCount() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchReactionStat(token, postId).then((httpResponse) {
      reactionCount = httpResponse.data.curious + httpResponse.data.sad + httpResponse.data.good + httpResponse.data.heart;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchReactionStat', obj: obj);
    });
  }

  void reset() {
    reactionUsers.clear();
    _currentReactionUserListPage = 0;
    _nextReactionUserListPage = 0;
  }
}