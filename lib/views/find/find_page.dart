import 'dart:async';

import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/user_info_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/find/find_card_list_page.dart';
import 'package:flint/views/find/hot_picks_item.dart';
import 'package:flint/views/find/past_hot_picks_item.dart';
import 'package:flint/views/find/top_banner.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
// External packages
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../controllers/find_page_controller.dart';
// Controllers
import '../../services/iap_service.dart';
import '../../services/location_service.dart';
import '../../services/remote_config_service.dart';
import '../../strings.dart';
// UI
import '../shared_widgets.dart';

class FindPage extends StatefulWidget {
  const FindPage({Key? key}) : super(key: key);

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  static const animationDuration = Duration(milliseconds: 200);
  static const double defaultPadding = 20;
  static const double seeMoreButtonHeight = 48;
  late final double hotPicksItemHeight = (Get.width - defaultPadding * 2) * 0.7;
  late final seeMoreButtonWidth = ((Get.width - defaultPadding * 2) - 20) / 3;
  bool _showActivityIndicator = false;

  static const hotPicksNicknameStyle = TextStyle(
    color: Colors.black,
    fontSize: 17.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const hotPicksSuffixStyle = TextStyle(
    color: Colors.black,
    fontSize: 17.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const seeMoreTitleStyle = TextStyle(
    color: Colors.black,
    fontSize: 15.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const seeMoreButtonStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 12.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget seeMoreButton(RecommendType type) {
    final String image;
    final Color color;
    final String title;
    final String subtitle;

    switch (type) {
      case RecommendType.active:
        image = 'assets/images/find_online.png';
        title = Strings.seeMoreTitleOnline;
        color = Colors.red;
        subtitle = Strings.seeMoreSubtitleOnline;
        break;

      case RecommendType.nearby:
        image = 'assets/images/find_nearby.png';
        title = Strings.seeMoreTitleNearby;
        color = CustomColors.blue;
        subtitle = Strings.seeMoreSubtitleNearby;
        break;

      case RecommendType.authorized:
        image = 'assets/images/find_certified.png';
        title = Strings.seeMoreTitleCertified;
        color = CustomColors.softPink;
        subtitle = Strings.seeMoreSubtitleCertified;
        break;

      case RecommendType.tagMatching:
        image = 'assets/images/find_tag_matching.png';
        title = Strings.seeMoreTitleTagMatching;
        color = CustomColors.lightNavy;
        subtitle = Strings.seeMoreSubtitleTagMatching;
        break;

      case RecommendType.newMember:
        image = 'assets/images/find_new_member.png';
        title = Strings.seeMoreTitleNewMember;
        color = CustomColors.amber;
        subtitle = Strings.seeMoreSubtitleNewMember;
        break;

      case RecommendType.hotMember:
        image = 'assets/images/find_hot_member.png';
        title = Strings.seeMoreTitleHotMember;
        color = CustomColors.pinkyRed;
        subtitle = Strings.seeMoreSubtitleHotMember;
        break;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        if (_showActivityIndicator) return;

        if (type == RecommendType.nearby) {
          setState(() => _showActivityIndicator = true);

          LocationService.to.updateLocation().then((_) {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (BuildContext context) => FindCardListPage(type: type),
              ),
            );
          }).onError((error, _) {
            _showChangeSettingPopup();
          }).whenComplete(() {
            setState(() => _showActivityIndicator = false);
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (BuildContext context) => FindCardListPage(type: type),
            ),
          );
        }
      },
      child: SizedBox(
        width: double.infinity,
        height: seeMoreButtonHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Image.asset(
                  image,
                  width: 35,
                  height: 35,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 8),
                Text(title, style: seeMoreTitleStyle),
                const Spacer(),
                Container(
                    height: 25,
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(100)),
                        color: color),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Center(
                        child: Text(subtitle,
                            textAlign: TextAlign.center,
                            style: seeMoreButtonStyle),
                      ),
                    ))
              ],
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: Divider(height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget get seeMoreButtons {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Column(
        children: [
          // seeMoreButton(RecommendType.active),
          seeMoreButton(RecommendType.nearby),
          seeMoreButton(RecommendType.authorized),
          seeMoreButton(RecommendType.tagMatching),
          // seeMoreButton(RecommendType.newMember),
          seeMoreButton(RecommendType.hotMember),
        ],
      ),
    );
  }

  Widget get hotPicksTitle {
    return Row(
      children: [
        RichText(
          text: TextSpan(children: <TextSpan>[
            TextSpan(
                text: UserInfoService.to.user.value.nickname ?? 'Unknown',
                style: hotPicksNicknameStyle),
            const TextSpan(
                text: '  ${Strings.hotPicksTitleSuffix}',
                style: hotPicksSuffixStyle)
          ]),
        ),
      ],
    );
  }

  Widget get pastHotPicksTitle {
    return Row(
      children: [
        RichText(
          text: TextSpan(children: <TextSpan>[
            TextSpan(
                text: UserInfoService.to.user.value.nickname ?? 'Unknown',
                style: hotPicksNicknameStyle),
            const TextSpan(
                text: Strings.pastHotPicksTitleSuffix,
                style: hotPicksSuffixStyle)
          ]),
        ),
      ],
    );
  }

  Widget get moreHotPicksButton {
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
        onStoneUse: () => FindPageController.to
            .fetchMoreHotPicks(count: Constants.fetchMoreHotpicsCount),
        context: context,
      );
    });
  }

  Widget get hotPicksContainer {
    return GetBuilder<FindPageController>(
        init: FindPageController.to,
        builder: (controller) {
          return Column(
            children: [
              AnimatedContainer(
                duration: animationDuration,
                width: double.infinity,
                height: hotPicksItemHeight * controller.hotPicks.length + 170,
                color: CustomColors.superLightGrey1,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      hotPicksTitle,
                      const SizedBox(height: 10),
                      ...controller.hotPicks.map((item) {
                        return HotPicksItem(
                          user: item,
                          height: hotPicksItemHeight,
                        );
                      }),
                      const SizedBox(height: 30),
                      moreHotPicksButton,
                    ],
                  ),
                ),
              ),
              if (controller.pastHotPicks2d.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(
                      left: defaultPadding,
                      top: 30,
                      right: defaultPadding,
                      bottom: defaultPadding),
                  child: pastHotPicksTitle,
                ),
            ],
          );
        });
  }

  @override
  void initState() {
    super.initState();
    // Do not call fetchBanners from TopBanners.
    // If so, it will call everytime it appears
    FindPageController.to.fetchBanners();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        FindPageController.to.fetchHotPicks();
        FindPageController.to.fetchPastHotPicks(page: 0);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: SharedWidgets.appBar(context),
        body: Stack(
          children: [
            NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scroll) {
                  FindPageController.to.handleScrollEvent(scroll: scroll);
                  return true;
                },
                child: GetBuilder<FindPageController>(
                  init: FindPageController.to,
                  global: false,
                  builder: (controller) {
                    return ListView.builder(
                        padding: EdgeInsets.only(
                            bottom:
                                controller.pastHotPicks2d.isNotEmpty ? 20 : 0),
                        itemCount: controller.pastHotPicks2d.length + 3,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return const TopBanner();
                          } else if (index == 1) {
                            return seeMoreButtons;
                          } else if (index == 2) {
                            return hotPicksContainer;
                          } else {
                            final revisedIndex = index - 3;
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  PastHotPicksItem(
                                    user: controller
                                        .pastHotPicks2d[revisedIndex]
                                        .first
                                        .user,
                                    expireAt: controller
                                        .pastHotPicks2d[revisedIndex]
                                        .first
                                        .expiredAt,
                                  ),
                                  const Spacer(),
                                  if (controller
                                          .pastHotPicks2d[revisedIndex].length >
                                      1)
                                    PastHotPicksItem(
                                      user: controller
                                          .pastHotPicks2d[revisedIndex][1].user,
                                      expireAt: controller
                                          .pastHotPicks2d[revisedIndex][1]
                                          .expiredAt,
                                    ),
                                ],
                              ),
                            );
                          }
                        });
                  },
                )),
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator
          ],
        ),
      ),
    );
  }

  void _showChangeSettingPopup() {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.changeLocationSetting,
        color: CustomColors.warning,
        onPressed: () async {
          Navigator.pop(context);
          openAppSettings();
        },
      ),
      SharedWidgets.closePopupButton(
        context: context,
        title: Strings.cancel,
      ),
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.changeLocationSetting, buttons: buttons);
  }
}
