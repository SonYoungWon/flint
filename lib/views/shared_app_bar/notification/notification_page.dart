import 'package:flint/controllers/notification_page_controller.dart';
import 'package:flint/controllers/route_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:get/get.dart';
import '../../../theme/colors.dart';
import 'notice_item.dart';
import 'notice_page.dart';
import 'notification_item.dart';
import '../../../strings.dart';
import '../../shared_widgets.dart';
import 'package:flint/controllers/notice_page_controller.dart';
import '../../../../models/data_model.dart';


enum Tabs {
  notification,
  notice,
}

class NotificationPage extends StatefulWidget {
  final int? initialNoticeId;

  const NotificationPage({
    Key? key,
    this.initialNoticeId,
  }) : super(key: key);
  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> with SingleTickerProviderStateMixin {
  static const double padding = 20;
  static const double typeSelectorHeight = 32;
  static const double defaultPadding = 20;
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late final TabController _tabController = TabController(vsync: this, length: 2);

  static const tabBarTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
    letterSpacing: -0.5
  );

  static const typeSelectorTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  final List<Tab> _tabs = <Tab>[
    const Tab(text: Strings.notificationPageTitle),
    const Tab(text: Strings.noticeTitle),
  ];

  Widget get notificationTab {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scroll) {
        NotificationPageController.to.handleScrollEvent(scroll: scroll);
        return true;
      },
      child: GetBuilder<NotificationPageController>(
          init: NotificationPageController.to,
          global: false,
          builder: (controller) => controller.notifications.isEmpty
              ? SharedWidgets.emptyContentPlaceholder(
              title: Strings.hasNoNotification)
              : ListView.builder(
              key: const PageStorageKey(Tabs.notification),
              padding: EdgeInsets.only(
                  top: padding,
                  right: padding,
                  bottom: padding + MediaQuery.of(context).padding.bottom,
                  left: padding),
              scrollDirection: Axis.vertical,
              itemCount: controller.notifications.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final data = controller.prepareData(index);
                    RouteController.to.handleNotificationData(
                        data: data, isLocal: true);
                  },
                  child: NotificationItem(
                      key: ValueKey(controller.notifications[index].id),
                      index: index,
                      notification: controller.notifications[index]),
                );
              })),
    );
  }

  Widget get noticeTab {
    return Column(
      children: [
        searchBar,
        typeSelector,
        searchResultContainer
      ],
    );
  }

  Widget get searchBar {
    return Padding(
      padding: const EdgeInsets.all(defaultPadding),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: TextField(
            controller: NoticePageController.to.textEditingController,
            textInputAction: TextInputAction.search,
            cursorColor: CustomColors.grey,
            focusNode: _focusNode,
            decoration: InputDecoration(
                hintText: Strings.noticeSearchHint,
                hintStyle: SharedWidgets.searchBarHintStyle,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    CupertinoIcons.search,
                    color: CustomColors.grey,
                    size: 21,
                  ),
                ),
                suffixIcon: clearButton,
                border: SharedWidgets.searchBarBorder,
                enabledBorder: SharedWidgets.searchBarBorder,
                focusedBorder: SharedWidgets.searchBarBorder
            ),
            style: SharedWidgets.searchBarTextStyle,
            onSubmitted: (keyword) => NoticePageController.to.fetchNoticeList(keyword: keyword)
        ),
      ),
    );
  }

  Widget get clearButton {
    return IconButton(
        icon: const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(
            CupertinoIcons.xmark_circle_fill,
            color: CustomColors.grey,
            size: 20,
          ),
        ),
        splashColor: Colors.transparent,
        onPressed: () {
          if (NoticePageController.to.textEditingController.text.isEmpty) {
            _focusNode.unfocus();
          }
          NoticePageController.to.textEditingController.text = '';
        });
  }

  Widget get typeSelector {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: SizedBox(
        width: Get.width,
        height: typeSelectorHeight,
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: NoticePageController.to.noticeTypes.length,
            itemBuilder: (BuildContext context, int index) {
              return GestureDetector(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: GetBuilder<NoticePageController>(
                      init: NoticePageController.to,
                      builder: (controller) => Container(
                          decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(Radius.circular(typeSelectorHeight / 2)),
                              color: controller.selectedType == controller.noticeTypes[index]
                                  ? CustomColors.purple
                                  : CustomColors.grey),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                  _typeTitle(index),
                                  textAlign: TextAlign.center,
                                  style: typeSelectorTextStyle
                              ),
                            ),
                          ))),
                ),
                onTap: () => NoticePageController.to.onSelectType(index),
              );
            }),
      ),
    );
  }

  Widget get searchResult {
    return GetBuilder<NoticePageController>(
        init: NoticePageController.to,
        builder: (controller) {
          // Decides which result to show
          List<Notice> result;
          switch (controller.selectedType) {
            case NoticeType.ALL:
              result = controller.searchResultAll;
              break;

            case NoticeType.ANNOUNCE:
              result = controller.searchResultAnnouncement;
              break;

            case NoticeType.EVENT:
              result = controller.searchResultEvent;
              break;
          }

          return AnimatedSwitcher(
              duration: const Duration(seconds: 0),
              child: result.isEmpty
                  ? SharedWidgets.nothingFound(title: Strings.nothingFound)
                  : Padding(
                padding: const EdgeInsets.only(top: 20),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: Scrollbar(
                    controller: _scrollController,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                      child: ListView.separated(
                          key: const PageStorageKey(Tabs.notice),
                          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 20),
                          controller: _scrollController,
                          scrollDirection: Axis.vertical,
                          itemCount: result.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              child: NoticeItem(notice: result[index], keyword: controller.keyword.value),
                              onTap: () {
                                result[index].readCount++;
                                controller.update();
                                Get.to(() => NoticePage(notice: result[index], keyword: controller.keyword.value));
                                controller.readNotice(noticeId: result[index].id);
                              },
                            );
                          }),
                    ),
                  ),
                ),
              ));
        });
  }

  Widget get searchResultContainer {
    return GetBuilder<NoticePageController>(
        init: NoticePageController.to,
        builder: (controller) => Expanded(
          child: AnimatedSwitcher(
              duration: const Duration(seconds: 0),
              child: controller.isSearching
                  ? SharedWidgets.cupertinoActivityIndicator()
                  : searchResult),
        ));
  }

  String _typeTitle(int index) {
    switch (NoticePageController.to.noticeTypes[index]) {
      case NoticeType.ALL:
        return Strings.seeAll;
      case NoticeType.EVENT:
        return Strings.event;
      case NoticeType.ANNOUNCE:
        return Strings.announcement;
    }
  }

  @override
  void initState() {
    super.initState();
    NoticePageController.to.fetchNoticeList(initialNoticeId: widget.initialNoticeId);
    NotificationPageController.to.fetchNotifications(page: 0);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Scaffold(
        appBar: AppBar(
          title: TabBar(
            indicatorColor: Colors.transparent,
            unselectedLabelColor: CustomColors.lightGrey,
            controller: _tabController,
            tabs: _tabs,
            labelStyle: tabBarTitleStyle,
          ),
          automaticallyImplyLeading: false,
          backgroundColor: CustomColors.blue,
          actions: [SharedWidgets.closeButton(isWhite: true)],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [notificationTab, noticeTab],
        )
      ),
    );
  }
}

