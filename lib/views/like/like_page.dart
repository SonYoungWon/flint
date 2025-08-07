import 'package:flint/utilities.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../strings.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/views/like/profile_card.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import '../../controllers/my_page_controller.dart';
import 'package:flint/controllers/like_page_controller.dart';
// External packages
import 'package:get/get.dart';
import '../shared_app_bar/my_page/my_page.dart';


enum ListViewType {
  likeSent,
  likeReceived,
  anonymousSent,
  anonymousReceived,
  profile,
  active,
  nearby,
  authorized,
  tagMatching,
  newMember,
  hotMember,
}

enum SheetActionType {
  startChat,
  viewProfile,
  unmatch,
  deleteChat,
  report
}

class LikePage extends StatefulWidget {
  const LikePage({Key? key}) : super(key: key);

  @override
  State<LikePage> createState() => LikePageState();
}

class LikePageState extends State<LikePage> with TickerProviderStateMixin  {
  static const int tabCount = 3;
  static const double sidePadding = 20;
  static const fabAnimationDuration = Duration(milliseconds: 300);
  final PageStorageBucket _bucket = PageStorageBucket();
  final _likePageController = LikePageController.to;

  static const fabTitleStyle = TextStyle(
      height: 1.1,
      color: Colors.white,
      fontSize: 11,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500,
      letterSpacing: -0.3
  );

  static const dateStyle = TextStyle(
    height: 1.3,
      color: Colors.black54,
      fontSize: 13,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
  );

  final tabBarTitleStyleSelected = const TextStyle(
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final tabBarTitleStyleUnselected = const TextStyle(
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  late final TabController tabController = TabController(vsync: this, length: tabCount)
    ..addListener(_onTabChange);

  late final _fabAnimController = AnimationController(
      duration: fabAnimationDuration,
      vsync: this
  );

  late final _slideInAnimation = Tween<Offset>(
    begin: const Offset(2.5, 0.0),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _fabAnimController,
    curve: Curves.easeInOutBack,
  ));

  Widget get fabConvertTab {
    return GetBuilder<LikePageController>(
        init: _likePageController,
        global: false,
        builder: (controller) {
          String imagePath = '';
          String title = '';
          Color color = CustomColors.blue;
          if (controller.currentTabIndex == 0) {
            imagePath = controller.showAnonymousSent
                ? "assets/images/sent.png"
                : "assets/images/anonymous.png";
            title = controller.showAnonymousSent
                ? Strings.sent
                : Strings.anonymous;
            color = controller.showAnonymousSent
                ? CustomColors.blue
                : CustomColors.fabAnonymousBg;
          } else if (controller.currentTabIndex == 1) {
            imagePath = controller.showAnonymousReceived
                ? "assets/images/received.png"
                : "assets/images/anonymous.png";
            title = controller.showAnonymousReceived
                ? Strings.received
                : Strings.anonymous;
            color = controller.showAnonymousReceived
                ? CustomColors.blue
                : CustomColors.fabAnonymousBg;
          }

          return Visibility(
            visible: controller.currentTabIndex == 0 || controller.currentTabIndex == 1,
            child: SlideTransition(
              position: _slideInAnimation,
              child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                child: FloatingActionButton(
                  heroTag: null,
                  backgroundColor: color,
                  elevation: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        imagePath,
                        height: 25,
                        width: 25,
                      ),
                      Text(title,
                          maxLines: 1,
                          style: fabTitleStyle)
                    ],
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    if (controller.currentTabIndex == 0) {
                      controller.showAnonymousSent = !controller.showAnonymousSent;
                    } else if (controller.currentTabIndex == 1) {
                      controller.showAnonymousReceived = !controller.showAnonymousReceived;
                      if (controller.showAnonymousReceived) {
                        _likePageController.hasNewProfileOpenRequest = false;
                        _likePageController.checkNewProfileOpenRequest(shouldMark: false);
                      } else {
                        _likePageController.hasNewLike = false;
                        _likePageController.checkNewLikes(shouldMark: false);
                      }
                    }
                    controller.update();
                  },
                ),
              ),
            ),
          );
        });
  }

  Widget get hasNewIndicator {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: CustomColors.red,
            borderRadius: BorderRadius.all(
              Radius.circular(3.0),
            ),
          ),
        ),
      ),
    );
  }

  Widget tabBarView(ListViewType type) {
    String title = '';
    String subtitle = '';
    String image = '';

    switch (type) {
      case ListViewType.likeSent:
        title = Strings.likeSentTabTitle;
        subtitle = Strings.likeSentTabSubtitle;
        image = 'assets/images/like_sent.png';
        break;

      case ListViewType.likeReceived:
        title = Strings.likeReceivedTabTitle;
        subtitle = Strings.likeReceivedTabSubtitle;
        image = 'assets/images/like_received.png';
        break;

      case ListViewType.anonymousSent:
        title = Strings.anonymousTabTitle;
        subtitle = Strings.anonymousSentTabSubtitle;
        image = 'assets/images/anonymous_pink.png';
        break;

      case ListViewType.anonymousReceived:
        title = Strings.anonymousTabTitle;
        subtitle = Strings.anonymousReceivedTabSubtitle;
        image = 'assets/images/anonymous_pink.png';
        break;

      case ListViewType.profile:
        title = Strings.profileTabTitle;
        subtitle = Strings.profileTabSubtitle;
        image = 'assets/images/profile.png';
        break;
    }

    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: sidePadding),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Image.asset(
                    image,
                    height: 23,
                    width: 23,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                    title,
                    style: SharedWidgets.sectionTitleStyle
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: sidePadding),
            child: Text(
                subtitle,
                style: SharedWidgets.sectionSubtitleStyle
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scroll) {
                  switch(type) {
                    case ListViewType.likeSent:
                      _likePageController.handleLikeListSentScrollEvent(scroll: scroll);
                      break;
                    case ListViewType.likeReceived:
                      _likePageController.handleLikeListReceivedScrollEvent(scroll: scroll);
                      break;
                    case ListViewType.anonymousSent:
                      _likePageController.handleAnonymousSentScrollEvent(scroll: scroll);
                      break;
                    case ListViewType.anonymousReceived:
                      _likePageController.handleAnonymousReceivedScrollEvent(scroll: scroll);
                      break;
                    case ListViewType.profile:
                      _likePageController.handleProfileLookupListScrollEvent(scroll: scroll);
                      break;
                  }
                  return true;
                },
                child: GetBuilder<LikePageController>(
                    init: _likePageController,
                    global: false,
                    builder: (controller) {
                      int itemCount = 0;

                      switch(type) {
                        case ListViewType.likeSent:
                          if (controller.likeListSent2d.isEmpty) {
                            return SharedWidgets.emptyContentPlaceholder(title: Strings.hasNoLikeSent);
                          }
                          itemCount = controller.likeListSent2d.length;
                          break;

                        case ListViewType.likeReceived:
                          if (controller.likeListReceived2d.isEmpty) {
                            return SharedWidgets.emptyContentPlaceholder(title: Strings.hasNoLikeReceived);
                          }
                          itemCount = controller.likeListReceived2d.length;
                          break;

                        case ListViewType.anonymousSent:
                          if (controller.anonymousListSent2d.isEmpty) {
                            return SharedWidgets.emptyContentPlaceholder(title: Strings.hasNoAnonymousSent);
                          }
                          itemCount = controller.anonymousListSent2d.length;
                          break;

                        case ListViewType.anonymousReceived:
                          if (controller.anonymousListReceived2d.isEmpty) {
                            return SharedWidgets.emptyContentPlaceholder(title: Strings.hasNoAnonymousReceived);
                          }
                          itemCount = controller.anonymousListReceived2d.length;
                          break;

                        case ListViewType.profile:
                          if (controller.profileLookupList2d.isEmpty) {
                            return SharedWidgets.emptyContentPlaceholder(title: Strings.hasNoProfileLookup);
                          }
                          itemCount = controller.profileLookupList2d.length;
                          break;
                      }

                      return RefreshIndicator(
                        backgroundColor: CustomColors.softPink,
                        color: Colors.white,
                        displacement: 0,
                        onRefresh: () async {
                          if (type == ListViewType.likeSent) {
                            controller.refreshLikeSent();
                          } else if (type == ListViewType.likeReceived) {
                            controller.refreshLikeReceived();
                          } else if (type == ListViewType.profile) {
                            controller.refreshProfileLookup();
                          } else if (type == ListViewType.anonymousSent) {
                            controller.refreshAnonymousSent();
                          } else if (type == ListViewType.anonymousReceived) {
                            controller.refreshAnonymousReceived();
                          }
                        },
                        child: ListView.separated(
                            key: PageStorageKey(type.name),
                            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 80),
                            itemCount: itemCount,
                            separatorBuilder: (context, index) {
                              int? previousCreatedAt;
                              int? createdAt;

                              if (type == ListViewType.likeSent && controller.likeListSent2d[index].isNotEmpty) {
                                previousCreatedAt = controller.likeListSent2d[index].first.createdAt;
                              } else if (type == ListViewType.likeReceived && controller.likeListReceived2d[index].isNotEmpty) {
                                previousCreatedAt = controller.likeListReceived2d[index].first.createdAt;
                              } else if (type == ListViewType.profile && controller.profileLookupList2d[index].isNotEmpty) {
                                previousCreatedAt = controller.profileLookupList2d[index].first.createdAt;
                              } else if (type == ListViewType.anonymousSent && controller.anonymousListSent2d[index].isNotEmpty) {
                                previousCreatedAt = controller.anonymousListSent2d[index].first.createdAt;
                              } else if (type == ListViewType.anonymousReceived && controller.anonymousListReceived2d[index].isNotEmpty) {
                                previousCreatedAt = controller.anonymousListReceived2d[index].first.createdAt;
                              }

                              if (type == ListViewType.likeSent && controller.likeListSent2d.length > index + 1) {
                                createdAt = controller.likeListSent2d[index + 1].first.createdAt;
                              } else if (type == ListViewType.likeReceived && controller.likeListReceived2d.length > index + 1) {
                                createdAt = controller.likeListReceived2d[index + 1].first.createdAt;
                              } else if (type == ListViewType.profile && controller.profileLookupList2d.length > index + 1) {
                                createdAt = controller.profileLookupList2d[index + 1].first.createdAt;
                              } else if (type == ListViewType.anonymousSent && controller.anonymousListSent2d.length > index + 1) {
                                createdAt = controller.anonymousListSent2d[index + 1].first.createdAt;
                              } else if (type == ListViewType.anonymousReceived && controller.anonymousListReceived2d.length > index + 1) {
                                createdAt = controller.anonymousListReceived2d[index + 1].first.createdAt;
                              }

                              if (createdAt == null) return const SizedBox();
                              final dateString = Utilities.groupingDateFromMilliseconds(createdAt);

                              if (previousCreatedAt != null &&
                                  dateString == Utilities.groupingDateFromMilliseconds(previousCreatedAt)) {
                                return const SizedBox(height: 10);
                              }

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 25),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Expanded(child: Divider(height: 0)),
                                    Container(
                                        decoration: const BoxDecoration(
                                          color: CustomColors.superLightGrey0,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(20),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                                          child: Text(dateString, style: dateStyle),
                                        )),
                                    const Expanded(child: Divider(height: 0)),
                                  ],
                                ),
                              );
                            },
                            itemBuilder: (BuildContext context, int index) {
                              int? indexModifiedFirst;
                              int? indexModifiedSecond;
                              FlintUser? userFirst;
                              FlintUser? userSecond;
                              String? randomNameFirst;
                              String? randomNameSecond;
                              int? postIdFirst;
                              int? postIdSecond;
                              int? acceptedAtFirst;
                              int? acceptedAtSecond;
                              int? createdAtFirst;
                              int? createdAtSecond;
                              bool? premiumFirst;
                              bool? premiumSecond;
                              String? messageFirst;
                              String? messageSecond;
                              bool hasFirst = false;
                              bool hasSecond = false;

                              if (type == ListViewType.likeSent) {
                                if (controller.likeListSent2d[index].isNotEmpty) {
                                  hasFirst = true;
                                  indexModifiedFirst = controller.likeListSent.indexWhere((item) => item.id == controller.likeListSent2d[index].first.id);
                                  userFirst = controller.likeListSent2d[index].first.user;
                                  premiumFirst = controller.likeListSent2d[index].first.premium;
                                  messageFirst = controller.likeListSent2d[index].first.message;
                                }
                                if (controller.likeListSent2d[index].length > 1) {
                                  hasSecond = true;
                                  indexModifiedSecond = controller.likeListSent.indexWhere((item) => item.id == controller.likeListSent2d[index][1].id);
                                  userSecond = controller.likeListSent2d[index][1].user;
                                  premiumSecond = controller.likeListSent2d[index][1].premium;
                                  messageSecond = controller.likeListSent2d[index][1].message;
                                }
                              } else if (type == ListViewType.likeReceived) {
                                if (controller.likeListReceived2d[index].isNotEmpty) {
                                  hasFirst = true;
                                  indexModifiedFirst = controller.likeListReceived.indexWhere((item) => item.id == controller.likeListReceived2d[index].first.id);
                                  userFirst = controller.likeListReceived2d[index].first.user;
                                  premiumFirst = controller.likeListReceived2d[index].first.premium;
                                  messageFirst = controller.likeListReceived2d[index].first.message;
                                }
                                if (controller.likeListReceived2d[index].length > 1) {
                                  hasSecond = true;
                                  indexModifiedSecond = controller.likeListReceived.indexWhere((item) => item.id == controller.likeListReceived2d[index][1].id);
                                  userSecond = controller.likeListReceived2d[index][1].user;
                                  premiumSecond = controller.likeListReceived2d[index][1].premium;
                                  messageSecond = controller.likeListReceived2d[index][1].message;
                                }
                              } else if (type == ListViewType.profile) {
                                if (controller.profileLookupList2d[index].isNotEmpty) {
                                  hasFirst = true;
                                  indexModifiedFirst = controller.profileLookupList.indexWhere((item) => item.createdAt == controller.profileLookupList2d[index].first.createdAt);
                                  userFirst = controller.profileLookupList2d[index].first.user;
                                  createdAtFirst = controller.profileLookupList2d[index].first.createdAt;
                                }
                                if (controller.profileLookupList2d[index].length > 1) {
                                  hasSecond = true;
                                  indexModifiedSecond = controller.profileLookupList.indexWhere((item) => item.createdAt == controller.profileLookupList2d[index][1].createdAt);
                                  userSecond = controller.profileLookupList2d[index][1].user;
                                  createdAtSecond = controller.profileLookupList2d[index][1].createdAt;
                                }
                              } else if (type == ListViewType.anonymousSent) {
                                if (controller.anonymousListSent2d[index].isNotEmpty) {
                                  hasFirst = true;
                                  indexModifiedFirst = controller.anonymousListSent.indexWhere((item) => item.id == controller.anonymousListSent2d[index].first.id);
                                  userFirst = controller.anonymousListSent2d[index].first.receiver;
                                  acceptedAtFirst = controller.anonymousListSent2d[index].first.acceptedAt;
                                  randomNameFirst = controller.anonymousListSent2d[index].first.randomName;
                                  postIdFirst = controller.anonymousListSent2d[index].first.postId;
                                }
                                if (controller.anonymousListSent2d[index].length > 1) {
                                  hasSecond = true;
                                  indexModifiedSecond = controller.anonymousListSent.indexWhere((item) => item.id == controller.anonymousListSent2d[index][1].id);
                                  userSecond = controller.anonymousListSent2d[index][1].receiver;
                                  acceptedAtSecond = controller.anonymousListSent2d[index][1].acceptedAt;
                                  randomNameSecond = controller.anonymousListSent2d[index][1].randomName;
                                  postIdSecond = controller.anonymousListSent2d[index][1].postId;
                                }
                              } else if (type == ListViewType.anonymousReceived) {
                                if (controller.anonymousListReceived2d[index].isNotEmpty) {
                                  hasFirst = true;
                                  indexModifiedFirst = controller.anonymousListReceived.indexWhere((item) => item.id == controller.anonymousListReceived2d[index].first.id);
                                  userFirst = controller.anonymousListReceived2d[index].first.sender;
                                  acceptedAtFirst = controller.anonymousListReceived2d[index].first.acceptedAt;
                                  postIdFirst = controller.anonymousListReceived2d[index].first.postId;
                                }
                                if (controller.anonymousListReceived2d[index].length > 1) {
                                  hasSecond = true;
                                  indexModifiedSecond = controller.anonymousListReceived.indexWhere((item) => item.id == controller.anonymousListReceived2d[index][1].id);
                                  userSecond = controller.anonymousListReceived2d[index][1].sender;
                                  acceptedAtSecond = controller.anonymousListReceived2d[index][1].acceptedAt;
                                  postIdSecond = controller.anonymousListReceived2d[index][1].postId;
                                }
                              }

                              if (!hasFirst && !hasSecond) return const SizedBox();

                              return Row(
                                children: [
                                  if (hasFirst)
                                    GestureDetector(
                                      onTap: () {
                                        if (type == ListViewType.profile) {
                                          SharedWidgets.onTapProfileImage(
                                              user: userFirst!,
                                              profileLookupIndex: indexModifiedFirst);
                                        } else if (type == ListViewType.anonymousSent) {
                                          if (acceptedAtFirst == null) {
                                            SharedWidgets.showSnackBar(
                                                Strings.notYetAcceptedTitle,
                                                Strings.notYetAcceptedContent);
                                          } else {
                                            _pushMyPage(userFirst!);
                                          }
                                        } else if (type == ListViewType.anonymousReceived) {
                                          _pushMyPage(userFirst!);
                                        } else if (type == ListViewType.likeReceived) {
                                            SharedWidgets.onTapProfileImage(
                                              user: userFirst!,
                                              premium: controller.likeListReceived2d[index].first.premium,
                                            );
                                          } else {
                                          SharedWidgets.onTapProfileImage(user: userFirst!);
                                        }
                                      },
                                      child: ProfileCard(
                                        key: ValueKey(indexModifiedFirst!),
                                        type: type,
                                        index: indexModifiedFirst!,
                                        user: userFirst!,
                                        randomName: randomNameFirst,
                                        postId: postIdFirst,
                                        acceptedAt: acceptedAtFirst,
                                        createAt: createdAtFirst,
                                        premium: premiumFirst,
                                        message: messageFirst,
                                        hasPermission:
                                        type == ListViewType.profile
                                            ? controller.profileLookupList[indexModifiedFirst].hasPermission
                                            : null,
                                      )),
                                  const Spacer(),
                                  if (hasSecond)
                                    GestureDetector(
                                        onTap: () {
                                          if (type == ListViewType.profile) {
                                            SharedWidgets.onTapProfileImage(
                                                user: userSecond!,
                                                profileLookupIndex: indexModifiedSecond);
                                          } else if (type == ListViewType.anonymousSent) {
                                            if (acceptedAtSecond == null) {
                                              SharedWidgets.showSnackBar(
                                                  Strings.notYetAcceptedTitle,
                                                  Strings.notYetAcceptedContent);
                                            } else {
                                              _pushMyPage(userSecond!);
                                            }
                                          } else if (type == ListViewType.anonymousReceived) {
                                            _pushMyPage(userSecond!);
                                          } else if (type == ListViewType.likeReceived) {
                                            SharedWidgets.onTapProfileImage(
                                              user: userSecond!,
                                              premium: controller.likeListReceived2d[index][1].premium,
                                            );
                                          } else {
                                            SharedWidgets.onTapProfileImage(user: userSecond!);
                                          }
                                        },
                                        child: ProfileCard(
                                          key: ValueKey(indexModifiedSecond!),
                                          type: type,
                                          index: indexModifiedSecond!,
                                          user: userSecond!,
                                          randomName: randomNameSecond,
                                          postId: postIdSecond,
                                          acceptedAt: acceptedAtSecond,
                                          createAt: createdAtSecond,
                                          premium: premiumSecond,
                                          message: messageSecond,
                                          hasPermission:
                                          type == ListViewType.profile
                                              ? controller.profileLookupList[indexModifiedSecond].hasPermission
                                              : null,
                                        ))
                                ],
                              );
                            }),
                      );
                    })),
          )
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    tabController.index = 1;
    _likePageController.refreshLikeSent();
    _likePageController.refreshLikeReceived();
    _likePageController.refreshAnonymousSent();
    _likePageController.refreshAnonymousReceived();
    _likePageController.refreshProfileLookup();
    _likePageController.watchNewData();
  }

  @override
  void dispose() {
    tabController.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LikePageController>(
        init: _likePageController,
        global: false,
        builder: (controller) {
          return Scaffold(
            backgroundColor: CustomColors.blue,
            appBar: SharedWidgets.appBar(context),
            floatingActionButton: fabConvertTab,
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            body: PageStorage(
              bucket: _bucket,
              child: Column(
                children: [
                  Material(
                    color: CustomColors.blue,
                    child: TabBar(
                      controller: tabController,
                      indicatorColor: CustomColors.blue,
                      indicatorWeight: 3,
                      indicatorPadding: EdgeInsets.zero,
                      padding: EdgeInsets.zero,
                      labelColor: Colors.white,
                      labelPadding: EdgeInsets.zero,
                      unselectedLabelColor: Colors.white54,
                      labelStyle: tabBarTitleStyleSelected,
                      unselectedLabelStyle: tabBarTitleStyleUnselected,
                      tabs: [
                        /// Sent
                        Tab(
                            child: SizedBox(
                              width: Get.width / tabCount,
                              child: controller.likeCountSent > 0 || controller.anonymousCountSent > 0
                                  ? Text(
                                  '${Strings.sent}(${Utilities.numberFormatter.format(controller.likeCountSent + controller.anonymousCountSent)})',
                                  maxLines: 1,
                                  textAlign: TextAlign.center)
                                  : const Text(Strings.sent,
                                  maxLines: 1, textAlign: TextAlign.center),
                            )),

                        /// Received
                        Stack(
                          children: [
                            Tab(
                                child: SizedBox(
                                  width: Get.width / tabCount,
                                  child: controller.likeCountReceived > 0 || controller.anonymousCountReceived > 0
                                      ? Text(
                                      '${Strings.received}(${Utilities.numberFormatter.format(controller.likeCountReceived + controller.anonymousCountReceived)})',
                                      maxLines: 1,
                                      textAlign: TextAlign.center)
                                      : const Text(Strings.received,
                                      maxLines: 1, textAlign: TextAlign.center),
                                )),
                            if (controller.hasNewLike || controller.hasNewProfileOpenRequest) hasNewIndicator
                          ],
                        ),

                        /// Profile
                        Stack(
                          children: [
                            Tab(
                                child: SizedBox(
                                  width: Get.width / tabCount,
                                  child: controller.profileLookupCount > 0
                                      ? Text(
                                    '${Strings.profile}(${Utilities.numberFormatter.format(controller.profileLookupCount)})',
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                  )
                                      : const Text(Strings.profile,
                                      maxLines: 1, textAlign: TextAlign.center),
                                )),
                            if (controller.hasNewProfileLookup) hasNewIndicator
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        controller.showAnonymousSent
                            ? tabBarView(ListViewType.anonymousSent)
                            : tabBarView(ListViewType.likeSent),
                        controller.showAnonymousReceived
                            ? tabBarView(ListViewType.anonymousReceived)
                            : tabBarView(ListViewType.likeReceived),
                        tabBarView(ListViewType.profile),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }

  void _pushMyPage(FlintUser user) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => MyPage(
              user: user,
              comingFrom: ComingFrom.like,
              hideContents: false)),
    );
  }

  void _onTabChange() {
    if (tabController.indexIsChanging) return;

    _likePageController.currentTabIndex = tabController.index;

    switch(tabController.index) {
      case 0:
        _fabAnimController.animateTo(1.0);
        break;

      case 1:
        _fabAnimController.animateTo(1.0);
        if (_likePageController.showAnonymousReceived) {
          _likePageController.hasNewProfileOpenRequest = false;
          _likePageController.checkNewProfileOpenRequest(shouldMark: false);
        } else {
          _likePageController.hasNewLike = false;
          _likePageController.checkNewLikes(shouldMark: false);
        }
        break;

      case 2:
        _fabAnimController.animateTo(-1.0);
        _likePageController.hasNewProfileLookup = false;
        // TODO: Move this code to Push Service at line 182 when push ready
        _likePageController.checkNewProfileLookups(shouldMark: false);
        break;
    }

    _likePageController.update();
  }
}
