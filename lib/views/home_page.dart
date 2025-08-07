import 'dart:async';
import 'dart:io';

import 'package:badges/badges.dart' as badges;
import 'package:badges/badges.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/community_page_controller.dart';
import 'package:flint/controllers/find_page_controller.dart';
import 'package:flint/controllers/home_page_controller.dart';
import 'package:flint/controllers/like_page_controller.dart';
import 'package:flint/controllers/message_list_page_controller.dart';
import 'package:flint/controllers/tab_bar_controller.dart';
import 'package:flint/models/tab_bar_items.dart';
import 'package:flint/services/chat_service.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/services/free_stone_service.dart';
import 'package:flint/services/iap_service.dart';
// Controllers
import 'package:flint/services/location_service.dart';
import 'package:flint/services/user_info_service.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/views/tutorial/tutorial_page.dart';
import 'package:flint/views/widgets/notice_popup.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
// External packages
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screen_capture_event/screen_capture_event.dart';

import '../controllers/route_controller.dart';
import '../services/push_service.dart';
import '../services/remote_config_service.dart';
import '../strings.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const int tutorialDelaySeconds = 2;
  static const int popupDelaySeconds = 4;
  static const animationDuration = Duration(milliseconds: 200);
  final _screenshotListener = ScreenCaptureEvent();
  bool _didShowClosingWarning = false;
  Timer? _willPopTimer;

  static const rejectionReasonStyle = TextStyle(
    fontSize: 15,
    color: CustomColors.greyDark,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget get noticePopup {
    return GetBuilder<HomePageController>(
        builder: (controller) => AnimatedSwitcher(
            duration: animationDuration,
            child: controller.notice != null
                ? Stack(
                    children: [
                      Container(color: Colors.black.withOpacity(0.7)),
                      NoticePopup(notice: controller.notice!)
                    ],
                  )
                : IgnorePointer(child: Container())));
  }

  Widget chatIconWithBadge({required Widget icon}) {
    return Obx(() => badges.Badge(
          badgeStyle: BadgeStyle(
            badgeColor: CustomColors.red,
            shape: BadgeShape.circle,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
            borderRadius: BorderRadius.circular(10),
            elevation: 1,
          ),
          badgeAnimation: const BadgeAnimation.scale(),
          // animationDuration: animationDuration,
          position: BadgePosition.topEnd(top: -3, end: -3),
          showBadge: MessageListPageController.to.noteCount.value > 0,
          child: icon,
        ));
  }

  Widget likeIconWithBadge({required Widget icon}) {
    return GetBuilder<LikePageController>(
        init: LikePageController.to,
        global: false,
        builder: (controller) {
          return badges.Badge(
            badgeStyle: BadgeStyle(
              badgeColor: CustomColors.red,
              shape: BadgeShape.circle,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
              borderRadius: BorderRadius.circular(10),
              elevation: 1,
            ),
            badgeAnimation: const BadgeAnimation.scale(),
            position: BadgePosition.topEnd(top: -3, end: -3),
            showBadge: controller.hasNewLike ||
                controller.hasNewProfileOpenRequest ||
                controller.hasNewProfileLookup,
            child: icon,
          );
        });
  }

  Widget get hotTimeMark {
    return Obx(() {
      return Positioned(
        bottom: MediaQuery.of(context).padding.bottom +
            kBottomNavigationBarHeight -
            8,
        right: Platform.isIOS ? Get.width * 0.041 : Get.width * 0.033,
        child: AnimatedOpacity(
          opacity: HomePageController.to.showBadge.value ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: Image.asset(
            'assets/images/hot_time.png',
            width: 50,
            fit: BoxFit.fitWidth,
          ),
        ),
      );
    });
  }

  List<BottomNavigationBarItem> _tabBarItems() {
    List<BottomNavigationBarItem> items = [];

    for (final item in TabBarItem.items) {
      BottomNavigationBarItem bottomNavigationBarItem;
      if (item.type == TabBarItemType.chat) {
        bottomNavigationBarItem = BottomNavigationBarItem(
          label: item.title,
          activeIcon: chatIconWithBadge(icon: item.activeIcon),
          icon: chatIconWithBadge(icon: item.inactiveIcon),
        );
      } else if (item.type == TabBarItemType.like) {
        bottomNavigationBarItem = BottomNavigationBarItem(
          label: item.title,
          activeIcon: likeIconWithBadge(icon: item.activeIcon),
          icon: likeIconWithBadge(icon: item.inactiveIcon),
        );
      } else {
        bottomNavigationBarItem = BottomNavigationBarItem(
          label: item.title,
          activeIcon: item.activeIcon,
          icon: item.inactiveIcon,
        );
      }
      items.add(bottomNavigationBarItem);
    }

    return items;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      _onAppStart();
      // TODO: uncomment this when publish
      // Belows are executed only when app resumes.
      MessageListPageController.to.fetchUserMessageAllCount();
      FindPageController.to.fetchHotPicks();
      CommunityPageController.to.updateHasNew();
    }
  }

  @override
  void initState() {
    super.initState();
    _onAppStart();

    if (Platform.isAndroid) {
      IapService.to.restorePurchases();
    }
    WidgetsBinding.instance.addObserver(this);
    LocationService.to.updateLocation();
    PushService.to.requestPushPermission();
    PushService.to.updateFcmToken();

    final launchCount = GetStorage().read(Constants.launchCountKey);
    if (launchCount != null && launchCount == 1) {
      Future.delayed(const Duration(seconds: tutorialDelaySeconds), () {
        _presentTutorial();
      });
    }

    // Background or Foreground State
    FirebaseDynamicLinks.instance.onLink.listen((dynamicLinkData) {
      //debugPrint('SHARED LINK : ${dynamicLinkData.link.toString()}');
      final controller = Get.put<RouteController>(RouteController());
      controller.pushPost(dynamicLinkData.link.toString());
    }).onError((error) {
      debugPrint('Deep Link Error : $error');
    });

    _screenshotListener.addScreenShotListener((_) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.screenshotWarning);
    });
    _screenshotListener.watch();

    _removeSharedImage();
    _fetchRemoteConfig();

    EventService.to.setUserProperties().then((_) {
      EventService.to.logEvent(type: EventLogType.login);
    });

    EventService.to.requestATTPermission();
  }

  Future<bool> _onTapSystemBackButton() async {
    if (_didShowClosingWarning) return true;
    SharedWidgets.showBottomSnackBar(
        title: Strings.closingWarning, context: context);
    _didShowClosingWarning = true;
    _willPopTimer = Timer.periodic(const Duration(seconds: 3), (Timer t) {
      _didShowClosingWarning = false;
      t.cancel();
    });
    return false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _screenshotListener.dispose();
    _willPopTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: Platform.isAndroid ? _onTapSystemBackButton : null,
      child: Stack(
        children: [
          Scaffold(
            // To avoid momentarily white space at the bottom when keyboard open
            // on FeedPage
            resizeToAvoidBottomInset: false,
            body: Stack(
              children: [
                Obx(() => IndexedStack(
                      index: TabBarController.to.currentIndex.value,
                      children: [
                        for (final item in TabBarItem.items) item.page,
                      ],
                    )),
                noticePopup
              ],
            ),
            bottomNavigationBar: Theme(
              data: Theme.of(context).copyWith(
                highlightColor: Colors.transparent,
                canvasColor: Colors.white,
              ),
              child: Obx(() => BottomNavigationBar(
                    type: BottomNavigationBarType.fixed,
                    currentIndex: TabBarController.to.currentIndex.value,
                    onTap: (index) {
                      if (HomePageController.to.notice != null) return;
                      if (index == Constants.likeIndex &&
                          TabBarController.to.currentIndex.value ==
                              Constants.likeIndex) {
                        HomePageController.to.refreshFeeds();
                      }
                      TabBarController.to.currentIndex.value = index;
                    },
                    items: _tabBarItems(),
                    // themes
                    showSelectedLabels: true,
                    showUnselectedLabels: true,
                    selectedItemColor: CustomColors.purple,
                    unselectedItemColor: Colors.grey,
                    selectedLabelStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                    ),
                    landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
                  )),
            ),
          ),
          hotTimeMark,
        ],
      ),
    );
  }

  /// Also called for the initial launch
  void _onAppStart() {
    UserInfoService.to.fetchUserInfo().then((_) {
      if (UserInfoService.to.user.value.banned) {
        Future.delayed(const Duration(seconds: popupDelaySeconds - 1), () {
          _showBannedPopup();
        });
      }
    });

    final launchCount = GetStorage().read(Constants.launchCountKey);
    if (launchCount != null &&
        launchCount > 1 &&
        !UserInfoService.to.user.value.banned) {
      HomePageController.to.showNoticePopupIfNeeded();
      FreeStoneService.to.claimDailyStone();
    }

    if (UserInfoService.to.user.value.profileMakeUp != null &&
        !UserInfoService.to.user.value.banned) {
      Future.delayed(const Duration(seconds: popupDelaySeconds), () {
        _showProfileRejectionPopup(
            UserInfoService.to.user.value.profileMakeUp!);
      });
    }

    if (Platform.isIOS) {
      FlutterAppBadger.removeBadge();
    }

    FindPageController.to.fetchHotPicks();
    FindPageController.to.fetchPastHotPicks(page: 0);
    IapService.to.checkAvailableStone();
    ChatService.to.pollChatStateIfNeeded();
  }

  /// Fetch Firebase Remote config and decides to show SearchBar or not
  void _fetchRemoteConfig() async {
    await RemoteConfigService.to.initConfig();
    final minVersion =
        RemoteConfigService.to.remoteConfig.getString(Constants.minVersionKey);

    final shouldUpdate = await Utilities.shouldUpdate(minVersion);
    if (shouldUpdate) {
      Future.delayed(const Duration(seconds: popupDelaySeconds + 1), () {
        _showForceUpgradePopup();
      });
    }
  }

  // Delete saved shared image everytime app launches
  Future<void> _removeSharedImage() async {
    final documentDirectory = await getApplicationDocumentsDirectory();
    final file = File(documentDirectory.path + Constants.sharedImageSuffix);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _presentTutorial() {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (_) => const Material(
        type: MaterialType.transparency,
        child: TutorialPage(),
      ),
    );
  }

  void _showForceUpgradePopup() {
    Widget updateButton = OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: Size(Get.width - 90, 44),
        side: const BorderSide(width: 0.0, color: Colors.transparent),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: CustomColors.blue,
        textStyle: SharedWidgets.popupButtonTextStyle,
      ),
      onPressed: () {
        HomePageController.to.launchUpdatePage();
      },
      child: const Text(Strings.update),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.center,
        title: const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            Strings.forceUpdateTitle,
            style: SharedWidgets.popupTitleStyle,
          ),
        ),
        content: SizedBox(
          width: Get.width - 80,
          child: const Text(
            Strings.forceUpdateSubtitle,
            style: SharedWidgets.popupSubtitleStyle,
          ),
        ),
        actions: [updateButton],
      ),
    );
  }

  void _showProfileRejectionPopup(String reason) {
    final scrollController = ScrollController();

    showDialog(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.center,
        title: const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            Strings.profileRejected,
            style: SharedWidgets.popupTitleStyle,
          ),
        ),
        content: SizedBox(
          width: Get.width - 40,
          height: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              children: [
                Container(
                  alignment: Alignment.bottomCenter,
                  height: 80,
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: Scrollbar(
                      thumbVisibility: true,
                      controller: scrollController,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        scrollDirection: Axis.vertical,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Text(
                            reason,
                            style: rejectionReasonStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  color: CustomColors.blue,
                  height: 1,
                ),
                const SizedBox(height: 5),
                const Row(
                  children: [
                    Icon(
                      CupertinoIcons.check_mark_circled,
                      color: CustomColors.blue,
                      size: 20,
                    ),
                    SizedBox(width: 5),
                    Text(
                      Strings.whatToFix,
                      style: SharedWidgets.popupSubtitleStyle,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [SharedWidgets.editProfileButton(context)],
      ),
    );
  }

  void _showBannedPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => WillPopScope(
        onWillPop: () => Future.value(false),
        child: AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          actionsPadding: const EdgeInsets.symmetric(vertical: 10),
          actionsAlignment: MainAxisAlignment.center,
          title: const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              Strings.bannedTitle,
              style: SharedWidgets.popupTitleStyle,
            ),
          ),
          content: SizedBox(
            width: Get.width - 40,
            height: 120,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                Strings.bannedContent,
                style: SharedWidgets.popupSubtitleStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
