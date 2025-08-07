import 'dart:convert';
import 'dart:io';

// External packages
import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/certify_page_controller.dart';
import 'package:flint/controllers/tab_bar_controller.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/chat_service.dart';
import 'package:flint/services/dynamic_link_service.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/services/feed_service.dart';
import 'package:flint/services/iap_service.dart';
import 'package:flint/services/push_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/views/intro/birthdate_input_page.dart';
import 'package:flint/views/intro/gender_select_page.dart';
import 'package:flint/views/intro/login_page.dart';
// UI
import 'package:flint/views/intro/pin_input_page.dart';
import 'package:flint/views/intro/tag_selection_page.dart';
import 'package:flint/views/intro/welcome_page.dart';
import 'package:flint/views/shared_app_bar/my_page/profile_edit_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart' as logger;

import '../controllers/route_controller.dart';
import '../strings.dart';
import 'error_logger.dart';

class UserInfoService extends GetxController {
  static const testToken =
      'eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJwYXNzd29yZCI6IjEyMzQiLCJnZW5kZXIiOiJmZW1hbGUiLCJwcmVmZXJHZW5kZXIiOiJtYWxlIiwicGhvbmUiOiIwMTAyOTkwMzU0OCIsImlzcyI6ImZsaW50IiwiaWQiOjE0NjA5LCJleHAiOjE5OTc4MzIxOTQsImJpcnRoRGF0ZSI6IjE5ODExMDI5In0.XuQwIemrG8DvPNoMvz3D_4mmsQK1ihggPrVKseVlrBrbb9iAGB_qNtUUq4j699j1gY2Ad604yhzMc8LjibsmmQ';
  static const tokenKeyLocal = 'token';
  static const tokenKeyRemote = 'flinttoken';
  static const defaultCallingCode = '+82';
  static const stoneKey = 'stone';
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = logger.Logger();
  final selectedCallingCode = defaultCallingCode.obs;
  final availableTags = <Tag>[].obs;
  final marketingAgree = false.obs;
  final user = FlintUser(
    banned: false,
    admin: false,
    tags: [],
    profileImageList: [],
    stone: 0,
  ).obs;

  String phoneNumber = '';
  String pinCode = '';
  bool isSignUp = true;

  static UserInfoService get to => Get.find();

  void loadStartupPage(BuildContext context, String? initialLink) async {
    //saveToken(null);
    final token = findToken();
    if (token == null) {
      Get.offAll(() => const LoginPage(), transition: Transition.fadeIn);
    } else {
      await fetchUserInfo();
      // Shows user info input page at startup
      // in case user terminated app during sign up process
      if (user.value.gender == null || user.value.preferGender == null) {
        Get.off(() => const GenderSelectPage(showBackButton: false),
            transition: Transition.fadeIn);
      } else if (user.value.birthDate == null) {
        Get.off(() => const BirthdateInputPage(showBackButton: false),
            transition: Transition.fadeIn);
      } else if (user.value.profileImageList.isEmpty ||
          user.value.nickname == null ||
          user.value.introduction == null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            settings: const RouteSettings(name: Constants.editProfileRouteName),
            builder: (context) =>
                const ProfileEditPage(isIntro: true, showBackButton: false),
          ),
        );
      } else if (user.value.tags.isEmpty) {
        Get.off(
            () => const TagSelectionPage(showBackButton: false, isIntro: true),
            transition: Transition.fadeIn);
      } else {
        Get.offNamed('/home');

        if (initialLink != null) {
          final type = DynamicLinkService.to.findLinkType(initialLink);
          if (type == DynamicLinkType.shareQuestion) {
            RouteController.to.pushPost(initialLink);
          }
        }
      }
    }
  }

  String? findToken() {
    // return testToken;
    return GetStorage().read(tokenKeyLocal);
  }

  void saveToken(String? token) {
    // if (token != null) GetStorage().write(tokenKeyLocal, testToken);
    if (token != null) GetStorage().write(tokenKeyLocal, token);
  }

  void logOut() async {
    await ChatService.to.client.disconnectUser(flushChatPersistence: true);
    ChatService.to.resetChatState();
    ChatService.to.stopPolling();
    PushService.to.deleteFcmToken();

    GetStorage().remove(tokenKeyLocal);
    IapService.to.availableStone.value = 0;
    FeedService.to.reset();
    user.value = FlintUser(
        banned: false, admin: false, tags: [], profileImageList: [], stone: 0);
    Get.offAll(() => const LoginPage(), transition: Transition.fadeIn);
    TabBarController.to.currentIndex.value = 0;
    EventService.to.logEvent(type: EventLogType.logout);
  }

  Future<void> deleteAccount() async {
    final token = findToken();
    if (token == null) return;

    return _retrofitClient.deleteAccount(token).then((httpResponse) {
      _logger.i(httpResponse);
      EventService.to.logEvent(type: EventLogType.delete_account);
      logOut();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteAccount', obj: obj);
    });
  }

  /// Lookup my info
  Future<void> fetchUserInfo() async {
    final token = findToken();
    if (token == null) return;

    return _retrofitClient.fetchUserInfo(token).then((httpResponse) {
      _logger.i(httpResponse);
      user.value = httpResponse.data;
      user.value.tags.sort((a, b) => a.tagOrder.compareTo(b.tagOrder));
      debugPrint('Flint token : $token\nUserId : ${user.value.id}');
      // debugPrint('Saved FCM Token : ${httpResponse.data.fcmToken}');
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchUserInfo', obj: obj);
    });
  }

  /// Lookup another one's info
  Future<FlintUser?> lookupUserInfo(int targetId) async {
    final token = findToken();
    if (token == null) return null;

    final httpResponse = await _retrofitClient
        .lookupUserInfo(token, targetId)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'lookupUserInfo', obj: obj);
    });

    _logger.i(httpResponse);
    return httpResponse.data;
  }

  /// Check to see if I can fetch this user's info without charging
  Future<bool> canLookupUserInfo(
      {required int targetId, required bool isHotPicks}) async {
    final token = findToken();
    if (token == null) return false;

    final httpResponse = await _retrofitClient
        .didPaidForProfile(token, targetId, isHotPicks)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'canLookupUserInfo', obj: obj);
    });

    _logger.i(httpResponse);
    return httpResponse.data;
  }

  Future<bool> updateUserInfo() async {
    final token = findToken();
    if (token == null) return false;

    user.value.platform = Platform.isIOS ? 'IOS' : 'AOS';
    final httpResponse = await _retrofitClient
        .updateUserInfo(token, user.value)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'updateUserInfo~~~~!!!!', obj: obj);
    });

    _logger.i(httpResponse);
    final newToken = httpResponse.response.headers[tokenKeyRemote]?.first;
    saveToken(newToken);
    user.value = httpResponse.data;
    user.value.tags.sort((a, b) => a.tagOrder.compareTo(b.tagOrder));
    user.value.profileImageList.sort((a, b) => a.order.compareTo(b.order));
    return httpResponse.response.statusCode == 200;
  }

  // Phone auth APIs
  Future<List<CallingCode>> prepareCallingCodes() async {
    final jsonString = await rootBundle.loadString('assets/calling_codes.json');
    final List<dynamic> data = json.decode(jsonString);
    return data
        .map((item) => CallingCode.fromJson(item))
        .toList(growable: false);
  }

  /// Convert isSignUp value in either case,
  /// a. user is signing-in(isSignUp == false) but tags is null => change isSignUp to true
  /// b. user is singing-up(isSignUp == true) but tags is not null => change isSignUp to false
  void _convertIsSignUpIfNeeded() {
    if (!isSignUp && user.value.tags.isEmpty) {
      isSignUp = true;
    } else if (isSignUp && user.value.tags.isNotEmpty) {
      isSignUp = false;
    }
  }

  void requestSms() async {
    //final fullNumber = selectedCallingCode.value + phoneNumber;
    _retrofitClient.requestSms(phoneNumber).then((httpResponse) {
      _logger.i(httpResponse);
      Get.to(() => const PinInputPage());
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'requestSms', obj: obj);
    });
  }

  void verifyCode() async {
    //final fullNumber = selectedCallingCode.value + phoneNumber;
    _retrofitClient.verifyCode(phoneNumber, pinCode).then((httpResponse) async {
      final token = httpResponse.response.headers.map[tokenKeyRemote]?.first;
      saveToken(token);
      user.value = httpResponse.data;
      _logger.i(httpResponse);
      _convertIsSignUpIfNeeded();
      await fetchUserInfo();
      if (isSignUp) {
        user.value.marketingAgree = marketingAgree.value;
        updateUserInfo();
      }
      Get.to(() => isSignUp
          ? const GenderSelectPage(showBackButton: true)
          : const WelcomePage());
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'verifyCode', obj: obj);
    });
  }

  // User tag APIs
  void fetchAvailableTags({required bool isIntro}) async {
    final token = UserInfoService.to.findToken();

    _retrofitClient.fetchAvailableTags(token!).then((httpResponse) {
      availableTags.clear();
      availableTags.value = httpResponse.data;
      availableTags.sort((a, b) => a.tagOrder.compareTo(b.tagOrder));
      availableTags.refresh();
      if (isIntro) {
        UserInfoService.to.user.value.tags.clear();
        UserInfoService.to.user.value.tags.addAll(availableTags);
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchUserTags', obj: obj);
    });
  }

  void onTapTag(int index) {
    HapticFeedback.selectionClick();
    final selectedTag = availableTags[index];
    final found =
        user.value.tags.firstWhereOrNull((tag) => tag.id == selectedTag.id);

    if (found == null) {
      user.value.tags.add(selectedTag);
    } else {
      user.value.tags.remove(found);
    }
    user.value.tags.sort((a, b) => a.tagOrder.compareTo(b.tagOrder));
    availableTags.refresh();
  }

  /// Validate and update UserTags
  void updateUserTag({required bool isIntro}) async {
    if (user.value.tags.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.tagNotSelected);
      return;
    }

    final success = await updateUserInfo();
    if (success) {
      if (isIntro) {
        Get.to(() => const WelcomePage());
      } else {
        Get.back();
      }
    }
  }

  Future<int> certifiedItemsCount({required int? userId}) async {
    if (userId == null) return 0;
    final httpResponse = await _retrofitClient.fetchCertItems(userId);
    final certItems = httpResponse.data;
    final certifiedItems =
        certItems.where((item) => item.status == CertStatus.CERTIFIED.name);
    return certifiedItems.length;
  }
}
