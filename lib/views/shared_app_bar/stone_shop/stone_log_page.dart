import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../strings.dart';
// UI
import '../../shared_widgets.dart';
import 'package:flint/views/shared_app_bar/stone_shop/stone_log_item.dart';
// Controllers
import '../../../models/data_model.dart';
import 'package:flint/controllers/stone_log_page_controller.dart';
// External packages
import 'package:get/get.dart';


class StoneLogPage extends StatefulWidget {
  const StoneLogPage({
    Key? key,
  }) : super(key: key);

  @override
  State<StoneLogPage> createState() => _StoneLogPageState();
}

class _StoneLogPageState extends State<StoneLogPage> {
  static const double defaultPadding = 20;
  static const double unselectedOpacity = 0.5;
  static const animationDuration = Duration(milliseconds: 200);
  final _controller = Get.put<StoneLogPageController>(StoneLogPageController());


  static const tabTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const noLogTitleStyle = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500
  );

  final buttonStyle = ButtonStyle(
      overlayColor: MaterialStateProperty.all(Colors.transparent),
      padding: MaterialStateProperty.all(EdgeInsets.zero)
  );

  Widget get title {
    return const Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Text(
          Strings.stoneLogPageTitle,
          style: SharedWidgets.sectionTitleStyleWhite
      ),
    );
  }

  Widget get subtitle {
    return const Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Text(
            Strings.stoneLogPageSubtitle,
            style: SharedWidgets.sectionSubtitleStyleWhite
        )
    );
  }

  Widget get verticalDivider {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        color: Colors.white54,
        width: 1,
        height: 20,
      ),
    );
  }

  Widget get tabs {
    return GetBuilder<StoneLogPageController>(
        init: _controller,
        builder: (controller) => SizedBox(
          height: 50,
          child: Row(
            children: [
              AnimatedOpacity(
                opacity: _controller.selectedTab == StoneLogType.seeAll
                    ? 1.0
                    : unselectedOpacity,
                duration: animationDuration,
                child: TextButton(
                    style: buttonStyle,
                    child: const Text(
                      Strings.seeAllTabTitle,
                      style: tabTitleStyle,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _controller.selectedTab = StoneLogType.seeAll;
                      _controller.update();
                    }),
              ),
              verticalDivider,
              AnimatedOpacity(
                opacity: _controller.selectedTab == StoneLogType.spent
                    ? 1.0
                    : unselectedOpacity,
                duration: animationDuration,
                child: TextButton(
                    style: buttonStyle,
                    child: const Text(
                      Strings.spentTabTitle,
                      style: tabTitleStyle,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _controller.selectedTab = StoneLogType.spent;
                      _controller.update();
                    }),
              ),
              verticalDivider,
              AnimatedOpacity(
                opacity: _controller.selectedTab == StoneLogType.gained
                    ? 1.0
                    : unselectedOpacity,
                duration: animationDuration,
                child: TextButton(
                    style: buttonStyle,
                    child: const Text(
                      Strings.gainedTabTitle,
                      style: tabTitleStyle,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _controller.selectedTab = StoneLogType.gained;
                      _controller.update();
                    }),
              ),
            ],
          ),
        ));
  }

  Widget noLogFound(StoneLogType type) {
    String title;
    switch (type) {
      case StoneLogType.seeAll:
      case StoneLogType.spent:
        title = Strings.noLogFound;
        break;
      case StoneLogType.gained:
        title = Strings.noGainedLogFound;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.exclamationmark_bubble,
            color: Colors.white,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
              title,
              style: noLogTitleStyle,
              textAlign: TextAlign.center
          )
        ],
      ),
    );
  }

  Widget get stoneLogList {
    return GetBuilder<StoneLogPageController>(
        init: _controller,
        builder: (controller) {
          List<StoneLog> logItems;
          switch (controller.selectedTab) {
            case StoneLogType.seeAll:
              logItems = controller.logItemsAll;
              break;
            case StoneLogType.spent:
              logItems = controller.logItemsSpent;
              break;
            case StoneLogType.gained:
              logItems = controller.logItemsGained;
              break;
          }

          return Expanded(
            child: AnimatedSwitcher(
                duration: const Duration(seconds: 0),
                child: logItems.isEmpty
                    ? noLogFound(controller.selectedTab)
                    : MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scroll) {
                          controller.handleStoneLogListScrollEvent(scroll: scroll);
                          return true;
                        },
                        child: ListView.separated(
                            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 20),
                            scrollDirection: Axis.vertical,
                            itemCount: logItems.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              return StoneLogItem(
                                  stoneLog: logItems[index],
                                  isGained: logItems[index].amount >= 0);
                            }),
                      ),
                    )),
          );
        });
  }

  @override
  void initState() {
    super.initState();
    _controller.fetchStoneLog(page: 0);
  }

  @override
  void dispose() {
    Get.delete<StoneLogPageController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            elevation: 0,
            actions: [
              SharedWidgets.closeButton(isWhite: true)
            ]),
        body: Stack(
          children: [
            Image.asset(
              'assets/images/splash_bg.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    subtitle,
                    const Divider(color: Colors.white, thickness: 0, height: 0),
                    const SizedBox(height: 10),
                    tabs,
                    const SizedBox(height: 5),
                    stoneLogList
                  ],
                ),
              ),
            ),
          ],
        )
    );
  }
}