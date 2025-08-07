import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/like_page_controller.dart';
// Controllers
import 'package:flint/controllers/tab_bar_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_app_bar/notification/notification_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
// External packages
import 'package:get/get.dart';

import '../../strings.dart';
import '../main.dart';
import '../services/chat_service.dart';
import '../services/push_service.dart';
import '../views/community/question_page.dart';
// UI
import '../views/like/like_page.dart';
import '../views/posting/posting_page.dart';
import '../views/shared_app_bar/my_page/profile_mission_page.dart';
import '../views/shared_app_bar/stone_shop/stone_log_page.dart';

// For push type of LIKE
enum ActionType { NEWLIKE, ACCEPTED }

// Controls push and notification route
class RouteController extends GetxController {
  static RouteController get to => Get.find();
  static const int openChatDelay = 4;
  static const int defaultTransitionDelay = 2;
  static const int longTransitionDelay = 4;
  final _retrofitClient = RetrofitClient(Dio());
  final likePageKey = GlobalKey<LikePageState>();

  /// Fetches single question on tap push
  Future<Post> fetchQuestion({required int postId}) async {
    final token = UserInfoService.to.findToken();
    final httpResponse = await _retrofitClient
        .fetchQuestion(token!, postId)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchQuestion', obj: obj);
    });
    return httpResponse.data;
  }

  void handleNotificationData(
      {required Map data, required bool isLocal}) async {
    String? type = data['type'];
    if (type == null) return;

    if (type == NotificationType.CHAT.name) {
      int? partnerId = data['info'];
      if (isLocal) Get.offNamed('/home');
      TabBarController.to.currentIndex.value = Constants.chatIndex;
      // Wait till channelList fully loaded, required for low-end devices
      await Future.delayed(
          Duration(seconds: isLocal ? 0 : openChatDelay), () {});
      ChatService.to.enterChannel(partnerId: partnerId!, partnerImage: '');
    } else if (type == NotificationType.REPLY.name ||
        type == NotificationType.POST_PUSH.name) {
      String? questionId = data['postId'];
      if (questionId == null) return;
      final question = await fetchQuestion(postId: int.parse(questionId));
      if (question.deleted) {
        SharedWidgets.showSnackBar('', Strings.questionRemoved);
      } else {
        if (!isLocal) {
          await Future.delayed(
              const Duration(seconds: defaultTransitionDelay), () {});
        }
        Get.to(() => QuestionPage(
              question: question,
              triggeredFrom: TriggeredFrom.push,
            ));
      }
    } else if (type == NotificationType.LIKE.name) {
      String? action = data['action'];
      if (action == null) return;
      if (isLocal) Get.offNamed('/home');

      if (action == ActionType.NEWLIKE.name) {
        TabBarController.to.currentIndex.value = Constants.likeIndex;
        // TODO: FIX THIS!!
        likePageKey.currentState?.tabController.index = 1;
      } else if (action == ActionType.ACCEPTED.name) {
        TabBarController.to.currentIndex.value = Constants.chatIndex;
      }
    } else if (type == NotificationType.EVENT.name) {
      int? initialNoticeId = int.parse(data['noticeId']);
      await Future.delayed(
          const Duration(seconds: defaultTransitionDelay), () {});
      Get.to(() => NotificationPage(initialNoticeId: initialNoticeId));
    } else if (type == NotificationType.STONE.name) {
      _presentStoneLogPage();
    } else if (type == NotificationType.PROFILE.name) {
      bool? hasStone = data['hasStone'];
      if (hasStone != null && hasStone) {
        _presentStoneLogPage();
      } else {
        if (isLocal) Get.offNamed('/home');
        TabBarController.to.currentIndex.value = Constants.talkIndex;
      }
    } else if (type == NotificationType.INVITATION.name) {
      _presentStoneLogPage();
    } else if (type == NotificationType.HOTPICKS.name) {
      if (isLocal) Get.offNamed('/home');
      TabBarController.to.currentIndex.value = Constants.findIndex;
    } else if (type == NotificationType.PROFILE_OPEN_REQUEST.name) {
      if (isLocal) Get.offNamed('/home');
      TabBarController.to.currentIndex.value = Constants.likeIndex;
      likePageKey.currentState?.tabController.index = 1;
      await Future.delayed(const Duration(milliseconds: 1000), () {});
      LikePageController.to.showAnonymousReceived = true;
      LikePageController.to.update();
    } else if (type == NotificationType.PROFILE_OPEN_ACCEPTED.name) {
      if (isLocal) Get.offNamed('/home');
      TabBarController.to.currentIndex.value = Constants.likeIndex;
      likePageKey.currentState?.tabController.index = 0;
      await Future.delayed(const Duration(milliseconds: 1000), () {});
      LikePageController.to.showAnonymousSent = true;
      LikePageController.to.update();
    } else if (type == NotificationType.PROFILE_OPEN_STANDBY.name ||
        type == NotificationType.PROFILE_OPEN_RECEIVED.name ||
        type == NotificationType.OPEN_CHAT_STANDBY.name ||
        type == NotificationType.OPEN_CHAT_RECEIVED.name) {
      TabBarController.to.currentIndex.value = Constants.talkIndex;
    } else if (type == NotificationType.FEEDBACK.name) {
      await Future.delayed(
          const Duration(seconds: defaultTransitionDelay), () {});
      _presentProfileMissionPage();
    }
  }

  void pushPost(String dynamicLink) async {
    await Future.delayed(const Duration(seconds: longTransitionDelay), () {});
    final questionId = dynamicLink.split('=').last;
    final question = await fetchQuestion(postId: int.parse(questionId));
    if (question.deleted) {
      SharedWidgets.showSnackBar('', Strings.questionRemoved);
    } else {
      Get.to(() => QuestionPage(
            question: question,
            triggeredFrom: TriggeredFrom.push,
          ));
    }
  }

  void _presentStoneLogPage() {
    if (navigatorKey.currentContext == null) return;
    Navigator.of(navigatorKey.currentContext!).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const StoneLogPage(),
      ),
    );
  }

  void _presentProfileMissionPage() {
    if (navigatorKey.currentContext == null) return;
    Navigator.of(navigatorKey.currentContext!).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const ProfileMissionPage(),
      ),
    );
  }

  void onTapNewQuestion() {
    Navigator.of(navigatorKey.currentContext!).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const PostingPage(),
      ),
    );
  }
}
