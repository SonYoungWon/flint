import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flint/views/shared_widgets.dart';
import '../models/data_model.dart';
import '../services/error_logger.dart';
import '../services/retrofit_client.dart';
import '../services/user_info_service.dart';


enum StoneLogType {
  seeAll,
  spent,
  gained
}

class StoneLogPageController extends GetxController {
  static StoneLogPageController get to => Get.find();

  static const int chunkSize = 50;
  final textEditingController = TextEditingController();
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  List<StoneLog> logItemsAll = [];
  List<StoneLog> logItemsSpent = [];
  List<StoneLog> logItemsGained = [];
  int _currentStoneLogPage = 0;
  int _nextStoneLogPage = 0;
  StoneLogType selectedTab = StoneLogType.seeAll;


  void handleStoneLogListScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.85) return;

    if (_nextStoneLogPage > _currentStoneLogPage) {
      _currentStoneLogPage = _nextStoneLogPage;
      fetchStoneLog(page: _nextStoneLogPage);
    }
  }

  Future<void> fetchStoneLog({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchStoneLog(token, page, chunkSize).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) {
        logItemsAll.clear();
        logItemsSpent.clear();
        logItemsGained.clear();
      }
      if (httpResponse.data.content.isNotEmpty) {
        logItemsAll.addAll(httpResponse.data.content);
        logItemsSpent.addAll(httpResponse.data.content.where((item) => item.amount < 0));
        logItemsGained.addAll(httpResponse.data.content.where((item) => item.amount >= 0));
        _nextStoneLogPage++;
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchStoneLog', obj: obj);
    });
  }
}
