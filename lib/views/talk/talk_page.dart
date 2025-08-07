import 'dart:io';
import 'dart:ui';
import 'dart:math';
import '../../services/iap_service.dart';
import '../../strings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flint/constants.dart' as Constants;
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/views/talk/waiting_background.dart';
// Controllers
import '../../controllers/talk_page_controller.dart';
import 'package:flint/services/chat_service.dart';
import 'package:flint/services/user_info_service.dart';
import '../../services/remote_config_service.dart';
// External packages
import 'package:get/get.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';


class TalkPage extends StatefulWidget {
  const TalkPage({Key? key}) : super(key: key);

  @override
  State<TalkPage> createState() => _TalkPageState();
}

class _TalkPageState extends State<TalkPage> {
  static const double avatarSize = 110;
  final _controller = TalkPageController.to;
  bool _showActivityIndicator = false;

  static const titleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const nicknameStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w700,
  );

  static const matchedTitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final ruleStylePlain = TextStyle(
    color: CustomColors.greyDark,
    fontSize: Platform.isIOS ? 15 : 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final ruleStyleHighlight = TextStyle(
    color: CustomColors.blue,
    fontSize: Platform.isIOS ? 15 : 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const subtitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonStyle = TextStyle(
    color: Colors.white,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
    height: 1.1,
  );

  static const buttonCaptionStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
    height: 1.2
  );

  static const countdownStyle = TextStyle(
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontSize: 14,
      fontWeight: FontWeight.w400
  );


  Widget get rotatingAvatar {
    return Stack(
      alignment: Alignment.center,
      children: [
        LoopAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 2 * pi),
          duration: const Duration(milliseconds: 5550),
          builder: (context, value, _) {
            return Transform.rotate(
              angle: value, // use value
              child: SizedBox(
                child: Image.asset(
                  'assets/images/standby_circle_0.png',
                  fit: BoxFit.fitWidth,
                  width: avatarSize * 1.8,
                ),
              ),
            );
          },
        ),
        LoopAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 2 * pi),
          duration: const Duration(milliseconds: 4470),
          builder: (context, value, _) {
            return Transform.rotate(
              angle: value, // use value
              child: SizedBox(
                child: Image.asset(
                  'assets/images/standby_circle_1.png',
                  fit: BoxFit.fitWidth,
                  width: avatarSize * 1.5,
                ),
              ),
            );
          },
        ),
        LoopAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 2 * pi),
          duration: const Duration(milliseconds: 3000),
          builder: (context, value, _) {
            return Transform.rotate(
              angle: value, // use value
              child: SizedBox(
                child: Image.asset(
                  'assets/images/standby_circle_2.png',
                  fit: BoxFit.fitWidth,
                  width: avatarSize * 1.3,
                ),
              ),
            );
          },
        ),
        SharedWidgets.avatarProfileImage(user: UserInfoService.to.user.value, size: avatarSize),
      ],
    );
  }

  Widget get standbyBody {
    final stone = RemoteConfigService.to.remoteConfig.getInt(Constants.stoneRanchatExpressMatchKey);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: rotatingAvatar,
          ),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Text(
                  Strings.standbyTitle,
                  style: titleStyle,
                ),
                SizedBox(height: 5),
                Text(
                  Strings.standbySubtitle,
                  style: subtitleStyle,
                  maxLines: 2,
                )
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(22))),
                      backgroundColor: CustomColors.blue,
                      textStyle: buttonStyle,
                    ),
                    child: Column(
                      children: const [
                        Text(
                          Strings.normalMatch,
                          style: buttonTitleStyle,
                        ),
                        Text(
                          Strings.free,
                          style: buttonCaptionStyle,
                        ),
                      ],
                    ),
                    onPressed: _controller.tryMatch,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(22))),
                      backgroundColor: CustomColors.hotPink,
                      textStyle: buttonStyle,
                    ),
                    child: Column(
                      children: [
                        const Text(
                          Strings.expressMatch,
                          style: buttonTitleStyle,
                        ),
                        Text(
                          '${Strings.stone} $stone${Strings.stoneUnit}',
                          style: buttonCaptionStyle,
                        ),
                      ],
                    ),
                    onPressed: _onTapExpressMatch,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget get waitingBody {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const WaitingBackground(),
              rotatingAvatar,
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Text(
                Strings.waitingTitle,
                style: titleStyle,
              ),
              SizedBox(height: 5),
              Text(
                Strings.waitingSubtitle,
                style: subtitleStyle,
                maxLines: 3,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton(
              style: TextButton.styleFrom(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(22))),
                backgroundColor: Colors.grey,
                textStyle: buttonStyle,
              ),
              child: const Text(
                Strings.cancelWaiting,
                style: buttonStyle,
              ),
              onPressed: _controller.cancelWaiting,
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget get matchedBody {
    return GetBuilder<ChatService>(
        init: ChatService.to,
        global: false,
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      LoopAnimationBuilder<double>(
                        tween: Tween(begin: 3.0, end: 15.0),
                        duration: const Duration(milliseconds: 2530),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Opacity(
                              opacity: 1 - value / 15,
                              child: CircleAvatar(
                                radius: value,
                                backgroundColor: CustomColors.rotatingCircle0,
                              ),
                            ),
                          );
                        },
                      ),
                      LoopAnimationBuilder<double>(
                        tween: Tween(begin: 3.0, end: 15.0),
                        duration: const Duration(milliseconds: 1930),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Opacity(
                              opacity: 1 - value / 15,
                              child: CircleAvatar(
                                radius: value,
                                backgroundColor: CustomColors.rotatingCircle1,
                              ),
                            ),
                          );
                        },
                      ),
                      LoopAnimationBuilder<double>(
                        tween: Tween(begin: 3.0, end: 15.0),
                        duration: const Duration(milliseconds: 1580),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Opacity(
                              opacity: 1 - value / 15,
                              child: CircleAvatar(
                                radius: value,
                                backgroundColor: CustomColors.rotatingCircle2,
                              ),
                            ),
                          );
                        },
                      ),
                      CircleAvatar(
                        radius: avatarSize / 2,
                        backgroundColor: Colors.black.withOpacity(0.7),
                        child: ClipOval(
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                            child: CachedNetworkImage(
                                imageUrl: controller.chatState?.user?.profileImageList.firstWhereOrNull((image) => image.represent)?.imageUrl ?? '',
                                fit: BoxFit.cover,
                                width: avatarSize,
                                height: avatarSize,
                                errorWidget: (_, __, ___) {
                                  return const Icon(
                                    CupertinoIcons.question,
                                    size: avatarSize / 2,
                                    color: Colors.grey,
                                  );
                                },
                                progressIndicatorBuilder: (_, __, ___) {
                                  return SharedWidgets.profilePlaceholder();
                                }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(children: [
                            TextSpan(
                              text: controller.chatState?.randomName,
                              style: nicknameStyle,
                            ),
                            const TextSpan(
                              text: Strings.matchedTitle,
                              style: matchedTitleStyle,
                            ),
                          ])),
                      const SizedBox(height: 5),
                      const Text(
                        Strings.matchedSubtitle,
                        style: subtitleStyle,
                        maxLines: 2,
                      )
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(22))),
                      backgroundColor: CustomColors.blue,
                      textStyle: buttonStyle,
                    ),
                    child: const Text(
                      Strings.enterRandomChat,
                      style: buttonStyle,
                    ),
                    onPressed: _onTapEnter,
                  ),
                ),
                const SizedBox(height: 5),
                if (controller.chatState?.unmatchAt != null)
                  CountdownTimer(
                    endTime: controller.chatState?.unmatchAt,
                    widgetBuilder: (_, CurrentRemainingTime? time) {
                      if (time == null) return const Text('');
                      final sec = time.sec == null ? '0' : '${time.sec}';
                      return Text(
                        '$sec${Strings.second}',
                        style: countdownStyle,
                      );
                    },
                  ),
                const SizedBox(height: 40),
              ],
            ),
          );
        });
  }

  Widget get enteredBody {
    return GetBuilder<ChatService>(
        init: ChatService.to,
        global: false,
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: CircleAvatar(
                    radius: avatarSize / 2,
                    backgroundColor: Colors.black.withOpacity(0.7),
                    child: ClipOval(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                        child: CachedNetworkImage(
                            imageUrl: controller.chatState?.user?.profileImageList.firstWhereOrNull((image) => image.represent)?.imageUrl ?? '',
                            fit: BoxFit.cover,
                            width: avatarSize,
                            height: avatarSize,
                            errorWidget: (_, __, ___) {
                              return const Icon(
                                CupertinoIcons.question,
                                size: avatarSize / 2,
                                color: Colors.grey,
                              );
                            },
                            progressIndicatorBuilder: (_, __, ___) {
                              return SharedWidgets.profilePlaceholder();
                            }),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(children: [
                            TextSpan(
                              text: controller.chatState?.randomName,
                              style: nicknameStyle,
                            ),
                            const TextSpan(
                              text: Strings.enteredTitle,
                              style: matchedTitleStyle,
                            ),
                          ])),
                      const SizedBox(height: 5),
                      const Text(
                        Strings.enteredSubtitle,
                        style: subtitleStyle,
                        maxLines: 2,
                      )
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: (Get.width - 60) / 2,
                      height: 44,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(22))),
                          backgroundColor: CustomColors.blue,
                          textStyle: buttonStyle,
                        ),
                        child: const Text(
                          Strings.enterRandomChat,
                          style: buttonStyle,
                        ),
                        onPressed: _onTapEnter,
                      ),
                    ),
                    const SizedBox(width: 20),
                    SizedBox(
                      width: (Get.width - 60) / 2,
                      height: 44,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(22))),
                          backgroundColor: CustomColors.blue,
                          textStyle: buttonStyle,
                        ),
                        child: const Text(
                          Strings.finishRandomChat,
                          style: buttonStyle,
                        ),
                        onPressed: _onTapFinish,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        });
  }

  @override
  void initState() {
    super.initState();
    _controller.watchNewNotification();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        ChatService.to.fetchChatState();
      },
      child: Scaffold(
        appBar: SharedWidgets.appBar(context),
        body: Stack(
          children: [
            GetBuilder<ChatService>(
                init: ChatService.to,
                global: false,
                builder: (controller) {
                  if (controller.chatState?.standbyState == ChatStates.WAITING.name) {
                    return waitingBody;
                  } else if (controller.chatState?.standbyState == ChatStates.MATCHED.name ) {
                    return matchedBody;
                  } else if (controller.chatState?.standbyState == ChatStates.ENTERED.name) {
                    return enteredBody ;
                  }
                  return standbyBody ;
                }
            ),
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator,
          ],
        ),
      ),
    );
  }

  void _onTapExpressMatch() async {
    SharedWidgets.showStoneModalBottomSheet(
      type: ChargingType.ranchatExpressMatch,
      hasEnoughStone: IapService.to.availableStone.value >= RemoteConfigService.to.remoteConfig.getInt(Constants.stoneRanchatExpressMatchKey),
      cost: RemoteConfigService.to.remoteConfig.getInt(Constants.stoneRanchatExpressMatchKey),
      onStoneUse: () => _controller.tryExpressMatch(),
      context: context,
    );
  }

  void _onTapEnter() async {
    setState(() => _showActivityIndicator = true);
    await ChatService.to.enterRandomChannel();
    setState(() => _showActivityIndicator = false);
  }

  void _onTapFinish() async {
    ChatService.to.finishRandomChat();
  }
}
