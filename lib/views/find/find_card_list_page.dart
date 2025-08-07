import 'dart:async';

import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/find_card_list_page_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/find_page_controller.dart';
import '../../controllers/my_page_controller.dart';
import '../../services/iap_service.dart';
import '../../services/remote_config_service.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../like/like_page.dart';
import '../like/profile_card.dart';
import '../shared_app_bar/my_page/my_page.dart';
import '../shared_widgets.dart';

class FindCardListPage extends StatefulWidget {
  final RecommendType type;

  const FindCardListPage({
    Key? key,
    required this.type,
  }) : super(key: key);

  @override
  State<FindCardListPage> createState() => _FindCardListPageState();
}

class _FindCardListPageState extends State<FindCardListPage> {
  late final ListViewType _listViewType;
  late final _findCardListController = Get.put(FindCardListPageController(),
      tag: Constants.findCardListPageControllerTag);
  bool _tabEnabled = true;

  static const headerStyle = TextStyle(
    height: 1.3,
    color: Colors.black54,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  @override
  void initState() {
    super.initState();
    switch (widget.type) {
      case RecommendType.active:
        _listViewType = ListViewType.active;
        break;
      case RecommendType.nearby:
        _listViewType = ListViewType.nearby;
        break;
      case RecommendType.authorized:
        _listViewType = ListViewType.authorized;
        break;
      case RecommendType.tagMatching:
        _listViewType = ListViewType.tagMatching;
        break;
      case RecommendType.newMember:
        _listViewType = ListViewType.newMember;
        break;
      case RecommendType.hotMember:
        _listViewType = ListViewType.hotMember;
        break;
    }

    // Past users will be fetched after this
    _findCardListController.fetchDefaultUsers(type: widget.type);
  }

  @override
  void dispose() {
    Get.delete<FindCardListPageController>(
        tag: Constants.findCardListPageControllerTag);
    super.dispose();
  }

  Widget get seeMoreButton {
    return SharedWidgets.iconTextButton(
        const Icon(
          Icons.refresh,
          size: 24,
          color: Colors.white,
        ),
        Strings.moreRecommendedUser,
        Colors.white,
        CustomColors.blue, () async {
      SharedWidgets.showStoneModalBottomSheet(
        type: ChargingType.moreHotPicks,
        hasEnoughStone: IapService.to.availableStone.value >=
            RemoteConfigService.to.remoteConfig
                .getInt(Constants.profileLookupKey),
        cost: RemoteConfigService.to.remoteConfig
            .getInt(Constants.moreHotpicksKey),
        onStoneUse: () =>
            _findCardListController.fetchMoreUsers(type: widget.type),
        context: context,
      );
    });
  }

  Widget get pastUserSectionHeader {
    return Padding(
      padding: const EdgeInsets.only(top: 40, bottom: 20),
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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                child: Text(Strings.seePastHotPicks, style: headerStyle),
              )),
          const Expanded(child: Divider(height: 0)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String title;
    switch (widget.type) {
      case RecommendType.active:
        title = Strings.seeMoreTitleOnline;
        break;
      case RecommendType.nearby:
        title = Strings.seeMoreTitleNearby;
        break;
      case RecommendType.authorized:
        title = Strings.seeMoreTitleCertified;
        break;
      case RecommendType.tagMatching:
        title = Strings.seeMoreTitleTagMatching;
        break;
      case RecommendType.newMember:
        title = Strings.seeMoreTitleNewMember;
        break;
      case RecommendType.hotMember:
        title = Strings.seeMoreTitleHotMember;
        break;
    }

    return Scaffold(
        appBar: AppBar(
            flexibleSpace:
                Container(decoration: SharedWidgets.gradientDecoration),
            automaticallyImplyLeading: false,
            elevation: 0,
            title: Text(
              title,
              style: SharedWidgets.pageTitleStyle,
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: SharedWidgets.backButton(),
            )),
        body: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scroll) {
            _findCardListController.handleScrollEvent(
              type: widget.type,
              scroll: scroll,
            );
            return true;
          },
          child: GetBuilder<FindCardListPageController>(
              init: _findCardListController,
              global: false,
              builder: (controller) {
                return Stack(
                  children: [
                    ListView.separated(
                      padding: EdgeInsets.only(
                        top: 20,
                        left: 10,
                        right: 10,
                        bottom: MediaQuery.of(context).padding.bottom + 20,
                      ),
                      itemCount: controller.defaultUsers2d.length +
                          controller.pastUsers2d.length +
                          2,
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        if (index < controller.defaultUsers2d.length) {
                          return Row(
                            children: [
                              GestureDetector(
                                onTap: () => _onTapProfileCard(controller
                                    .defaultUsers2d[index].first.user),
                                child: ProfileCard(
                                  type: _listViewType,
                                  user: controller
                                      .defaultUsers2d[index].first.user,
                                  distance: controller
                                      .defaultUsers2d[index].first.distance,
                                  hasPermission: controller
                                      .defaultUsers2d[index].first.permission,
                                  matchingTag: controller
                                      .defaultUsers2d[index].first.matchTag,
                                ),
                              ),
                              const Spacer(),
                              if (controller.defaultUsers2d[index].length > 1)
                                GestureDetector(
                                  onTap: () => _onTapProfileCard(
                                      controller.defaultUsers2d[index][1].user),
                                  child: ProfileCard(
                                    type: _listViewType,
                                    user: controller
                                        .defaultUsers2d[index][1].user,
                                    distance: controller
                                        .defaultUsers2d[index][1].distance,
                                    hasPermission: controller
                                        .defaultUsers2d[index][1].permission,
                                    matchingTag: controller
                                        .defaultUsers2d[index][1].matchTag,
                                  ),
                                ),
                            ],
                          );
                        } else if (index == controller.defaultUsers2d.length) {
                          return controller.defaultUsers2d.isEmpty
                              ? Container()
                              : seeMoreButton;
                        } else if (index ==
                            controller.defaultUsers2d.length + 1) {
                          return controller.pastUsers2d.isEmpty
                              ? Container()
                              : pastUserSectionHeader;
                        } else {
                          final revisedIndex =
                              index - controller.defaultUsers2d.length - 2;
                          return Row(
                            children: [
                              GestureDetector(
                                onTap: () => _onTapProfileCard(controller
                                    .pastUsers2d[revisedIndex].first.user),
                                child: ProfileCard(
                                  type: _listViewType,
                                  user: controller
                                      .pastUsers2d[revisedIndex].first.user,
                                  distance: controller
                                      .pastUsers2d[revisedIndex].first.distance,
                                  expireAt: controller.pastUsers2d[revisedIndex]
                                      .first.expiredAt,
                                  hasPermission: controller
                                      .pastUsers2d[revisedIndex]
                                      .first
                                      .permission,
                                  matchingTag: controller
                                      .pastUsers2d[revisedIndex].first.matchTag,
                                ),
                              ),
                              const Spacer(),
                              if (controller.pastUsers2d[revisedIndex].length >
                                  1)
                                GestureDetector(
                                  onTap: () => _onTapProfileCard(controller
                                      .pastUsers2d[revisedIndex][1].user),
                                  child: ProfileCard(
                                    type: _listViewType,
                                    user: controller
                                        .pastUsers2d[revisedIndex][1].user,
                                    distance: controller
                                        .pastUsers2d[revisedIndex][1].distance,
                                    expireAt: controller
                                        .pastUsers2d[revisedIndex][1].expiredAt,
                                    hasPermission: controller
                                        .pastUsers2d[revisedIndex][1]
                                        .permission,
                                    matchingTag: controller
                                        .pastUsers2d[revisedIndex][1].matchTag,
                                  ),
                                ),
                            ],
                          );
                        }
                      },
                    ),
                    if (controller.defaultUsers2d.isEmpty &&
                        controller.pastUsers2d.isEmpty)
                      SharedWidgets.rotatingBallActivityIndicator
                  ],
                );
              }),
        ));
  }

  void _onTapProfileCard(FlintUser user) async {
    if (!_tabEnabled) return;
    setState(() => _tabEnabled = false);
    Timer(const Duration(seconds: 1), () => setState(() => _tabEnabled = true));
    final didPaidBefore =
        await IapService.to.hasPermission(targetId: user.id!, noFree: true);
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => MyPage(
              user: user,
              comingFrom: ComingFrom.find,
              hideContents: !didPaidBefore)),
    );
  }
}
