import 'dart:io';

import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/user_info_service.dart';
import 'package:flint/utilities.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

enum EventLogType {
  app_open,
  signup,
  login,
  logout,
  friend,
  premium_friend,
  pick_more,
  delete_account,
  post,
  profile_open,
  profile_open_hotpicks_paid,
  profile_open_hotpicks_free,
  profile_open_request,
  apply_cert,
  reply,
  click_banner,
  open_chat,
  match,
  like_post,
  open_purchase,
  purchase,
  purchase_event,
  more_active,
  more_nearby,
  more_certified,
  more_tag_matching,
  more_new_member,
  more_hot_member,

  // Random chat
  ranchat_enqueue,
  ranchat_enqueue_express,
  ranchat_cancel,
  ranchat_match,
  ranchat_no_show,
  ranchat_time_extended,
  ranchat_profile_open_sent,
  ranchat_chat_open_sent,
}

class EventService extends GetxController {
  static EventService get to => Get.find();
  final fbInstance = FirebaseAnalytics.instance;
  final afInstance = AppsflyerSdk(AppsFlyerOptions(
      afDevKey: Constants.afDevKey,
      appId: Constants.iOSAppId, // required for iOS only
      timeToWaitForATTUserAuthorization: 50, // for iOS 14.5
      disableAdvertisingIdentifier: false, // Optional field
      disableCollectASA: false));

  void logEvent({required EventLogType type, Map? params}) async {
    final map = Map<String, Object?>.from({}..addAll(params ?? {}));
    String modifiedType = type.name;

    final gender = UserInfoService.to.user.value.gender;
    if (gender != null) {
      modifiedType += gender == 'male' ? '_m' : '_f';
    }

    try {
      // fbInstance.logEvent(name: modifiedType, parameters: map);
      afInstance.logEvent(modifiedType, map);
    } on Exception catch (e) {
      debugPrint('logEvent error : ${e.toString()}');
    }

    if (type == EventLogType.purchase || type == EventLogType.purchase_event) {
      try {
        afInstance.logEvent('af_purchase', map);
      } on Exception catch (e) {
        debugPrint('logEvent error : ${e.toString()}');
      }
    } else if (type == EventLogType.login) {
      try {
        afInstance.logEvent('af_login', map);
      } on Exception catch (e) {
        debugPrint('logEvent error : ${e.toString()}');
      }
    } else if (type == EventLogType.signup) {
      try {
        afInstance.logEvent('af_complete_registration', map);
      } on Exception catch (e) {
        debugPrint('logEvent error : ${e.toString()}');
      }
    } else if (type == EventLogType.app_open) {
      try {
        afInstance.logEvent('af_app_open', map);
      } on Exception catch (e) {
        debugPrint('logEvent error : ${e.toString()}');
      }
    }
  }

  void requestATTPermission() async {
    if (Platform.isIOS) {
      Permission.appTrackingTransparency.request();
    }
  }

  Future<void> setUserProperties() async {
    final gender = UserInfoService.to.user.value.gender;
    final age = Utilities.ageFromBirthdate(
      UserInfoService.to.user.value.birthDate,
    );

    await Future.wait([
      fbInstance.setUserProperty(
        name: 'gender',
        value: gender,
      ),
      fbInstance.setUserProperty(
        name: 'age',
        value: age,
      )
    ]);
  }

  @override
  void onInit() async {
    super.onInit();
    afInstance.initSdk(
        registerConversionDataCallback: true,
        registerOnAppOpenAttributionCallback: true,
        registerOnDeepLinkingCallback: true);
  }
}
