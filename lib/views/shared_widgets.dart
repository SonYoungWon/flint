import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/like_page_controller.dart';
import 'package:flint/controllers/my_page_controller.dart';
import 'package:flint/controllers/reaction_list_page_controller.dart';
import 'package:flint/controllers/report_controller.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/debounce_service.dart';
import 'package:flint/services/user_info_service.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_app_bar/my_page/my_page.dart';
import 'package:flint/views/shared_app_bar/notification/notification_page.dart';
import 'package:flint/views/shared_app_bar/stone_shop/stone_shop_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
// External packages
import 'package:get/get.dart';
import 'package:intersperse/intersperse.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:shimmer/shimmer.dart';

import '../controllers/talk_page_controller.dart';
import '../main.dart';
import '../services/iap_service.dart';
import '../services/remote_config_service.dart';
import '../strings.dart';
import '../utilities.dart';
import 'shared_app_bar/my_page/profile_edit_page.dart';

enum ChargingType {
  like,
  profile,
  findProfile, // Same as profile but with different stone popup text
  whoSeenMyProfile,
  chat,
  profileOpenRequest,
  moreHotPicks,
  feedback,
  ranchatExpressMatch,
  ranchatExtendTime,
  ranchatProfileOpen,
  ranchatOpenChatHigh,
  ranchatOpenChatLow,
}

enum DefaultPopupType {
  deleteAccountFirst,
  deleteAccountSecond,
  changeLocationSetting,
  exitChat,
  noShow,
  // custom
  report,
  certDocRequest,
  certDenied,
  changeContactSetting,
  photoTip,
  introductionTip,
}

class SharedWidgets {
  static final _reportListController = ScrollController();
  static const double checkboxListTileHeight = 48;

  static const buttonGuideTextStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      color: Colors.white,
      fontSize: 12,
      fontWeight: FontWeight.w400);

  static const buttonTextStyle = TextStyle(
      fontSize: 17,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const pageTitleStyle = TextStyle(
      fontSize: 19,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const titleTextStyle = TextStyle(
      fontSize: 18,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600);

  static final subTitleTextStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.white.withOpacity(0.7),
      fontWeight: FontWeight.w400);

  static const textFieldStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const hintTextStyle = TextStyle(
    color: Colors.grey,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const textFieldTextStyleDark = TextStyle(
    color: Colors.black87,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const textFieldTextStyleWhite = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const popupTitleStyle = TextStyle(
      fontSize: 24,
      height: 1.3,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const popupTitleStyleGold = TextStyle(
      fontSize: 24,
      height: 1.3,
      color: CustomColors.gold,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const popupSubtitleStyle = TextStyle(
    fontSize: 15,
    color: Colors.grey,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const tagTextStyle = TextStyle(
    height: 1.0,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  /// Same as userInfoTextStyle in my_page.dart but smaller font size
  static const userInfoTextStyle = TextStyle(
    height: 1.25,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const sectionTitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 24,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const sectionSubtitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const sectionTitleStyleWhite = TextStyle(
    color: Colors.white,
    fontSize: 24,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const sectionSubtitleStyleWhite = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const popupButtonTextStyle = TextStyle(
    fontSize: 15,
    fontFamily: 'Montserrat',
    fontWeight: FontWeight.w500,
  );

  static const snackBarStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const searchBarTextStyle = TextStyle(
    color: CustomColors.greyDark,
    height: 1.3,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const searchBarHintStyle = TextStyle(
    color: CustomColors.grey,
    height: 1.3,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const nothingFoundTextStyle = TextStyle(
      color: CustomColors.grey,
      fontSize: 15,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const modalBottomSheetTitleStyle = TextStyle(
    color: CustomColors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const modalBottomSheetLineThroughStyle = TextStyle(
    color: CustomColors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.lineThrough,
  );

  static const modalBottomSheetActionTitleStyle = TextStyle(
      color: CustomColors.greyDark,
      fontSize: 17,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const tabBarTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const gradientDecoration = BoxDecoration(
      gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CustomColors.navy, CustomColors.purple]));

  static void showSnackBar(String? title, String? content, {int? duration}) {
    Vibrate.feedback(FeedbackType.warning);
    Get.snackbar(
      title ?? '',
      content ?? '',
      duration: Duration(seconds: duration ?? 2),
      backgroundColor: Colors.black.withOpacity(0.7),
      snackPosition: SnackPosition.TOP,
      barBlur: 1.0,
      colorText: Colors.white,
      isDismissible: true,
    );
  }

  static void showBottomSnackBar(
      {required String title, required BuildContext context}) {
    var snackBar = SnackBar(
      content: Text(
        title,
        style: snackBarStyle,
        textAlign: TextAlign.center,
      ),
      backgroundColor: Colors.black.withOpacity(0.5),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showServerErrorMessage(Object obj) {
    final error = obj as DioException;
    //final data = json.decode(error.response?.data);
    showSnackBar(error.response?.data["message"], '');

    // This happens for the old users
    if (error.response?.data["message"] == "token_error") {
      Future.delayed(const Duration(seconds: 1), () {
        showSnackBar(Strings.error, "토큰에러로 처음부터 다시 시작해야 합니다.");
      });
      Future.delayed(const Duration(seconds: 3), () {
        UserInfoService.to.logOut();
      });
    }
  }

  static Widget get rotatingBallActivityIndicator {
    return const Center(
      child: SizedBox(
        width: 50,
        height: 50,
        child: LoadingIndicator(
          indicatorType: Indicator.ballRotate,
          colors: [CustomColors.ball1, CustomColors.ball2, CustomColors.ball3],
        ),
      ),
    );
  }

  static Widget cupertinoActivityIndicator({Color color = CustomColors.grey}) {
    return Center(
        child: CupertinoActivityIndicator(
      animating: true,
      radius: 12,
      color: color,
    ));
  }

  static Widget introHeadline(
      {required String? image,
      required String title,
      required dynamic subTitle}) {
    return SizedBox(
      width: Get.width - 40,
      height: 90,
      child: Row(
        children: [
          if (image != null)
            Image.asset(
              image,
              fit: BoxFit.fitHeight,
              height: 40,
            ),
          if (image != null) const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 4),
                Text(title, textAlign: TextAlign.start, style: titleTextStyle),
                const SizedBox(height: 2),
                subTitle,
                const Spacer(flex: 5),
              ],
            ),
          )
        ],
      ),
    );
  }

  static Widget welcomeHeadline(
      {required String title, required String subTitle}) {
    return SizedBox(
      width: Get.width - 40,
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.fitHeight,
            width: 110,
          ),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.start, style: titleTextStyle),
          Text(subTitle, textAlign: TextAlign.start, style: subTitleTextStyle),
          const SizedBox(height: 20),
          Container(color: Colors.white, height: 1.5),
        ],
      ),
    );
  }

  static Widget gradientLayer({additionalHeight = 0}) {
    return Column(
      children: [
        Image.asset('assets/images/gradient_top.png',
            height: Constants.defaultGradientHeight, fit: BoxFit.fill),
        const Spacer(),
        Image.asset('assets/images/gradient_bottom.png',
            height: Constants.defaultGradientHeight + additionalHeight,
            fit: BoxFit.fill),
      ],
    );
  }

  static Widget gradientLayerTop({additionalPadding = 0}) {
    return Column(
      children: [
        Image.asset('assets/images/gradient_top.png',
            height: Constants.defaultGradientHeight + additionalPadding,
            fit: BoxFit.fill),
        const Spacer(),
      ],
    );
  }

  static Widget avatarIcon(
      {required Color backgroundColor,
      required String imagePath,
      double? iconSize = 27,
      double? imageSize}) {
    return SizedBox(
      width: iconSize,
      height: iconSize,
      child: CircleAvatar(
        backgroundColor: backgroundColor,
        child: Image.asset(
          imagePath,
          width: imageSize,
          height: imageSize,
        ),
      ),
    );
  }

  static Widget singleTag({required Tag tag, double? height}) {
    final hex = tag.color ??= Constants.defaultTagColor;

    return Container(
        height: height ?? Constants.tagHeight,
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(100)),
            color: Utilities.hexToColor(hex)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: Center(
            child: Text(tag.name,
                textAlign: TextAlign.center, style: tagTextStyle),
          ),
        ));
  }

  // buttons
  static Widget textButton(String title, Color primaryColor,
      Color backgroundColor, void Function() onPressed) {
    return SizedBox(
      width: Get.width - 40,
      height: 44,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(22))),
          foregroundColor: primaryColor,
          backgroundColor: backgroundColor,
          textStyle: buttonTextStyle,
        ),
        onPressed: onPressed,
        child: Text(title),
      ),
    );
  }

  static Widget iconTextButton(Widget icon, String title, Color primaryColor,
      Color backgroundColor, void Function() onPressed) {
    return SizedBox(
      width: Get.width - 40,
      height: 44,
      child: TextButton.icon(
        icon: icon,
        style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(22))),
          backgroundColor: backgroundColor,
          textStyle: buttonTextStyle,
        ),
        onPressed: onPressed,
        label: Text(title,
            style: TextStyle(
                fontSize: 17,
                color: primaryColor,
                fontFamily: 'NotoSansKR',
                fontWeight: FontWeight.w500)),
      ),
    );
  }

  static Widget backButton() {
    return IconButton(
      color: Colors.white,
      icon: Image.asset(
        'assets/images/back.png',
        fit: BoxFit.fitHeight,
        height: 17,
      ),
      onPressed: () => Get.back(),
    );
  }

  static Widget closeButton({required bool isWhite}) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        iconSize: 24,
        color: isWhite ? Colors.white : Colors.black,
        icon: const Icon(CupertinoIcons.xmark),
        onPressed: () => Get.back(),
      ),
    );
  }

  static Widget closeUntilHomeButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        iconSize: 24,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.xmark),
        onPressed: () {
          Get.until((route) => Get.currentRoute == '/home');
        },
      ),
    );
  }

  static Widget closeUntilEditProfilePageButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        iconSize: 24,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.xmark),
        onPressed: () {
          Navigator.popUntil(
              context, ModalRoute.withName(Constants.editProfileRouteName));
        },
      ),
    );
  }

  static Widget backButtonBottomNavigationBar({required BuildContext context}) {
    return Material(
      color: Colors.transparent,
      elevation: 10,
      child: Container(
        height:
            kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom,
        color: Colors.black.withOpacity(0.5),
        child: InkWell(
          onTap: () => Get.back(),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, top: 15.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 18,
                  height: 18,
                  child: Image.asset(
                    'assets/images/back.png',
                    fit: BoxFit.fitWidth,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  Strings.back,
                  style: TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 17,
                      height: 1.3,
                      color: Colors.white,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget imagePlaceholderLogoGrey(
      {double? width = 100, double? height}) {
    return Image(
      image: const AssetImage('assets/images/profile_placeholder.png'),
      width: width,
      height: height,
      fit: height == null ? BoxFit.fitWidth : BoxFit.cover,
    );
  }

  static Widget likeButton(
      {required double width,
      required double height,
      required double iconSize,
      required double fontSize,
      required int targetId,
      required String targetGender,
      required BuildContext context,
      Color? primaryColor = Colors.white,
      Color? backgroundColor = CustomColors.blue,
      ReactionListPageController? controller,
      bool? isPremium = false,
      Function? premiumLikeCallback}) {
    final image = isPremium ?? false
        ? 'assets/images/like_gold.png'
        : primaryColor == Colors.white
            ? 'assets/images/like_white.png'
            : 'assets/images/like_blue.png';

    return SizedBox(
      width: width,
      height: height,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(22))),
          backgroundColor: backgroundColor,
          textStyle: buttonTextStyle,
        ),
        onPressed: () async {
          if (targetId == UserInfoService.to.user.value.id!) {
            showSnackBar(Strings.wait, Strings.sendLikeToMyselfNotAllowed);
            return;
          }

          if (isPremium ?? false) {
            premiumLikeCallback?.call();
          } else {
            controller?.focusedItemId = targetId;
            controller?.update();

            await showStoneModalBottomSheet(
                type: ChargingType.like,
                hasEnoughStone: IapService.to.availableStone.value >=
                    RemoteConfigService.to.remoteConfig
                        .getInt(Constants.friendRequestKey),
                cost: RemoteConfigService.to.remoteConfig
                    .getInt(Constants.friendRequestKey),
                onStoneUse: () async {
                  await LikePageController.to.sendLike(
                    targetId: targetId,
                    targetGender: targetGender,
                    isPremium: false,
                  );
                },
                context: context);

            controller?.focusedItemId = null;
            controller?.update();
          }

          LikePageController.to.refreshLikeSent();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage(image),
              height: iconSize,
              width: iconSize,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 5),
            isPremium ?? false
                ? RichText(
                    text: TextSpan(children: <TextSpan>[
                      TextSpan(
                          text: Strings.premium,
                          style: TextStyle(
                            color: primaryColor,
                            height: 1.0,
                            fontSize: 10,
                            fontFamily: 'NotoSansKR',
                            fontWeight: FontWeight.w500,
                          )),
                      TextSpan(
                          text: Strings.beMyFriend,
                          style: TextStyle(
                            color: primaryColor,
                            height: 1.1,
                            fontSize: 16,
                            fontFamily: 'NotoSansKR',
                            fontWeight: FontWeight.w500,
                          ))
                    ]),
                  )
                : Text(Strings.beMyFriend,
                    style: TextStyle(
                      color: primaryColor,
                      height: 1.1,
                      fontSize: fontSize,
                      fontFamily: 'NotoSansKR',
                      fontWeight: FontWeight.w500,
                    ))
          ],
        ),
      ),
    );
  }

  // ETC
  static Widget imagePlaceholder({double? size = 50}) {
    return Center(
      child: Shimmer.fromColors(
        baseColor: Colors.white60,
        highlightColor: Colors.white,
        period: const Duration(milliseconds: 2000),
        child: Image(
          image: const AssetImage('assets/images/symbol.png'),
          height: size,
          width: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  static Widget errorImage({double? imageSize = 40, String? message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(
            image: const AssetImage('assets/images/error.png'),
            height: imageSize,
            width: imageSize,
            fit: BoxFit.contain,
          ),
          if (message != null) const SizedBox(height: 20),
          if (message != null)
            Text(message,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'NotoSansKR',
                    fontWeight: FontWeight.w400),
                textAlign: TextAlign.center)
        ],
      ),
    );
  }

  static Widget profilePlaceholder() {
    return Image.asset(
      'assets/images/profile_placeholder.png',
      fit: BoxFit.cover,
    );
  }

  static Widget anonymousAvatarProfileImage({
    required BuildContext context,
    FlintUser? user,
    required double size,
    required String randomName,
    required int postId,
  }) {
    return GestureDetector(
      onTap: () {
        if (user == null || postId < 0) return;
        if (user.id == UserInfoService.to.user.value.id) return;

        showStoneModalBottomSheet(
          context: context,
          type: ChargingType.profileOpenRequest,
          hasEnoughStone: IapService.to.availableStone.value >=
              RemoteConfigService.to.remoteConfig
                  .getInt(Constants.profileOpenRequestKey),
          cost:
              RemoteConfigService.to.remoteConfig.getInt(Constants.hotPicksKey),
          nickname: randomName,
          onStoneUse: () {
            LikePageController.to.requestProfileOpen(
                targetId: user.id!, randomName: randomName, postId: postId);
          },
        );
      },
      child: user == null
          ? const CircleAvatar(
              backgroundImage:
                  ExactAssetImage('assets/images/app_icon_256.png'),
              radius: 25,
            )
          : SizedBox(
              width: size,
              height: size,
              child: CircleAvatar(
                backgroundImage:
                    ExactAssetImage(randomName == Constants.sudoNickname
                        ? 'assets/images/app_icon_256.png'
                        : user.gender == 'male'
                            ? 'assets/images/anonymous_male.png'
                            : 'assets/images/anonymous_female.png'),
              )),
    );
  }

  /// userInfo is null in case it's my avatar profile image
  /// in that case DO NOT use url, instead use userInfo
  static Widget avatarProfileImage({
    required FlintUser? user,
    required double size,
    String? imageUrl,
  }) {
    return user == null
        ? const CircleAvatar(
            backgroundImage: ExactAssetImage('assets/images/app_icon_256.png'),
            radius: 25,
          )
        : SizedBox(
            width: size,
            height: size,
            child: GestureDetector(
              onTap: () => onTapProfileImage(user: user),
              child: CircleAvatar(
                radius: size,
                backgroundColor: Colors.black.withOpacity(0.7),
                child: ClipOval(
                  child: CachedNetworkImage(
                      imageUrl: imageUrl ??= user.profileImageList
                              .firstWhereOrNull((image) => image.represent)
                              ?.imageUrl ??
                          '',
                      fit: BoxFit.cover,
                      width: size,
                      height: size,
                      errorWidget: (_, __, ___) {
                        return const Icon(CupertinoIcons.question,
                            size: 25, color: Colors.grey);
                      },
                      progressIndicatorBuilder: (_, __, ___) {
                        return profilePlaceholder();
                      }),
                ),
              ),
            ));
  }

  /// profileLookupIndex not null when called from Who has seen my profile on Like tab
  static void onTapProfileImage(
      {required FlintUser user,
      int? profileLookupIndex,
      bool? premium = false}) async {
    if (!DebounceService.to.tabEnabled) return;
    DebounceService.to.tabEnabled = false;
    Timer(
        const Duration(seconds: 1), () => DebounceService.to.tabEnabled = true);

    if (navigatorKey.currentContext == null) return;
    HapticFeedback.selectionClick();

    if (user.id == UserInfoService.to.user.value.id!) {
      Navigator.push(
        navigatorKey.currentContext!,
        MaterialPageRoute(
            builder: (context) => MyPage(
                user: user,
                comingFrom: ComingFrom.others,
                hideContents: false)),
      );
    } else {
      bool didPaidBefore = false;
      if (premium!) {
        didPaidBefore = true;
        IapService.to.onPremiumProfileLookup(targetId: user.id!);
      } else {
        didPaidBefore = await IapService.to
            .hasPermission(targetId: user.id!, noFree: false);
      }

      // Do not use Get.to since it will fail on ReactionListPage
      Navigator.push(
        navigatorKey.currentContext!,
        MaterialPageRoute(
            builder: (context) => MyPage(
                user: user,
                comingFrom: ComingFrom.others,
                hideContents: !didPaidBefore,
                profileLookupIndex: profileLookupIndex)),
      );
    }
  }

  static Widget textBubble(String content, double width) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: width,
            decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: const BorderRadius.all(Radius.circular(20.0))),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(content,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'NotoSansKR',
                        fontWeight: FontWeight.w400),
                    textAlign: TextAlign.center),
              ),
            )),
        CustomPaint(size: const Size(18, 13), painter: TextBubbleTriangle())
      ],
    );
  }

  // Popups
  static Map _popupTexts(DefaultPopupType type) {
    String title = '';
    String subtitle = '';

    switch (type) {
      case DefaultPopupType.deleteAccountFirst:
        title = Strings.wait;
        subtitle = Strings.doNotDeleteAccount;
        break;

      case DefaultPopupType.deleteAccountSecond:
        title = Strings.deleteAccountTitle;
        subtitle = Strings.deleteAccountGuide;
        break;

      case DefaultPopupType.report:
        title = Strings.reportTitle;
        break;

      case DefaultPopupType.certDocRequest:
        title = Strings.certPopupTitle;
        break;

      case DefaultPopupType.certDenied:
        title = Strings.deniedPopupTitle;
        break;

      case DefaultPopupType.changeContactSetting:
        title = Strings.changeContactSettingTitle;
        subtitle = Strings.changeContactSettingSubtitle;
        break;

      case DefaultPopupType.changeLocationSetting:
        title = Strings.wait;
        subtitle = Strings.nearbyUserNotAllowed;
        break;

      case DefaultPopupType.exitChat:
        title = Strings.exitTitle;
        subtitle = Strings.exitContent;
        break;

      case DefaultPopupType.noShow:
        title = Strings.noShowTitle;
        subtitle = Strings.noShowContent;
        break;

      case DefaultPopupType.photoTip:
        title = Strings.parksTip;
        subtitle = Strings.photoTip;
        break;

      case DefaultPopupType.introductionTip:
        title = Strings.parksTip;
        subtitle = Strings.introductionTip;
        break;
    }

    return {'title': title, 'subtitle': subtitle};
  }

  static Widget defaultPopupContent(
      {required DefaultPopupType type, String? subtitle}) {
    switch (type) {
      case DefaultPopupType.report:
        ReportController.to.selectedReason = '';
        ReportController.to.fetchReportReasons();
        return GetBuilder<ReportController>(
            init: Get.find<ReportController>(),
            builder: (controller) => SizedBox(
                  width: Get.width - 80,
                  height: checkboxListTileHeight * 4,
                  child: Scrollbar(
                    controller: _reportListController,
                    thumbVisibility: true,
                    child: ListView.builder(
                        controller: _reportListController,
                        itemCount: controller.reasons.length,
                        itemBuilder: (context, index) {
                          return SizedBox(
                            height: checkboxListTileHeight,
                            child: Center(
                              child: Theme(
                                data: ThemeData(
                                  highlightColor: Colors.transparent,
                                  checkboxTheme: CheckboxThemeData(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    CheckboxListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 7),
                                      checkColor: Colors.white,
                                      activeColor: CustomColors.greyDark,
                                      title: Text(controller.reasons[index],
                                          style: const TextStyle(
                                              height: 1.2,
                                              fontSize: 13,
                                              color: CustomColors.greyDark,
                                              fontFamily: 'NotoSansKR',
                                              fontWeight: FontWeight.w400)),
                                      value: controller.selectedReason ==
                                          controller.reasons[index],
                                      onChanged: (bool? newValue) {
                                        HapticFeedback.selectionClick();
                                        if (newValue != null && newValue) {
                                          controller.selectedReason =
                                              controller.reasons[index];
                                          controller.update();
                                        }
                                      },
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 5,
                                          top: checkboxListTileHeight - 1),
                                      child: Container(
                                          color: Colors.grey,
                                          height: 1,
                                          width: Get.width - 100),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                  ),
                ));
      default:
        return SizedBox(
          width: Get.width - 80,
          child: Text(
            subtitle ?? '',
            style: popupSubtitleStyle,
          ),
        );
    }
  }

  static Widget closePopupButton(
      {required BuildContext context,
      required String title,
      bool? popUntilHome = false}) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: Size((Get.width - 90) / 2, 44),
        side: const BorderSide(width: 0.0, color: Colors.transparent),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: CustomColors.greyDark,
        textStyle: popupButtonTextStyle,
      ),
      onPressed: () {
        Navigator.pop(context);
        if (popUntilHome!) {
          Get.until((route) => Get.currentRoute == '/home');
        }
      },
      child: Text(title),
    );
  }

  static Widget popupButton(
      {required String title,
      required Function() onPressed,
      Color? color,
      bool? fullSized = false}) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: Size(fullSized! ? Get.width - 80 : (Get.width - 90) / 2, 44),
        side: const BorderSide(width: 0.0, color: Colors.transparent),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: color ?? CustomColors.greyDark,
        textStyle: popupButtonTextStyle,
      ),
      onPressed: onPressed,
      child: Text(title),
    );
  }

  static Future<void> showModalBottomActionSheet(
      {String? title,
      required List<Widget> actions,
      required BuildContext context}) async {
    final actionsInterspersed = intersperse(const Divider(height: 0), actions);

    await showModalBottomSheet(
        elevation: 10,
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(15),
          ),
        ),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        builder: (context) {
          return SingleChildScrollView(
            child: Wrap(
              children: [
                if (title != null)
                  SizedBox(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Center(
                          child: Text(
                        title,
                        style: modalBottomSheetTitleStyle,
                        textAlign: TextAlign.left,
                      )),
                    ),
                  ),
                if (title != null) const Divider(height: 0),
                ...actionsInterspersed,
                const Divider(height: 0),
                SizedBox(height: MediaQuery.of(context).padding.bottom)
              ],
            ),
          );
        });
  }

  static Future<void> showStoneModalBottomSheet({
    required ChargingType type,
    required bool hasEnoughStone,
    required Function onStoneUse,
    required BuildContext context,
    required int cost,
    int? index,
    int? userId,
    String? nickname,
    int? originalCost,
  }) async {
    String title = '';
    switch (type) {
      case ChargingType.chat:
        title = hasEnoughStone
            ? '${Strings.openChatPrefix} $cost${Strings.stoneActionSheetSuffix}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughOpenChat}\n${Strings.requiredStone} $cost | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.profile:
        title = hasEnoughStone
            ? '${Strings.checkProfilePrefix} $cost${Strings.stoneActionSheetSuffix}\n${Strings.checkProfileSubtitle}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughCheckProfile}\n${Strings.requiredStone} $cost | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.whoSeenMyProfile:
        title = hasEnoughStone
            ? '${Strings.whoSeenMyProfilePrefix} $cost${Strings.stoneActionSheetSuffix}\n${Strings.checkProfileSubtitle}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughCheckProfile}\n${Strings.requiredStone} $cost | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.like:
        title = hasEnoughStone
            ? '${Strings.sendLikePrefix} $cost${Strings.stoneActionSheetSuffix}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})\n${Strings.sendLikeSubtitle}'
            : '${Strings.stoneNotEnoughSendLike}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.profileOpenRequest:
        title = hasEnoughStone
            ? '${Strings.profileOpenPrefix}\n${Strings.stone} $cost${Strings.profileOpenMiddle} $nickname${Strings.profileOpenSuffix}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughProfileOpen}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.moreHotPicks:
        title = hasEnoughStone
            ? '$cost${Strings.moreRecommendSuffix}\n${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}'
            : '${Strings.stoneNotEnoughSeeMoreHotPicks}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.ranchatExpressMatch:
        title = hasEnoughStone
            ? '${Strings.ranchatExpressMatchPrefix} $cost${Strings.stoneActionSheetSuffix}\n${Strings.ranchatExpressMatchSubtitle}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughRanchatExpressMatch}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.ranchatExtendTime:
        title = hasEnoughStone
            ? '${Strings.ranchatExtendTimeMatchPrefix} ${RemoteConfigService.to.remoteConfig.getInt(Constants.timeExtensionUnitKey)}${Strings.ranchatExtendTimeMatchSuffix} $cost${Strings.stoneActionSheetSuffix}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughRanchatExtendTime}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.ranchatProfileOpen:
        title = hasEnoughStone
            ? '${Strings.ranchatProfileOpenPrefix} $cost${Strings.stoneActionSheetSuffix}\n${Strings.profileOpenRequestSentSubtitle}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughRanchatProfileOpen}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.ranchatOpenChatHigh:
        title = hasEnoughStone
            ? '${Strings.openChatHighPart0}$originalCost${Strings.openChatHighPart1}$cost${Strings.openChatHighPart2}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughRanchatOpenChat}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;

      case ChargingType.ranchatOpenChatLow:
        title = hasEnoughStone
            ? '${Strings.openChatLowPart0}$originalCost${Strings.openChatLowPart1}$cost${Strings.openChatLowPart2}\n(${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit})'
            : '${Strings.stoneNotEnoughRanchatOpenChat}\n${Strings.requiredStone} $cost${Strings.stoneUnit} | ${Strings.myStone} ${Utilities.numberFormatter.format(IapService.to.availableStone.value)}${Strings.stoneUnit}';
        break;
    }

    List<Widget> actions = [
      hasEnoughStone
          ? ListTile(
              title: const Center(
                child: Text(
                  Strings.useStone,
                  style: modalBottomSheetActionTitleStyle,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                if (type == ChargingType.chat) {
                  onStoneUse.call(index, userId);
                } else {
                  onStoneUse.call();
                }
              },
            )
          : ListTile(
              title: const Center(
                child: Text(
                  Strings.buyStone,
                  style: modalBottomSheetActionTitleStyle,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                if (type == ChargingType.profile ||
                    type == ChargingType.whoSeenMyProfile) Get.back();

                Navigator.of(context).push(
                  CupertinoPageRoute(
                    fullscreenDialog: true,
                    builder: (context) => const StoneShopPage(),
                  ),
                );
              },
            ),
      ListTile(
        title: Center(
          child: Text(
            type == ChargingType.profile ||
                    type == ChargingType.whoSeenMyProfile ||
                    type == ChargingType.findProfile
                ? Strings.back
                : Strings.cancel,
            style: modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          if (type == ChargingType.profile ||
              type == ChargingType.whoSeenMyProfile ||
              type == ChargingType.findProfile) Get.back();
        },
      )
    ];

    final actionsInterspersed = intersperse(const Divider(height: 0), actions);

    List<TextSpan> textSpans = [];
    if (originalCost != null && hasEnoughStone) {
      final delimiter = '$originalCost${Strings.stone}';
      final strings = title.split(delimiter);
      if (strings.length > 1) {
        final span0 = TextSpan(
          text: strings.first,
          style: modalBottomSheetTitleStyle,
        );
        final span1 = TextSpan(
          text: delimiter,
          style: modalBottomSheetLineThroughStyle,
        );
        final span2 = TextSpan(
          text: strings.last,
          style: modalBottomSheetTitleStyle,
        );
        textSpans = [span0, span1, span2];
      }
    }

    await showModalBottomSheet(
        elevation: 10,
        context: context,
        isDismissible: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(10),
          ),
        ),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        builder: (context) {
          return Wrap(
            children: [
              SizedBox(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Center(
                    child: textSpans.isEmpty
                        ? Text(
                            title,
                            style: modalBottomSheetTitleStyle,
                            textAlign: TextAlign.left,
                          )
                        : RichText(text: TextSpan(children: textSpans)),
                  ),
                ),
              ),
              const Divider(height: 0),
              ...actionsInterspersed,
              const Divider(height: 0),
              SizedBox(height: MediaQuery.of(context).padding.bottom)
            ],
          );
        });
  }

  static void showDefaultPopup(
      {required DefaultPopupType type,
      required List<Widget> buttons,
      bool? barrierDismissible}) {
    if (navigatorKey.currentContext == null) return;
    Vibrate.feedback(FeedbackType.warning);

    final texts = _popupTexts(type);

    showDialog(
      barrierDismissible: barrierDismissible ?? true,
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        title: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            texts['title'],
            style: popupTitleStyle,
          ),
        ),
        content: defaultPopupContent(type: type, subtitle: texts['subtitle']),
        actions: buttons,
      ),
    );
  }

  static Widget editProfileButton(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: Size(Get.width - 90, 44),
        side: const BorderSide(width: 0.0, color: Colors.transparent),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: CustomColors.blue,
        textStyle: popupButtonTextStyle,
      ),
      onPressed: () {
        Navigator.pop(context);
        Navigator.of(context).push(
          CupertinoPageRoute(
            settings: const RouteSettings(name: Constants.editProfileRouteName),
            fullscreenDialog: true,
            builder: (context) =>
                const ProfileEditPage(isIntro: false, showBackButton: false),
          ),
        );
      },
      child: const Text(Strings.editProfile),
    );
  }

  static Widget emptyContentPlaceholder(
      {required String title, Color? color, double? size}) {
    final textStyle = TextStyle(
      color: color ?? Colors.grey,
      fontSize: 14,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500,
    );

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            color: color ?? Colors.grey,
            size: size ?? 40,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: textStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static const searchBarBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: CustomColors.lightGrey, width: 1));

  static Widget nothingFound({required String title}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.exclamationmark_bubble,
            color: CustomColors.grey,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(title, style: nothingFoundTextStyle, textAlign: TextAlign.center)
        ],
      ),
    );
  }

  static AppBar appBar(BuildContext context) {
    Widget notificationBell = IconButton(
        onPressed: () {
          Navigator.of(context).push(
            CupertinoPageRoute(
              fullscreenDialog: true,
              builder: (context) => const NotificationPage(),
            ),
          );
        },
        icon: Stack(
          children: [
            const Icon(CupertinoIcons.bell, color: Colors.white, size: 27),
            GetBuilder<TalkPageController>(
                init: TalkPageController.to,
                global: false,
                builder: (controller) => Positioned(
                      top: 2,
                      right: 3,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: controller.hasNewNoti
                              ? Colors.red
                              : Colors.transparent,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12.0),
                          ),
                        ),
                      ),
                    ))
          ],
        ));

    Widget stoneShopButton = Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        icon: Obx(() => Image.asset(
              IapService.to.hasEvent.value
                  ? 'assets/images/stone_shop_event.png'
                  : 'assets/images/stone_shop.png',
              width: IapService.to.hasEvent.value ? 34 : 24,
              height: IapService.to.hasEvent.value ? 34 : 24,
            )),
        onPressed: () {
          Navigator.of(context).push(
            CupertinoPageRoute(
              fullscreenDialog: true,
              builder: (context) => const StoneShopPage(),
            ),
          );
        },
      ),
    );

    return AppBar(
      backgroundColor: CustomColors.blue,
      automaticallyImplyLeading: false,
      toolbarHeight: kToolbarHeight + 1,
      elevation: 0.0,
      leading: TextButton(
          child: const Text(
            Strings.my,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontFamily: 'NotoSansKR',
              fontWeight: FontWeight.w500,
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => MyPage(
                      user: UserInfoService.to.user.value,
                      comingFrom: ComingFrom.my,
                      hideContents: false)),
            );
          }),
      leadingWidth: 80,
      actions: [notificationBell, stoneShopButton],
    );
  }
}

class TextBubbleTriangle extends CustomPainter {
  late Paint painter;
  TextBubbleTriangle() {
    painter = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.fill;
  }

  @override
  void paint(Canvas canvas, Size size) {
    var path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    canvas.drawPath(path, painter);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
