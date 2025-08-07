import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/find_card_list_page_controller.dart';
import 'package:flint/controllers/like_page_controller.dart';
import 'package:flint/controllers/my_page_controller.dart';
import 'package:flint/controllers/profile_mission_controller.dart';
import 'package:flint/controllers/report_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/location_service.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_app_bar/my_page/certify_page.dart';
import 'package:flint/views/shared_app_bar/my_page/image_zoom_viewer.dart';
import 'package:flint/views/shared_app_bar/my_page/profile_edit_page.dart';
import 'package:flint/views/shared_app_bar/my_page/profile_mission_page.dart';
import 'package:flint/views/shared_app_bar/my_page/settings_page.dart';
import 'package:flint/views/shared_app_bar/stone_shop/stone_shop_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:focus_detector/focus_detector.dart';
// External packages
import 'package:get/get.dart';
import 'package:pinch_zoom/pinch_zoom.dart';

// Controllers
import '../../../services/chat_service.dart';
import '../../../services/event_service.dart';
import '../../../services/iap_service.dart';
import '../../../services/remote_config_service.dart';
import '../../../strings.dart';
import '../../../utilities.dart';
// UI
import '../../community/question_list_item.dart';
import '../../community/question_page.dart';
import '../../shared_widgets.dart';

class MyPage extends StatefulWidget {
  final ComingFrom comingFrom;
  final FlintUser user;
  final bool hideContents;

  /// non-null when coming from ProfileLookup tab on Like tab
  final int? profileLookupIndex;

  const MyPage(
      {Key? key,
      required this.comingFrom,
      required this.user,
      required this.hideContents,
      this.profileLookupIndex})
      : super(key: key);

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> with TickerProviderStateMixin {
  static const _defaultAnimationDuration = Duration(milliseconds: 400);
  static const _animationDuration = Duration(milliseconds: 200);
  static const _resetZoomDuration = Duration(milliseconds: 100);
  static const double _viewportFraction = 0.9;
  static const double _pageIndicatorSize = 6;
  static const double _sidePadding = 20;
  static const double _tabBarHeight = 44;
  static const double _tagSectionHeight = 60;
  static const double _tagHeight = 24;
  static const double _likeButtonSectionHeight = 60;
  static const double _certSectionHeight = 190;
  static const double _certItemSize = 65;
  static const double _certTitleHeight = 20;
  static const double _userInfoSectionHeight = 250;
  static const double _userInfoRowSpacing = 5;
  static const int _mainTabCount = 2;
  static const int _subTabCount = 2;
  static const int _maxMessageLength = 30;

  final _scrollController = ScrollController();
  final PageStorageBucket _bucket = PageStorageBucket();
  final _messageTextEditingController = TextEditingController();
  late final double _profileMissionBannerHeight = Get.width * 361 / 1440;
  late final _myPageController = Get.put(
      MyPageController(widget.user, _updateHeight),
      tag: '${widget.user.id}');
  late final TabController _mainTabController;
  late final TabController _subTabController;

  bool _showAllImages = false;
  bool _tagsExpanded = false;
  bool _hideContents = false;
  bool _didShowStoneSnackBar = false;
  bool _isCoverImageExpanded = true;
  bool _isLastScrollDirectionTop = false;
  int _currentImageOrder = 0;
  int _selectedSubTab = 0;
  double _scrollContentHeight = Get.height;
  double _introductionContentHeight = 0;
  List<ProfileImage> _profileImages = [];

  static const nicknameStyle = TextStyle(
    height: 1.3,
    color: Colors.white,
    fontSize: 18,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const infoStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const dropDownTextStylePlain = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const dropDownTextStyleHighlight = TextStyle(
    color: CustomColors.softPink,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagCountStyle = TextStyle(
    height: 1.2,
    color: Colors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const hasNoCertStyle = TextStyle(
    height: 1.2,
    color: Colors.grey,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const certTitleStyle = TextStyle(
      color: Colors.black,
      fontSize: 13,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5);

  static const userInfoTitleStyle = TextStyle(
    color: Colors.grey,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const userInfoContentStyle = TextStyle(
    color: Colors.black,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const hasNoInfoStyle = TextStyle(
    color: Colors.red,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const messageTextFieldHintStyle = TextStyle(
    color: Colors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const messageTextFieldStyle = TextStyle(
      fontSize: 15,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  static const messageTextFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: CustomColors.gold, width: 1.0));

  static const counterTextStylePlain = TextStyle(
    height: 1.1,
    color: Colors.grey,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const counterTextStyleWarning = TextStyle(
    height: 1.1,
    color: Colors.red,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const placeholderStyle = TextStyle(
    color: Colors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tabBarTitleStyleSelected = TextStyle(
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tabBarTitleStyleUnselected = TextStyle(
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const sectionTitleStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  // No need to set color
  static const subTabTitleStyle = TextStyle(
      height: 1.2,
      fontSize: 14,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3);

  /// Profile images excluding represent image
  Iterable<Widget> get profileImages {
    final profileImages =
        _profileImages.where((image) => image.represent == false);
    return profileImages.map((image) => SizedBox(
        width: Get.width,
        height: Get.width,
        child: zoomableImage(url: image.imageUrl)));
  }

  Widget zoomableImage({String? url = ''}) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => ImageZoomViewer(url: url!),
          ),
        );
      },
      child: PinchZoom(
        // resetDuration: _resetZoomDuration,
        maxScale: 3.0,
        child: CachedNetworkImage(
            imageUrl: url ?? '',
            fit: BoxFit.cover,
            width: Get.width,
            height: Get.width,
            errorWidget: (_, __, ___) {
              return SharedWidgets.errorImage(
                  imageSize: 50, message: Strings.imageLoadingFailed);
            },
            progressIndicatorBuilder: (_, __, ___) {
              return SharedWidgets.imagePlaceholder(size: 100);
            }),
      ),
    );
  }

  Widget get nickname {
    return Text(
      widget.user.nickname ?? '',
      style: nicknameStyle,
      textAlign: TextAlign.start,
    );
  }

  Widget get distanceInfo {
    final distanceString =
        LocationService.to.distance(x: widget.user.x, y: widget.user.y);
    return distanceString == null
        ? Container()
        : Row(
            children: [
              // Separator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 1,
                  height: 10,
                  color: Colors.white,
                ),
              ),
              Image.asset(
                'assets/images/distance_white.png',
                width: 14,
                height: 14,
              ),
              const SizedBox(width: 5),
              Text(
                distanceString,
                style: infoStyle,
                textAlign: TextAlign.start,
              ),
            ],
          );
  }

  Widget get menuButton {
    final menuItems = _myPageController.dropdownItems(
        isMe: widget.comingFrom == ComingFrom.my);
    final items = menuItems
        .map((item) => DropdownMenuItem<MenuItemType>(
              value: item.type,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.title == Strings.certifyInfo)
                    const Icon(Icons.star,
                        color: CustomColors.softPink, size: 19),
                  Text(
                    item.title,
                    style: item.title == Strings.certifyInfo
                        ? dropDownTextStyleHighlight
                        : dropDownTextStylePlain,
                  ),
                ],
              ),
            ))
        .toList(growable: false);

    return DropdownButtonHideUnderline(
      child: SizedBox(
        width: 44,
        child: DropdownButton2(
          items: items,
          onChanged: (type) =>
              _onSelectDropdownItem(type: type as MenuItemType),
          dropdownStyleData: DropdownStyleData(
            width: 150,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2)),
          // offset: const Offset(-70, 50),
          customButton:
              const Icon(Icons.more_vert, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget get stoneContainer {
    return GestureDetector(
      onTap: () {
        EventService.to.logEvent(type: EventLogType.open_purchase);

        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => const StoneShopPage(),
          ),
        );
      },
      child: Container(
        height: 40,
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage('assets/images/stone_bg.png'),
              fit: BoxFit.fill),
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 30),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/stone_white.png',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 7),
              Obx(() => Text(
                    Utilities.numberFormatter
                        .format(IapService.to.availableStone.value),
                    style: infoStyle,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget get coverImageDimmer {
    return Column(
      children: [
        Expanded(
          flex: 40,
          child:
              Image.asset('assets/images/gradient_top.png', fit: BoxFit.fill),
        ),
        Expanded(flex: 30, child: Container()),
        Expanded(
          flex: 30,
          child: Image.asset('assets/images/gradient_bottom.png',
              fit: BoxFit.fill),
        ),
      ],
    );
  }

  Widget get showAllImagesButton {
    return IconButton(
        onPressed: () => setState(() => _showAllImages = true),
        icon: const Icon(CupertinoIcons.photo_on_rectangle,
            color: Colors.white, size: 24));
  }

  Widget get coverImageSection {
    return AnimatedContainer(
      duration: _defaultAnimationDuration,
      width: Get.width,
      height: _isCoverImageExpanded
          ? Get.width
          : MediaQuery.of(context).padding.top,
      curve: Curves.easeOutQuart,
      child: AnimatedOpacity(
        duration: _defaultAnimationDuration,
        opacity: _isCoverImageExpanded ? 1.0 : 0,
        child: Stack(
          children: [
            zoomableImage(
                url: _profileImages
                        .firstWhereOrNull((image) => image.represent)
                        ?.imageUrl ??
                    ''),
            coverImageDimmer,
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.comingFrom == ComingFrom.my) stoneContainer,
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20, top: 10, right: 10, bottom: 10),
                  child: Row(
                    children: [
                      nickname,
                      if (widget.comingFrom != ComingFrom.my) distanceInfo,
                      const Spacer(),
                      menuButton
                    ],
                  ),
                ),
              ],
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    SharedWidgets.backButton(),
                    const Spacer(),
                    if (widget.comingFrom != ComingFrom.my) showAllImagesButton,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get likeButtonSection {
    return Container(
      width: double.infinity,
      height: _likeButtonSectionHeight,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/like_bg.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: SharedWidgets.likeButton(
                width: (Get.width - 60) / 2,
                height: 42,
                iconSize: 21,
                fontSize: 18,
                primaryColor: CustomColors.blue,
                backgroundColor: Colors.white,
                targetId: widget.user.id!,
                targetGender: widget.user.gender ?? '',
                context: context),
          ),
          const SizedBox(width: 20),
          Center(
            child: SharedWidgets.likeButton(
                width: (Get.width - 60) / 2,
                height: 42,
                iconSize: 21,
                fontSize: 18,
                primaryColor: CustomColors.gold,
                backgroundColor: Colors.white,
                targetId: widget.user.id!,
                targetGender: widget.user.gender ?? '',
                context: context,
                isPremium: true,
                premiumLikeCallback: _showPremiumLikePopup),
          ),
        ],
      ),
    );
  }

  Widget tagsExpanded({required List<Tag>? tags}) {
    if (tags == null || tags.isEmpty) return Container();

    return ListView.separated(
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: tags.length,
        itemBuilder: (_, int index) {
          final hex = tags[index].color ??= Constants.defaultTagColor;
          return Align(
            child: Container(
                height: _tagHeight,
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(100)),
                    color: Utilities.hexToColor(hex)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: Center(
                    child: Text(tags[index].name,
                        textAlign: TextAlign.center,
                        style: SharedWidgets.tagTextStyle),
                  ),
                )),
          );
        });
  }

  Widget tagsCollapsed({required List<Tag>? tags}) {
    if (tags == null || tags.isEmpty) return Container();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          SharedWidgets.singleTag(tag: tags.first, height: _tagHeight),
          const SizedBox(width: 5),
          if (tags.length > 1)
            Text("+${tags.length - 1}",
                textAlign: TextAlign.center, style: tagCountStyle),
          if (tags.length > 1) const SizedBox(width: 3),
          if (tags.length > 1)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              iconSize: 25,
              icon: const Icon(
                Icons.add_circle,
                color: Colors.grey,
              ),
              onPressed: () {
                HapticFeedback.selectionClick();
                setState(() => _tagsExpanded = true);
              },
            )
        ],
      ),
    );
  }

  Widget get profileMissionBanner {
    final showProfileMission = RemoteConfigService.to.remoteConfig
        .getBool(Constants.showProfileMissionKey);

    return GetBuilder<ProfileMissionController>(
        init: ProfileMissionController.to,
        builder: (controller) {
          return showProfileMission
              ? GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                        fullscreenDialog: true,
                        builder: (context) => const ProfileMissionPage(),
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/profile_mission_banner.png',
                    width: Get.width,
                    height: _profileMissionBannerHeight,
                  ),
                )
              : Container();
        });
  }

  Widget get tagSection {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: _tagSectionHeight,
          child: _tagsExpanded
              ? tagsExpanded(tags: widget.user.tags)
              : tagsCollapsed(tags: widget.user.tags),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Divider(height: 0),
        )
      ],
    );
  }

  Widget get certSection {
    return GetBuilder<MyPageController>(
        init: _myPageController,
        global: false,
        builder: (controller) {
          if (controller.certItems.isEmpty &&
              widget.comingFrom != ComingFrom.my) {
            return Container();
          }

          return Column(
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
                child: Row(
                  children: [
                    const Text(Strings.certifyInfo, style: sectionTitleStyle),
                    const Spacer(),
                    if (widget.comingFrom == ComingFrom.my)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: CustomColors.blue,
                            size: 22,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              CupertinoPageRoute(
                                fullscreenDialog: true,
                                builder: (context) => CertifyPage(
                                  isMine: true,
                                  userId: widget.user.id!,
                                  nickname: widget.user.nickname,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              controller.certItems.isEmpty
                  ? const SizedBox(
                      width: double.infinity,
                      height: _certSectionHeight - 80,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(CupertinoIcons.exclamationmark_circle_fill,
                                color: Colors.grey, size: 22),
                            SizedBox(width: 5),
                            Text(Strings.hasNoCert,
                                textAlign: TextAlign.center,
                                style: hasNoCertStyle)
                          ],
                        ),
                      ),
                    )
                  : SizedBox(
                      height: _certSectionHeight - 80,
                      child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: _sidePadding),
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.certItems.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 20),
                          itemBuilder: (context, index) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                SizedBox(
                                  width: _certItemSize,
                                  height: _certItemSize,
                                  child: Center(
                                    child: CachedNetworkImage(
                                        imageUrl:
                                            controller.certItems[index].icon ??
                                                '',
                                        fit: BoxFit.cover,
                                        width: _certItemSize * 0.9,
                                        height: _certItemSize * 0.9,
                                        errorWidget: (_, __, ___) {
                                          return SharedWidgets.errorImage(
                                              imageSize: 20, message: '');
                                        },
                                        progressIndicatorBuilder: (_, __, ___) {
                                          return const CupertinoActivityIndicator(
                                            animating: true,
                                            radius: 10,
                                            color: CustomColors.certIcon,
                                          );
                                        }),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                // Max 5 characters
                                SizedBox(
                                  width: _certItemSize,
                                  height: _certTitleHeight,
                                  child: Text(
                                    controller.certItems[index].data ?? '-',
                                    style: certTitleStyle,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                  ),
                                )
                              ],
                            );
                          }),
                    ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _sidePadding),
                child: Divider(height: 0),
              )
            ],
          );
        });
  }

  Widget get userInfoSection {
    return SizedBox(
      width: double.infinity,
      height: _userInfoSectionHeight,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
            child: Row(
              children: [
                const Text(Strings.userInfo, style: sectionTitleStyle),
                const Spacer(),
                if (widget.comingFrom == ComingFrom.my)
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: CustomColors.blue,
                        size: 22,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          CupertinoPageRoute(
                            settings: const RouteSettings(
                                name: Constants.editProfileRouteName),
                            fullscreenDialog: true,
                            builder: (context) => const ProfileEditPage(
                                isIntro: false, showBackButton: false),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: [
              const SizedBox(
                width: 120,
                child: Padding(
                  padding: EdgeInsets.only(left: _sidePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Strings.age, style: userInfoTitleStyle),
                      SizedBox(height: _userInfoRowSpacing),
                      Text(Strings.height, style: userInfoTitleStyle),
                      SizedBox(height: _userInfoRowSpacing),
                      Text(Strings.education, style: userInfoTitleStyle),
                      SizedBox(height: _userInfoRowSpacing),
                      Text(Strings.region, style: userInfoTitleStyle),
                      SizedBox(height: _userInfoRowSpacing),
                      Text(Strings.bloodType, style: userInfoTitleStyle),
                    ],
                  ),
                ),
              ),
              widget.comingFrom == ComingFrom.my
                  ? Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              Utilities.ageFromBirthdate(
                                  UserInfoService.to.user.value.birthDate),
                              style: userInfoContentStyle),
                          const SizedBox(height: _userInfoRowSpacing),
                          Text(
                              UserInfoService.to.user.value.height != null
                                  ? '${widget.user.height} cm'
                                  : Strings.hasNoUserInfo,
                              style:
                                  UserInfoService.to.user.value.height == null
                                      ? hasNoInfoStyle
                                      : userInfoContentStyle),
                          const SizedBox(height: _userInfoRowSpacing),
                          Text(
                              UserInfoService.to.user.value.education ??
                                  Strings.hasNoUserInfo,
                              style: UserInfoService.to.user.value.education ==
                                      null
                                  ? hasNoInfoStyle
                                  : userInfoContentStyle),
                          const SizedBox(height: _userInfoRowSpacing),
                          Text(
                              UserInfoService.to.user.value.region ??
                                  Strings.hasNoUserInfo,
                              style:
                                  UserInfoService.to.user.value.region == null
                                      ? hasNoInfoStyle
                                      : userInfoContentStyle),
                          const SizedBox(height: _userInfoRowSpacing),
                          Text(
                              UserInfoService.to.user.value.bloodType ??
                                  Strings.hasNoUserInfo,
                              style: UserInfoService.to.user.value.bloodType ==
                                      null
                                  ? hasNoInfoStyle
                                  : userInfoContentStyle),
                        ],
                      ))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Utilities.ageFromBirthdate(widget.user.birthDate),
                            style: userInfoContentStyle),
                        const SizedBox(height: _userInfoRowSpacing),
                        Text(
                            widget.user.height != null
                                ? '${widget.user.height} cm'
                                : '-',
                            style: userInfoContentStyle),
                        const SizedBox(height: _userInfoRowSpacing),
                        Text(widget.user.education ?? '-',
                            style: userInfoContentStyle),
                        const SizedBox(height: _userInfoRowSpacing),
                        Text(widget.user.region ?? '-',
                            style: userInfoContentStyle),
                        const SizedBox(height: _userInfoRowSpacing),
                        Text(widget.user.bloodType ?? '-',
                            style: userInfoContentStyle),
                      ],
                    )
            ],
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: _sidePadding),
            child: Divider(height: 0),
          )
        ],
      ),
    );
  }

  Widget get introductionSection {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: _sidePadding, vertical: 30),
      child: SizedBox(
        width: double.infinity,
        height: _introductionContentHeight,
        child: Text(
          widget.user.introduction ?? '',
          style: userInfoContentStyle,
          textAlign: TextAlign.start,
        ),
      ),
    );
  }

  Widget get profileTab {
    return Column(
      children: [
        if (widget.comingFrom == ComingFrom.my) profileMissionBanner,
        if (widget.comingFrom == ComingFrom.my) tagSection,
        certSection,
        userInfoSection,
        introductionSection,
        ...profileImages
      ],
    );
  }

  Widget get mainTabBar {
    return Expanded(
      child: DefaultTabController(
        length: _mainTabCount,
        child: Column(
          children: [
            Material(
              color: CustomColors.tabBarBg,
              child: TabBar(
                controller: _mainTabController,
                indicatorColor: CustomColors.blue,
                indicatorWeight: 3,
                indicatorPadding: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                labelColor: CustomColors.blue,
                labelPadding: EdgeInsets.zero,
                unselectedLabelColor: Colors.grey,
                labelStyle: tabBarTitleStyleSelected,
                unselectedLabelStyle: tabBarTitleStyleUnselected,
                tabs: [
                  // Profile
                  Tab(
                      child: SizedBox(
                          width: Get.width / _mainTabCount,
                          child: const Text(Strings.profile,
                              maxLines: 1, textAlign: TextAlign.center))),

                  // Questions
                  GetBuilder<MyPageController>(
                      init: _myPageController,
                      global: false,
                      builder: (controller) {
                        final questionCount = widget.comingFrom == ComingFrom.my
                            ? controller.myQuestionCount +
                                controller.answeredQuestionCount +
                                controller.anonymousQuestionCount
                            : controller.myQuestionCount;
                        return Tab(
                            child: SizedBox(
                                width: Get.width / _mainTabCount,
                                child: Text(
                                    '${Strings.question}(${Utilities.numberFormatter.format(questionCount)})',
                                    maxLines: 1,
                                    textAlign: TextAlign.center)));
                      })
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _mainTabController,
                children: [
                  profileTab,
                  widget.comingFrom == ComingFrom.my
                      ? subTabBar
                      : questionsListView(PostType.myQuestions),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget questionsListView(PostType type) {
    return NotificationListener<ScrollNotification>(
      key: PageStorageKey(type.name),
      onNotification: (ScrollNotification scroll) {
        _myPageController.handleScrollEvent(
            scroll: scroll, type: type, userId: widget.user.id!);
        final metrics = scroll.metrics;

        if (metrics.pixels == 0) {
          _isLastScrollDirectionTop = false;
        } else if (metrics.pixels == 0) {
          _isLastScrollDirectionTop = true;
        }

        if (metrics.atEdge) {
          if (metrics.pixels == 0 &&
              _isLastScrollDirectionTop &&
              !_isCoverImageExpanded) {
            setState(() => _isCoverImageExpanded = true);
          }
        } else {
          if (metrics.pixels > 50 && _isCoverImageExpanded) {
            setState(() => _isCoverImageExpanded = false);
          } else if (metrics.pixels < 0 && !_isCoverImageExpanded) {
            setState(() => _isCoverImageExpanded = true);
          }
        }
        return true;
      },
      child: GetBuilder<MyPageController>(
          init: _myPageController,
          global: false,
          builder: (controller) {
            int itemCount = 0;
            if (type == PostType.myQuestions) {
              itemCount = controller.myQuestions.length;
            } else if (type == PostType.answeredQuestions) {
              itemCount = controller.answeredQuestions.length;
            }

            if (itemCount == 0) {
              return emptyListPlaceholder(type);
            }

            return RefreshIndicator(
              backgroundColor: CustomColors.softPink,
              color: Colors.white,
              displacement: 0,
              onRefresh: () async {
                if (type == PostType.myQuestions) {
                  _myPageController.fetchMyQuestions(
                      userId: widget.user.id!, page: 0);
                } else if (type == PostType.answeredQuestions) {
                  _myPageController.fetchAnsweredQuestions(
                      userId: widget.user.id!, page: 0);
                }
              },
              child: ListView.builder(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).padding.bottom),
                  itemCount: itemCount,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (BuildContext context, int index) {
                    Post? question;
                    if (type == PostType.myQuestions) {
                      question = controller.myQuestions[index];
                    } else if (type == PostType.answeredQuestions) {
                      question = controller.answeredQuestions[index];
                    }
                    return GestureDetector(
                        onTap: () => _onTapQuestion(type: type, index: index),
                        behavior: HitTestBehavior.opaque,
                        child: QuestionListItem(question: question!));
                  }),
            );
          }),
    );
  }

  Widget get subTabBar {
    return GetBuilder<MyPageController>(
        init: _myPageController,
        global: false,
        builder: (controller) {
          return DefaultTabController(
            length: _subTabCount,
            child: Column(
              children: [
                TabBar(
                  controller: _subTabController,
                  padding: EdgeInsets.zero,
                  labelPadding: EdgeInsets.zero,
                  labelColor: Colors.white,
                  indicatorColor: Colors.transparent,
                  unselectedLabelColor: Colors.white,
                  unselectedLabelStyle: subTabTitleStyle,
                  tabs: [
                    Tab(
                        child: Container(
                      width: (Get.width - 60) / 2,
                      decoration: BoxDecoration(
                        color: _selectedSubTab == 0
                            ? CustomColors.blue
                            : Colors.grey,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20.0),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: Text(
                            '${Strings.myQuestion}(${controller.myQuestionCount})',
                            style: subTabTitleStyle,
                            textAlign: TextAlign.center),
                      ),
                    )),
                    Tab(
                        child: Container(
                      width: (Get.width - 60) / 2,
                      decoration: BoxDecoration(
                        color: _selectedSubTab == 1
                            ? CustomColors.blue
                            : Colors.grey,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20.0),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: Text(
                          '${Strings.answeredQuestion}(${controller.answeredQuestionCount})',
                          style: subTabTitleStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )),
                  ],
                ),
                Expanded(
                  child: PageStorage(
                    bucket: _bucket,
                    child: TabBarView(
                      controller: _subTabController,
                      children: [
                        questionsListView(PostType.myQuestions),
                        questionsListView(PostType.answeredQuestions),
                      ],
                    ),
                  ),
                )
              ],
            ),
          );
        });
  }

  Widget get backgroundDimmer {
    return AnimatedSwitcher(
      duration: _animationDuration,
      child: _showAllImages
          ? Container(color: Colors.black.withOpacity(0.6))
          : Container(),
    );
  }

  Widget get contentsBlur {
    return AnimatedSwitcher(
      duration: _animationDuration,
      child: _hideContents
          ? AbsorbPointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                child: Container(),
              ),
            )
          : Container(),
    );
  }

  Widget get carouselSlider {
    return AnimatedSwitcher(
        duration: _animationDuration,
        child: _showAllImages
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: Get.width * _viewportFraction,
                      aspectRatio: 1.0,
                      viewportFraction: _viewportFraction,
                      enlargeCenterPage: true,
                      onPageChanged: (index, reason) {
                        setState(() => _currentImageOrder =
                            widget.user.profileImageList[index].order);
                      },
                    ),
                    items: widget.user.profileImageList.map((image) {
                      return Builder(
                        builder: (BuildContext context) {
                          return GestureDetector(
                            onTap: () =>
                                _onTapCarouselImage(image.imageUrl ?? ''),
                            child: CachedNetworkImage(
                                imageUrl: image.imageUrl ?? '',
                                fit: BoxFit.cover,
                                width: Get.width,
                                height: Get.width,
                                errorWidget: (_, __, ___) {
                                  return SharedWidgets.errorImage(
                                      imageSize: 50,
                                      message:
                                          '${Strings.imageLoadingFailed}\nURL : ${image.imageUrl}');
                                },
                                progressIndicatorBuilder: (_, __, ___) {
                                  return SharedWidgets.imagePlaceholder(
                                      size: 100);
                                }),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ...widget.user.profileImageList.map((image) {
                        return AnimatedContainer(
                          duration: _animationDuration,
                          width: _currentImageOrder == image.order
                              ? 20
                              : _pageIndicatorSize,
                          height: _pageIndicatorSize,
                          margin: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 3.0),
                          decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(
                                  Radius.circular(_pageIndicatorSize / 2)),
                              color: _currentImageOrder == image.order
                                  ? Colors.white
                                  : Colors.white60),
                        );
                      })
                    ],
                  )
                ],
              )
            : IgnorePointer(child: Container()));
  }

  Widget get messageTextField {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: double.infinity,
            height: 65,
            child: ValueListenableBuilder(
                valueListenable: _messageTextEditingController,
                builder: (context, TextEditingValue value, __) {
                  return TextField(
                    enabled: true,
                    cursorColor: CustomColors.gold,
                    controller: _messageTextEditingController,
                    decoration: const InputDecoration(
                        hintText: Strings.messageHint,
                        hintStyle: messageTextFieldHintStyle,
                        border: messageTextFieldBorder,
                        enabledBorder: messageTextFieldBorder,
                        disabledBorder: messageTextFieldBorder,
                        focusedBorder: messageTextFieldBorder),
                    style: messageTextFieldStyle,
                    maxLength: _maxMessageLength,
                    buildCounter: (_,
                            {required int currentLength,
                            maxLength,
                            required isFocused}) =>
                        Container(
                            height: 13,
                            alignment: Alignment.bottomRight,
                            child: Text('$currentLength/$_maxMessageLength',
                                style: currentLength < _maxMessageLength
                                    ? counterTextStylePlain
                                    : counterTextStyleWarning)),
                  );
                })),
      ],
    );
  }

  Widget emptyListPlaceholder(PostType type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          IconButton(
            icon: const Icon(
              Icons.refresh,
              size: 30,
              color: Colors.grey,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              if (type == PostType.myQuestions) {
                _myPageController.fetchMyQuestions(
                    userId: widget.user.id!, page: 0);
              } else if (type == PostType.answeredQuestions) {
                _myPageController.fetchAnsweredQuestions(
                    userId: widget.user.id!, page: 0);
              }
            },
          ),
          const Text(
            Strings.questionListEmpty,
            style: placeholderStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(vsync: this, length: _mainTabCount)
      ..addListener(_onTabChange)
      ..index = 0;

    _subTabController = TabController(vsync: this, length: _subTabCount)
      ..addListener(_onTabChange)
      ..index = 0;

    _hideContents = widget.hideContents;
    _profileImages = widget.user.profileImageList;
    _profileImages.sort((a, b) => a.order.compareTo(b.order));
    _myPageController.updateCertStats(userId: widget.user.id!);
    _introductionContentHeight = _introductionHeight();
    _updateHeight();

    _myPageController.refreshQuestionLists(
        isMe: widget.comingFrom == ComingFrom.my, userId: widget.user.id!);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _subTabController.dispose();
    _scrollController.dispose();
    _messageTextEditingController.dispose();
    if (widget.comingFrom != ComingFrom.my) {
      Get.delete<MyPageController>(tag: '${widget.user.id}');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showAllImages = false;
          _currentImageOrder = 0;
        });
      },
      child: FocusDetector(
        onFocusGained: () {
          if (widget.comingFrom == ComingFrom.my) {
            IapService.to.checkAvailableStone();
            _fetchPostCounts();

            setState(() {
              _profileImages = UserInfoService.to.user.value.profileImageList;
              _profileImages.sort((a, b) => a.order.compareTo(b.order));
              _introductionContentHeight = _introductionHeight();
            });
            _updateHeight();
          }

          if (widget.hideContents && !_didShowStoneSnackBar) {
            _showStoneModalBottomSheet();
            _didShowStoneSnackBar = true;
          }
        },
        child: Scaffold(
          body: Stack(
            alignment: Alignment.center,
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.vertical,
                child: SizedBox(
                  width: double.infinity,
                  height: _scrollContentHeight,
                  child: Column(
                    children: [
                      coverImageSection,
                      if (widget.comingFrom != ComingFrom.my) likeButtonSection,
                      widget.comingFrom == ComingFrom.my
                          ? mainTabBar
                          : profileTab,
                    ],
                  ),
                ),
              ),
              backgroundDimmer,
              carouselSlider,
              contentsBlur
            ],
          ),
        ),
      ),
    );
  }

  void _fetchPostCounts() {
    _myPageController.fetchMyQuestionCount(userId: widget.user.id!);
    _myPageController.fetchAnsweredQuestionCount(userId: widget.user.id!);
  }

  void _onSelectDropdownItem({required MenuItemType type}) async {
    HapticFeedback.selectionClick();

    switch (type) {
      case MenuItemType.editProfile:
        Navigator.of(context).push(
          CupertinoPageRoute(
            settings: const RouteSettings(name: Constants.editProfileRouteName),
            fullscreenDialog: true,
            builder: (context) =>
                const ProfileEditPage(isIntro: false, showBackButton: false),
          ),
        );
        break;

      case MenuItemType.stoneShop:
        EventService.to.logEvent(type: EventLogType.open_purchase);

        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => const StoneShopPage(),
          ),
        );
        break;

      case MenuItemType.certify:
        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => CertifyPage(
              isMine: widget.comingFrom == ComingFrom.my,
              userId: widget.user.id!,
              nickname: widget.user.nickname,
            ),
          ),
        );
        break;

      case MenuItemType.settings:
        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => const SettingsPage(),
          ),
        );
        break;

      case MenuItemType.report:
        final buttons = [
          SharedWidgets.popupButton(
              title: Strings.confirmReport,
              color: CustomColors.warning,
              onPressed: () async {
                final success = await ReportController.to
                    .report(type: ReportType.user, id: widget.user.id!);
                if (success) Navigator.pop(context);
              }),
          SharedWidgets.closePopupButton(
              context: context, title: Strings.cancel)
        ];
        SharedWidgets.showDefaultPopup(
            type: DefaultPopupType.report, buttons: buttons);
        break;

      case MenuItemType.block:
        final actions = [
          ListTile(
            title: const Center(
              child: Text(
                Strings.confirmBan,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              ChatService.to.banChatMember(userId: widget.user.id!);
              ReportController.to.banUser(userId: widget.user.id!);
            },
          ),
        ];

        SharedWidgets.showModalBottomActionSheet(
            title: Strings.banTitle, actions: actions, context: context);
        break;
    }
  }

  void _onTapCarouselImage(String url) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => ImageZoomViewer(url: url),
      ),
    );
  }

  void _uncoverProfile() async {
    final bool success;
    if (widget.comingFrom == ComingFrom.find) {
      success = await IapService.to
          .consumeStoneForAssortedProfile(userId: widget.user.id!);
      EventService.to.logEvent(type: EventLogType.profile_open_hotpicks_paid);
    } else {
      success =
          await IapService.to.consumeStoneForProfile(userId: widget.user.id!);
      EventService.to.logEvent(type: EventLogType.profile_open);
    }

    if (success) {
      setState(() => _hideContents = false);
      if (widget.comingFrom == ComingFrom.like &&
          widget.profileLookupIndex != null) {
        LikePageController.to.profileLookupList[widget.profileLookupIndex!]
            .hasPermission = true;
        LikePageController.to.update();
      } else if (widget.comingFrom == ComingFrom.find) {
        final controller = Get.find<FindCardListPageController>(
            tag: Constants.findCardListPageControllerTag);
        controller.changePermission(userId: widget.user.id!);
      }
    } else {
      Get.back();
    }
  }

  void _showStoneModalBottomSheet() async {
    final cost = RemoteConfigService.to.remoteConfig.getInt(
        widget.comingFrom == ComingFrom.find
            ? Constants.assortedProfileLookupKey
            : Constants.profileLookupKey);

    await SharedWidgets.showStoneModalBottomSheet(
        type: widget.profileLookupIndex == null
            ? ChargingType.profile
            : ChargingType.whoSeenMyProfile,
        hasEnoughStone: IapService.to.availableStone.value >= cost,
        cost: cost,
        onStoneUse: _uncoverProfile,
        context: context);
  }

  void _onTapQuestion({required PostType type, required int index}) async {
    switch (type) {
      case PostType.myQuestions:
        final int? indexToRemove = await Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) {
          return QuestionPage(
            triggeredFrom: TriggeredFrom.myPage,
            question: _myPageController.myQuestions[index],
            index: index,
          );
        }));

        if (indexToRemove != null) {
          _myPageController.myQuestions.removeAt(indexToRemove);
          _myPageController.update();
        }

        break;

      case PostType.answeredQuestions:
        final int? indexToRemove = await Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) {
          return QuestionPage(
            triggeredFrom: TriggeredFrom.myPage,
            question: _myPageController.answeredQuestions[index],
            index: index,
          );
        }));

        if (indexToRemove != null) {
          _myPageController.answeredQuestions.removeAt(indexToRemove);
          _myPageController.update();
        }
        break;
    }
  }

  void _onTabChange() {
    if (_mainTabController.indexIsChanging || _subTabController.indexIsChanging)
      return;

    setState(() => _selectedSubTab = _subTabController.index);
    if (_mainTabController.index == 0 && !_isCoverImageExpanded) {
      setState(() => _isCoverImageExpanded = true);
    }
    if (_mainTabController.index == 1) {
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        curve: Curves.easeOutQuart,
        duration: _animationDuration,
      );
    }
    _updateHeight();
  }

  double _introductionHeight() {
    final size = (TextPainter(
            text: TextSpan(
                text: widget.comingFrom == ComingFrom.my
                    ? UserInfoService.to.user.value.introduction
                    : widget.user.introduction,
                style: userInfoContentStyle),
            textDirection: TextDirection.ltr)
          ..layout(maxWidth: Get.width - _sidePadding * 2))
        .size;
    return size.height + 20;
  }

  void _updateHeight() {
    double contentHeight = 0;

    if (_mainTabController.index == 0) {
      contentHeight += Get.width;

      if (widget.comingFrom == ComingFrom.my) {
        contentHeight += _tabBarHeight + _tagSectionHeight;
      } else {
        contentHeight += _likeButtonSectionHeight;
      }
      if (widget.comingFrom == ComingFrom.my ||
          _myPageController.certItems.isNotEmpty) {
        contentHeight += _certSectionHeight;
      }
      contentHeight += _userInfoSectionHeight;
      contentHeight += _introductionHeight() + 60;
      contentHeight += (_profileImages.length - 1) * Get.width;
      // Additional bottom padding
      contentHeight += 5;

      if (RemoteConfigService.to.remoteConfig
          .getBool(Constants.showProfileMissionKey)) {
        contentHeight += _profileMissionBannerHeight;
      }
    } else {
      contentHeight = Get.height;
    }

    setState(() {
      _scrollContentHeight =
          contentHeight < Get.height ? Get.height : contentHeight;
    });
  }

  void _showPremiumLikePopup() async {
    Vibrate.feedback(FeedbackType.light);
    _messageTextEditingController.text = '';

    final useButton = SharedWidgets.popupButton(
        title: Strings.confirm,
        color: CustomColors.blue,
        onPressed: () async {
          Navigator.pop(context, true);
          await LikePageController.to.sendLike(
            targetId: widget.user.id!,
            targetGender: widget.user.gender ?? '',
            isPremium: true,
            message: _messageTextEditingController.text,
          );
          LikePageController.to.refreshLikeSent();
        });

    final openStoneShopButton = SharedWidgets.popupButton(
        title: Strings.buyStone,
        color: CustomColors.warning,
        onPressed: () {
          EventService.to.logEvent(type: EventLogType.open_purchase);

          Navigator.of(context).pop();
          Navigator.of(context).push(
            CupertinoPageRoute(
              fullscreenDialog: true,
              builder: (context) => const StoneShopPage(),
            ),
          );
        });

    final cancelButton = SharedWidgets.closePopupButton(
      context: context,
      title: Strings.cancel,
    );

    final requiredStone = RemoteConfigService.to.remoteConfig
        .getInt(Constants.premiumFriendRequestKey);
    final hasEnoughStone = IapService.to.availableStone.value >= requiredStone;

    Color textFieldGuideColor =
        hasEnoughStone ? Colors.grey : CustomColors.warning;

    String textFieldGuide = hasEnoughStone
        ? '${Strings.stoneAmount} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}'
        : Strings.stoneNotEnough;

    final textFieldGuideStyle = TextStyle(
        fontSize: 14,
        color: textFieldGuideColor,
        fontFamily: 'NotoSansKR',
        fontWeight: FontWeight.w400);

    final List<Widget> buttons = [
      if (hasEnoughStone) useButton,
      if (!hasEnoughStone) openStoneShopButton,
      cancelButton
    ];

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        title: const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            Strings.premiumLikeTitle,
            style: SharedWidgets.popupTitleStyleGold,
          ),
        ),
        content: SizedBox(
          width: Get.width - 40,
          height: 190,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${Strings.premiumLikeContentPrefix} $requiredStone${Strings.premiumLikeContentSuffix}',
                style: SharedWidgets.popupSubtitleStyle,
              ),
              const SizedBox(height: 0),
              messageTextField,
              Text(
                textFieldGuide,
                style: textFieldGuideStyle,
              ),
            ],
          ),
        ),
        actions: buttons,
      ),
    );
  }
}
