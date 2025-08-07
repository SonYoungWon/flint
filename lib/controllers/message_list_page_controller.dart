import 'dart:async';

// External packages
import 'package:dio/dio.dart';
import 'package:flint/models/data_model.dart';
// Controllers
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

class MessageListPageController extends GetxController {
  static MessageListPageController get to => Get.find();
  var noteList = UserNoteList().obs;
  var noteCount = 0.obs;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  bool expired = false;

  Future<void> fetchUserMessageAllList() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    try {
      final httpResponse = await _retrofitClient.getNoteListUser(token, 0, 100);
      noteList.value = httpResponse.data;
      fetchUserMessageAllCount();
      update();
    } catch (e) {
      if (e is DioException) {
        SharedWidgets.showServerErrorMessage(e);
        ErrorLogger().logError(methodName: 'fetchUserMessageList', obj: e);
      } else {
        // Handle other types of exceptions if necessary
        print('Unhandled exception: $e');
      }
    }
  }

  Future<void> fetchUserMessageAllCount() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    try {
      final httpResponse = await _retrofitClient.fetchNoteCount(token);
      noteCount.value = httpResponse.data;
      update();
    } catch (e) {
      if (e is DioException) {
        SharedWidgets.showServerErrorMessage(e);
        ErrorLogger().logError(methodName: 'fetchUserMessageAllCount', obj: e);
      } else {
        // Handle other types of exceptions if necessary
        print('Unhandled exception: $e');
      }
    }
  }
}
