import 'dart:async';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flint/theme/colors.dart';
// Controllers
import 'error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../strings.dart';


class FreeStoneService extends GetxController {
  static FreeStoneService get to => Get.find();
  static const int freeStonePopupDelaySeconds = 3;

  static const requiredStoneTextStyle = TextStyle(
      height: 1.3,
      fontSize: 16,
      color: CustomColors.blue,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500
  );

  static const currentStoneTextStyle = TextStyle(
      fontSize: 14,
      color: CustomColors.blue,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  final _retrofitClient = RetrofitClient(Dio());

  Widget get confirmButton {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: Size(Get.width - 90, 44),
        side: const BorderSide(width: 0.0, color: Colors.transparent),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: CustomColors.blue,
        textStyle: SharedWidgets.popupButtonTextStyle,
      ),
      onPressed: () {
        Get.back();
      },
      child: const Text(Strings.confirm),
    );
  }

  Future<void> claimDailyStone() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.claimDailyStone(token).then((httpResponse) async {
      if (httpResponse.data['freeStone'] == true) {
        await Future.delayed(const Duration(seconds: freeStonePopupDelaySeconds), () {});
        final content = '${httpResponse.data['subtitle']}\n${Strings.stone}${httpResponse.data['amount']}${Strings.stoneUnit}';
        SharedWidgets.showSnackBar(httpResponse.data['title'], content, duration: 3);
      }
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'claimDailyStone', obj: obj);
    });
  }
}