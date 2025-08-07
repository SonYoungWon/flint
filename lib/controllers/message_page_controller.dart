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

class MessagePageController extends GetxController {
  static MessagePageController get to => Get.find();
  var noteList = UserNote().obs;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  bool expired = false;
  int id = -1;

  Future<int> fetchUserMessageList(int newId) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return -1;
    try {
      final httpResponse =
          await _retrofitClient.getNoteList(token, newId, 0, 100);
      noteList.value = httpResponse.data;
      id = newId;
      update();
      return noteList.value.totalElements ?? 0;
    } catch (e) {
      if (e is DioException) {
        SharedWidgets.showServerErrorMessage(e);
        ErrorLogger().logError(methodName: 'fetchUserMessageList', obj: e);
      } else {
        // Handle other types of exceptions if necessary
        print('Unhandled exception: $e');
      }
      return -1;
    }
  }

  fetchNoteSend(String text, int userId) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    await _retrofitClient
        .fetchNoteSend(token, text, userId)
        .then((httpResponse) {
      fetchUserMessageList(userId);
      update();
    }).catchError((obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchNoteSend', obj: obj);
    });
  }

  readNote(int userId) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    await _retrofitClient.fetchNoteRead(token, userId).then((httpResponse) {
      fetchUserMessageList(userId);
      update();
    }).catchError((obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchNoteSend', obj: obj);
    });
  }

  refreshMessageList() {
    if (id != -1) fetchUserMessageList(id);
  }
}
