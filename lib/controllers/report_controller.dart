import '../strings.dart';
// UI
import 'package:flint/views/shared_widgets.dart';
// Controllers
import '../services/user_info_service.dart';
import '../services/error_logger.dart';
// External packages
import 'package:retrofit/dio.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flint/services/retrofit_client.dart';


enum ReportType {
  user,
  question,
  reply
}

class ReportController extends GetxController {
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  List<String> reasons = [];
  String selectedReason = '';

  static ReportController get to => Get.find();

  void fetchReportReasons() async {
    _retrofitClient.fetchReportReasons().then((httpResponse) {
      _logger.i(httpResponse);
      reasons = httpResponse.data;
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchReportReasons', obj: obj);
    });
  }

  /// Report question or reply
  Future<bool> report({required ReportType type, required int id}) async {
    if (selectedReason.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.reasonNotSelected);
      return false;
    }

    final token = UserInfoService.to.findToken();
    if (token == null) return false;
    HttpResponse httpResponse;

    switch (type) {
      case ReportType.user:
        httpResponse = await _retrofitClient.reportUser(token, id, selectedReason).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'reportUser', obj: obj);
        });
        break;

      case ReportType.question:
        httpResponse = await _retrofitClient.reportQuestion(token, id, selectedReason).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'reportQuestion', obj: obj);
        });
        break;

      case ReportType.reply:
        httpResponse = await _retrofitClient.reportReply(token, id, selectedReason).catchError((Object obj) {
          SharedWidgets.showServerErrorMessage(obj);
          ErrorLogger().logError(methodName: 'reportReply', obj: obj);
        });
        break;
    }

    _logger.i(httpResponse);
    if (httpResponse.response.statusCode == 200) {
      SharedWidgets.showSnackBar(Strings.success, Strings.reportComplete);
    }

    return httpResponse.response.statusCode == 200;
  }

  Future<bool> banUser({required int userId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return false;

    HttpResponse httpResponse = await _retrofitClient.banUser(token, userId).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'blockUser', obj: obj);
    });

    SharedWidgets.showSnackBar(Strings.success, httpResponse.data ? Strings.banSuccess : Strings.cancelBanSuccess);
    return httpResponse.data;
  }
}