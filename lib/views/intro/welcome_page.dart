import 'package:flint/services/chat_service.dart';
import 'package:flint/services/dynamic_link_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:get/get.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/strings.dart';
import 'package:keyboard_utils/keyboard_aware/keyboard_aware.dart';
import 'package:flint/constants.dart' as Constants;

import '../../services/event_service.dart';
import '../../services/remote_config_service.dart';


class WelcomePage extends StatefulWidget {
  const WelcomePage({Key? key}) : super(key: key);

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _textEditingController = TextEditingController();
  int _freeStone = 30;

  static const ruleTitleTextStyle = TextStyle(
      fontSize: 16,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600
  );

  static final ruleSubTitleTextStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.white.withOpacity(0.7),
      fontWeight: FontWeight.w400
  );

  static const inviteCodeTitleStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 14,
      color: Colors.white,
      fontWeight: FontWeight.w500
  );

  static const inviteCodeStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 16,
      color: Colors.white,
      fontWeight: FontWeight.w500
  );

  static final inviteGuideStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.white.withOpacity(0.7),
      fontWeight: FontWeight.w400
  );

  Widget get rulesContainer {
    return KeyboardAware(
      builder: (context, config) {
        return AnimatedSwitcher(
          duration: const Duration(microseconds: 0),
          child: config.isKeyboardOpen
              ? Container()
              : Column(
                children: [
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(Strings.ruleTitle1,
                              textAlign: TextAlign.start,
                              style: ruleTitleTextStyle),
                          Text(
                            Strings.ruleContent1,
                            textAlign: TextAlign.start,
                            style: ruleSubTitleTextStyle,
                          ),
                          const SizedBox(height: 20),
                          const Text(Strings.ruleTitle2,
                              textAlign: TextAlign.start,
                              style: ruleTitleTextStyle),
                          Text(
                            Strings.ruleContent2,
                            textAlign: TextAlign.start,
                            style: ruleSubTitleTextStyle,
                          ),
                          const SizedBox(height: 20),
                          const Text(Strings.ruleTitle3,
                              textAlign: TextAlign.start,
                              style: ruleTitleTextStyle),
                          Text(
                            Strings.ruleContent3,
                            textAlign: TextAlign.start,
                            style: ruleSubTitleTextStyle,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Container(color: Colors.white, height: 1.5),
                ],
              ),
        );
      },
    );
  }

  Widget get inviteCodeContainer {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: Text(
              Strings.inviteCode,
              style: inviteCodeTitleStyle),
        ),
        const SizedBox(height: 5),
        Container(
          width: Get.width - 40,
            height: 50,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              color: Colors.white24
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: TextField(
                  maxLines: 1,
                  cursorColor: Colors.white,
                  controller: _textEditingController,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: Strings.inviteCodeHint,
                    hintStyle: inviteCodeStyle,
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                  style: inviteCodeStyle,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            )),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Text(
              '${Strings.inviteGuidePrefix} $_freeStone${Strings.inviteGuideSuffix}',
              style: inviteGuideStyle),
        )
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    if (DynamicLinkService.to.inviteCode != null) {
      _textEditingController.text = DynamicLinkService.to.inviteCode!;
    }
    _fetchRemoteConfig();
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: KeyboardDismissOnTap(
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Image.asset(
                'assets/images/welcome_bg.png',
                fit: BoxFit.fitHeight,
                height: double.infinity,
                width: double.infinity,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 70),
                      SharedWidgets.welcomeHeadline(
                          title: UserInfoService.to.isSignUp
                              ? Strings.welcome
                              : Strings.welcomeBack,
                          subTitle: Strings.pleaseKeepRules),
                      const SizedBox(height: 20),
                      rulesContainer,
                      const SizedBox(height: 20),
                      if (UserInfoService.to.isSignUp)
                        inviteCodeContainer
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 74),
                  child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SharedWidgets.textButton(
                          Strings.understood,
                          CustomColors.purpleLight,
                          Colors.white,
                          _onTapConfirm)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _fetchRemoteConfig() async {
    await RemoteConfigService.to.initConfig();
    setState(() {
      _freeStone = RemoteConfigService.to.remoteConfig.getInt(Constants.freeStoneRecommendation);
    });
  }

  void _onTapConfirm() async {
    if (UserInfoService.to.isSignUp && _textEditingController.text.isNotEmpty) {
      final success = await DynamicLinkService.to.redeemInviteCode(_textEditingController.text);
      if (!success) return;
    }
    await UserInfoService.to.fetchUserInfo();
    EventService.to.logEvent(type: EventLogType.signup);
    Get.offAllNamed('/home');
  }
}