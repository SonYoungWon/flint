import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/settings_controller.dart';
// Controllers
import 'package:flint/services/user_info_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_app_bar/my_page/avoid_contacts_page.dart';
import 'package:flint/views/shared_app_bar/my_page/ban_list_view_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// External packages
import 'package:get/get.dart';
import 'package:jiffy/jiffy.dart';

import '../../../strings.dart';
// UI
import '../../shared_widgets.dart';
import '../../tutorial/tutorial_page.dart';
import '../../web_view_page.dart';
import 'invite_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    Key? key,
  }) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const bizInfoLink =
      'https://www.ftc.go.kr/bizCommPop.do?wrkr_no=4998102395';
  static const buttonSizeFixed = Size(90, 35);
  static const animationDuration = Duration(milliseconds: 200);
  final _scrollController = ScrollController();
  final _settingsController = Get.put(SettingsController());

  bool _showBanList = false;

  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const menuTitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const menuSubtitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonTextStyle = TextStyle(
      height: 1.2,
      fontSize: 15,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const warningTextStyle = TextStyle(
      fontSize: 13,
      color: Colors.grey,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  static const infoTextStyle = TextStyle(
      height: 1.6,
      fontSize: 13,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  static const linkTextStyle = TextStyle(
    height: 1.6,
    fontSize: 13,
    color: CustomColors.greyDark,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.underline,
  );

  Widget get lineSeparator {
    return const Divider(
      color: CustomColors.lightGrey,
      height: 0,
      thickness: 0,
    );
  }

  Widget get sectionSeparator {
    return Container(
      color: Colors.grey.withOpacity(0.2),
      height: 20,
    );
  }

  Widget get backgroundDimmer {
    return AnimatedSwitcher(
      duration: animationDuration,
      child: _showBanList
          ? Container(color: Colors.black.withOpacity(0.5))
          : Container(),
    );
  }

  Widget get userInfoContainer {
    return Row(
      children: [
        IgnorePointer(
            child: SharedWidgets.avatarProfileImage(
          user: UserInfoService.to.user.value,
          size: 45,
        )),
        const SizedBox(width: 10),
        Text(
          UserInfoService.to.user.value.nickname ?? 'Unknown',
          style: nicknameStyle,
        )
      ],
    );
  }

  Widget get titleContainer {
    return const SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.settingsTitle,
              style: SharedWidgets.sectionTitleStyle,
            ),
            Text(
              Strings.settingsSubtitle,
              style: SharedWidgets.sectionSubtitleStyle,
            )
          ],
        ),
      ),
    );
  }

  Widget genderButton(PreferredGender type) {
    String title = '';

    switch (type) {
      case PreferredGender.male:
        title = Strings.male;
        break;

      case PreferredGender.female:
        title = Strings.female;
        break;

      case PreferredGender.all:
        title = Strings.all;
        break;
    }

    return TextButton(
      style: TextButton.styleFrom(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        fixedSize: buttonSizeFixed,
        backgroundColor: UserInfoService.to.user.value.preferGender == type.name
            ? CustomColors.blue
            : CustomColors.lightGrey.withOpacity(0.8),
      ),
      onPressed: () {
        HapticFeedback.selectionClick();
        setState(() {
          UserInfoService.to.user.value.preferGender = type.name;
        });
      },
      child: Text(
        title,
        style: buttonTextStyle,
      ),
    );
  }

  Widget get genderSelector {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(Strings.preferredGender, style: menuTitleStyle),
          const SizedBox(height: 10),
          Row(
            children: [
              genderButton(PreferredGender.male),
              const SizedBox(width: 10),
              genderButton(PreferredGender.female),
              const SizedBox(width: 10),
              genderButton(PreferredGender.all),
            ],
          ),
          const SizedBox(height: 15),
          lineSeparator
        ],
      ),
    );
  }

  Widget pushSettingsButton(PushChannel channel, ButtonType buttonType) {
    final title =
        buttonType == ButtonType.allow ? Strings.allowPush : Strings.banPush;
    Color color = CustomColors.blue;

    switch (channel) {
      case PushChannel.chat:
        if (buttonType == ButtonType.allow) {
          color = UserInfoService.to.user.value.chatAgree ?? true
              ? CustomColors.blue
              : CustomColors.lightGrey.withOpacity(0.8);
        } else {
          color = UserInfoService.to.user.value.chatAgree ?? true
              ? CustomColors.lightGrey.withOpacity(0.8)
              : CustomColors.blue;
        }
        break;

      case PushChannel.interaction:
        if (buttonType == ButtonType.allow) {
          color = UserInfoService.to.user.value.interactionAgree ?? true
              ? CustomColors.blue
              : CustomColors.lightGrey.withOpacity(0.8);
        } else {
          color = UserInfoService.to.user.value.interactionAgree ?? true
              ? CustomColors.lightGrey.withOpacity(0.8)
              : CustomColors.blue;
        }
        break;

      case PushChannel.marketing:
        if (buttonType == ButtonType.allow) {
          color = UserInfoService.to.user.value.marketingAgree ?? false
              ? CustomColors.blue
              : CustomColors.lightGrey.withOpacity(0.8);
        } else {
          color = UserInfoService.to.user.value.marketingAgree ?? false
              ? CustomColors.lightGrey.withOpacity(0.8)
              : CustomColors.blue;
        }
        break;
    }

    return TextButton(
      style: TextButton.styleFrom(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        fixedSize: buttonSizeFixed,
        backgroundColor: color,
      ),
      onPressed: () {
        HapticFeedback.selectionClick();
        setState(() {
          switch (channel) {
            case PushChannel.marketing:
              UserInfoService.to.user.value.marketingAgree =
                  buttonType == ButtonType.allow;
              _showMarketingPopup(agreed: buttonType == ButtonType.allow);
              break;

            case PushChannel.interaction:
              UserInfoService.to.user.value.interactionAgree =
                  buttonType == ButtonType.allow;
              break;

            case PushChannel.chat:
              UserInfoService.to.user.value.chatAgree =
                  buttonType == ButtonType.allow;
              break;
          }
        });
      },
      child: Text(
        title,
        style: buttonTextStyle,
      ),
    );
  }

  Widget pushSetting({required PushChannel channel}) {
    String title;

    switch (channel) {
      case PushChannel.chat:
        title = Strings.chatPushTitle;
        break;

      case PushChannel.interaction:
        title = Strings.interactionPushTitle;
        break;

      case PushChannel.marketing:
        title = Strings.marketingPushTitle;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          Text(title, style: menuTitleStyle),
          if (channel == PushChannel.marketing) const SizedBox(height: 2),
          if (channel == PushChannel.marketing)
            const Text(
              Strings.marketingPushSubtitle,
              style: menuSubtitleStyle,
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              pushSettingsButton(channel, ButtonType.allow),
              const SizedBox(width: 10),
              pushSettingsButton(channel, ButtonType.deny),
            ],
          ),
          const SizedBox(height: 15),
          lineSeparator
        ],
      ),
    );
  }

  Widget get banList {
    return AnimatedSwitcher(
        duration: animationDuration,
        child: _showBanList
            ? Container(
                width: Get.width - 40,
                height: 450,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(
                    Radius.circular(10.0),
                  ),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            Strings.bannedUsers,
                            style: SharedWidgets.popupTitleStyle,
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            Strings.banInstruction,
                            style: SharedWidgets.popupSubtitleStyle,
                          ),
                          Expanded(
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (ScrollNotification scroll) {
                                _settingsController.handleBanListScrollEvent(
                                    scroll: scroll);
                                return true;
                              },
                              child: GetBuilder<SettingsController>(
                                  builder: (controller) => controller
                                          .bannedUsers.isEmpty
                                      ? SharedWidgets.emptyContentPlaceholder(
                                          title: Strings.hasNoBanUser)
                                      : Scrollbar(
                                          controller: _scrollController,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(top: 10),
                                            child: ListView.builder(
                                                padding: EdgeInsets.zero,
                                                controller: _scrollController,
                                                scrollDirection: Axis.vertical,
                                                itemCount: controller
                                                    .bannedUsers.length,
                                                itemBuilder: (context, index) {
                                                  return BanListViewItem(
                                                      index: index,
                                                      controller: controller);
                                                }),
                                          ),
                                        )),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        iconSize: 22,
                        color: CustomColors.greyDark,
                        icon: const Icon(CupertinoIcons.xmark_circle_fill),
                        onPressed: () {
                          setState(() => _showBanList = false);
                          _settingsController.clearBanList();
                        },
                      ),
                    ),
                  ],
                ),
              )
            : IgnorePointer(child: Container()));
  }

  Widget menuItem(MenuType type) {
    String title = '';
    bool showChevron = true;

    switch (type) {
      case MenuType.invite:
        title = Strings.inviteFriend;
        break;

      case MenuType.banList:
        title = Strings.bannedUsers;
        break;

      case MenuType.contact:
        title = Strings.contactUsLong;
        break;

      case MenuType.tutorial:
        title = Strings.tutorial;
        break;

      case MenuType.avoidContacts:
        title = Strings.avoidContacts;
        break;

      case MenuType.logOut:
        title = Strings.logOut;
        showChevron = false;
        break;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTapArrowMenu(type),
      child: Column(
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                Text(title, style: menuTitleStyle),
                const Spacer(),
                if (showChevron)
                  const Icon(
                    CupertinoIcons.chevron_forward,
                    color: CustomColors.grey,
                    size: 18,
                  )
              ],
            ),
          ),
          lineSeparator
        ],
      ),
    );
  }

  /// Copy of SharedWidget's closeButton but has more on onPressed
  Widget get closeButton {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        iconSize: 24,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.xmark),
        onPressed: () {
          // Revert changes by overriding data from server
          UserInfoService.to.fetchUserInfo();
          Get.back();
        },
      ),
    );
  }

  Widget get saveButton {
    return TextButton(
      style: TextButton.styleFrom(
        fixedSize: Size(Get.width - 40, 44),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22))),
        backgroundColor: CustomColors.blue,
      ),
      onPressed: () async {
        final success = await UserInfoService.to.updateUserInfo();
        if (success) Get.back();
      },
      child: const Text(
        Strings.save,
        style: buttonTextStyle,
      ),
    );
  }

  Widget get footer {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RichText(
              textAlign: TextAlign.center,
              text: TextSpan(children: [
                const TextSpan(
                  text: Strings.businessInfoContent,
                  style: infoTextStyle,
                ),
                TextSpan(
                    text: Strings.checkBusinessInfo,
                    style: linkTextStyle,
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.of(context).push(
                          CupertinoPageRoute(
                            fullscreenDialog: true,
                            builder: (context) => const WebViewPage(
                                title: Strings.businessInfo, url: bizInfoLink),
                          ),
                        );
                      })
              ])),
          const SizedBox(height: 15),
          RichText(
              textAlign: TextAlign.center,
              text: TextSpan(children: [
                TextSpan(
                    text: Strings.privacyPolicy,
                    style: linkTextStyle,
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.of(context).push(
                          CupertinoPageRoute(
                            fullscreenDialog: true,
                            builder: (context) => const WebViewPage(
                                title: Strings.privacyPolicy,
                                url: Constants.privacyPolicyUrl),
                          ),
                        );
                      })
              ])),
          const SizedBox(height: 15),
          RichText(
              textAlign: TextAlign.center,
              text: TextSpan(children: [
                TextSpan(
                    text: Strings.deleteAccount,
                    style: linkTextStyle,
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        final buttons = [
                          SharedWidgets.popupButton(
                            title: Strings.contactUsShort,
                            color: CustomColors.warning,
                            onPressed: () async {
                              Navigator.pop(context);
                              _settingsController.launchEmail();
                            },
                          ),
                          SharedWidgets.popupButton(
                            title: Strings.deleteAccount,
                            color: CustomColors.greyDark,
                            onPressed: () {
                              Navigator.pop(context);
                              _showDeleteAccountSecondPopup();
                            },
                          ),
                        ];
                        SharedWidgets.showDefaultPopup(
                            type: DefaultPopupType.deleteAccountFirst,
                            buttons: buttons);
                      })
              ])),
          const SizedBox(height: 20),
          GetBuilder<SettingsController>(
            builder: (controller) => Text(
              'Flint ${controller.appVersion}(${controller.buildNumber})',
              style: infoTextStyle,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // initializeDateFormatting(Localizations.localeOf(context).languageCode, null);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _showBanList = false);
        _settingsController.clearBanList();
      },
      child: Scaffold(
          appBar: AppBar(
              flexibleSpace:
                  Container(decoration: SharedWidgets.gradientDecoration),
              automaticallyImplyLeading: false,
              elevation: 0,
              leadingWidth: 300,
              leading: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: userInfoContainer,
              ),
              actions: [closeButton]),
          body: Stack(
            alignment: Alignment.center,
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    titleContainer,
                    const SizedBox(height: 30),
                    genderSelector,
                    pushSetting(channel: PushChannel.chat),
                    pushSetting(channel: PushChannel.interaction),
                    pushSetting(channel: PushChannel.marketing),
                    const SizedBox(height: 30),
                    sectionSeparator,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          menuItem(MenuType.invite),
                          menuItem(MenuType.banList),
                          menuItem(MenuType.contact),
                          menuItem(MenuType.tutorial),
                          menuItem(MenuType.avoidContacts),
                          menuItem(MenuType.logOut),
                          const SizedBox(height: 10),
                          const Text(
                            Strings.deleteAccountWarning,
                            style: warningTextStyle,
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                    saveButton,
                    footer,
                    SizedBox(
                        height: MediaQuery.of(context).padding.bottom + 10),
                  ],
                ),
              ),
              backgroundDimmer,
              banList,
            ],
          )),
    );
  }

  void _onTapArrowMenu(MenuType type) async {
    switch (type) {
      case MenuType.invite:
        Get.to(() => const InvitePage());
        break;

      case MenuType.banList:
        setState(() => _showBanList = true);
        _settingsController.fetchBanList(page: 0);
        break;

      case MenuType.contact:
        _settingsController.launchEmail();
        break;

      case MenuType.tutorial:
        _presentTutorial();
        break;

      case MenuType.avoidContacts:
        Get.to(() => const AvoidContactsPage());
        break;

      case MenuType.logOut:
        final actions = [
          ListTile(
            title: const Center(
              child: Text(
                Strings.logOut,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              UserInfoService.to.logOut();
            },
          ),
        ];

        SharedWidgets.showModalBottomActionSheet(
            title: Strings.logoutTitle, actions: actions, context: context);
        break;
    }
  }

  void _showDeleteAccountSecondPopup() {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.confirmDeleteAccount,
        color: CustomColors.warning,
        onPressed: () {
          Navigator.pop(context);
          UserInfoService.to.deleteAccount();
        },
      ),
      SharedWidgets.closePopupButton(context: context, title: Strings.cancel)
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.deleteAccountSecond, buttons: buttons);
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

  void _showMarketingPopup({required bool agreed}) {
    final contentPrefix = agreed
        ? Strings.marketingPopupAgreeContentPrefix
        : Strings.marketingPopupDisagreeContentPrefix;
    final dateString = Jiffy.now().yMMMMd;
    const contentSuffix = Strings.marketingPopupContentSuffix;
    final content = contentPrefix + dateString + contentSuffix;

    showDialog(
      barrierDismissible: true,
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        title: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            agreed
                ? Strings.marketingPopupAgreeTitle
                : Strings.marketingPopupDisagreeTitle,
            style: SharedWidgets.popupTitleStyle,
          ),
        ),
        content: SizedBox(
          width: Get.width - 80,
          child: Text(
            content,
            style: SharedWidgets.popupSubtitleStyle,
          ),
        ),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              fixedSize: Size((Get.width - 80), 44),
              side: const BorderSide(width: 0.0, color: Colors.transparent),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(22))),
              backgroundColor: CustomColors.blue,
              textStyle: SharedWidgets.popupButtonTextStyle,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(Strings.confirm),
          )
        ],
      ),
    );
  }
}
