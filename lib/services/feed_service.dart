import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../models/data_model.dart';
import 'user_info_service.dart';
import 'error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/views/shared_widgets.dart';


/// Composes question feeds
class FeedService extends GetxController {
  static const int chunkSize = 10;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  int _currentPage = 0;
  int _nextPage = 0;
  List<Post> questions = [];
  bool _allowFetchQuestions = true;

  /// Increase number everytime Today has been refreshed so that it can scroll to top
  final refreshCounter = 0.obs;

  static FeedService get to => Get.find();

  Future<void> fetchQuestions({int? page, int? size}) async {
    _currentPage = _nextPage;

    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final tagObjects = UserInfoService.to.user.value.tags;
    final tags = tagObjects.map((object) => object.name).toList(growable: false);

    if (page == 0) {
      questions.clear();
    } else {
      _disableFetch();
    }

    final httpResponse = await _retrofitClient.fetchAllQuestions(token, tags, page ?? _nextPage, size ?? chunkSize, 'RECENT')
        .catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'fetchQuestions', obj: obj);
        });

    _logger.i(httpResponse);
    if (httpResponse.data.content.isNotEmpty) {
      questions.addAll(httpResponse.data.content);
      _nextPage++;
      update();
    }
  }

  void _disableFetch() {
    _allowFetchQuestions = false;
    Future.delayed(const Duration(seconds: 3), () {
      _allowFetchQuestions = true;
    });
  }

  bool shouldFetchMoreFeed({required int currentIndex}) {
    return currentIndex == questions.length - 2 && _nextPage > _currentPage && _allowFetchQuestions;
  }

  void removeQuestion(int index) {
    questions.removeAt(index);
    update();
  }

  /// Called when logout
  void reset() {
    questions.clear();
    _currentPage = 0;
    _nextPage = 0;
  }
}