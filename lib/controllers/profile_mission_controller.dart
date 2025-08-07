import 'package:dio/dio.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../strings.dart';
import '../services/error_logger.dart';

enum MissionType {
  PHOTO,
  INTRODUCTION,
  CERTIFICATION,
  ALL_CLEAR,
}

enum MissionStates { NONE, CLEARED, RECEIVED }

class ProfileMissionController extends GetxController {
  static ProfileMissionController get to => Get.find();

  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();

  List<dynamic> feedbacks = [];
  bool hasPendingFeedback = false;
  MissionState missionState = MissionState(
    photoState: MissionStates.NONE.name,
    introductionState: MissionStates.NONE.name,
    certState: MissionStates.NONE.name,
    clearAllState: MissionStates.NONE.name,
  );

  Future<void> checkMissionState() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.missionState(token).then((httpResponse) {
      _logger.i(httpResponse);
      missionState = httpResponse.data;
      debugPrint('MISSION STATE : ${missionState.toString()}');
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchMissionState', obj: obj);
    });
  }

  Future<void> claimStone({required String missionType}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.claimStone(token, missionType).then((httpResponse) {
      _logger.i(httpResponse);
      final content =
          '${Strings.stoneReceivedPrefix} ${httpResponse.data}${Strings.stoneReceivedSuffix}';
      SharedWidgets.showSnackBar(Strings.congratulations, content);
      checkMissionState();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'claimStone', obj: obj);
    });
  }
}
