import 'package:flint/controllers/chat_page_controller.dart';
import 'package:flint/controllers/find_page_controller.dart';
import 'package:flint/controllers/invite_page_controller.dart';
import 'package:flint/controllers/media_controller.dart';
import 'package:flint/controllers/message_list_page_controller.dart';
import 'package:flint/controllers/notification_page_controller.dart';
import 'package:flint/controllers/profile_mission_controller.dart';
import 'package:flint/controllers/report_controller.dart';
import 'package:flint/controllers/settings_controller.dart';
import 'package:flint/controllers/tab_bar_controller.dart';
import 'package:flint/services/debounce_service.dart';
import 'package:flint/services/dynamic_link_service.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/services/feed_service.dart';
import 'package:flint/services/free_stone_service.dart';
import 'package:flint/services/location_service.dart';
import 'package:flint/services/push_service.dart';
import 'package:flint/services/remote_config_service.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:get/get.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../controllers/community_page_controller.dart';
import '../controllers/home_page_controller.dart';
import '../controllers/like_page_controller.dart';
import '../controllers/notice_page_controller.dart';
import '../controllers/route_controller.dart';
import '../controllers/talk_page_controller.dart';

class InitialBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<UserInfoService>(UserInfoService(), permanent: true);
    Get.put<ChatPageController>(ChatPageController(), permanent: true);
    Get.put<MessageListPageController>(MessageListPageController(),
        permanent: true);
    Get.put<MessageListController>(MessageListController(), permanent: true);
    Get.put<LikePageController>(LikePageController(), permanent: true);
    Get.put<TalkPageController>(TalkPageController(), permanent: true);
    Get.put<TabBarController>(TabBarController(), permanent: true);
    Get.put<PushService>(PushService(), permanent: true);
    Get.put<FindPageController>(FindPageController(), permanent: true);
    Get.put<FeedService>(FeedService(), permanent: true);
    Get.put<FreeStoneService>(FreeStoneService(), permanent: true);
    Get.put<LocationService>(LocationService());
    Get.put<RemoteConfigService>(RemoteConfigService(), permanent: true);
    Get.put<CommunityPageController>(CommunityPageController(),
        permanent: true);
    Get.put<EventService>(EventService(), permanent: true);
    // lazyPut should be set to fenix because they should be available when users sign out and sign in again
    Get.lazyPut<DynamicLinkService>(() => DynamicLinkService(), fenix: true);
    Get.lazyPut<HomePageController>(() => HomePageController(), fenix: true);
    Get.lazyPut<RouteController>(() => RouteController(), fenix: true);
    Get.lazyPut<MediaController>(() => MediaController(), fenix: true);
    Get.lazyPut<ReportController>(() => ReportController(), fenix: true);
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
    Get.lazyPut<NotificationPageController>(() => NotificationPageController(),
        fenix: true);
    Get.lazyPut<NoticePageController>(() => NoticePageController(),
        fenix: true);
    Get.lazyPut<InvitePageController>(() => InvitePageController(),
        fenix: true);
    Get.lazyPut<DebounceService>(() => DebounceService(), fenix: true);
    Get.lazyPut<ProfileMissionController>(() => ProfileMissionController(),
        fenix: true);
  }
}
