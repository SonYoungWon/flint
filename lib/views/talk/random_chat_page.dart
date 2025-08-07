import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/chat_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/chat/report_chat_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../../controllers/my_page_controller.dart';
import '../../controllers/random_chat_page_controller.dart';
import '../../models/data_model.dart';
import '../../services/event_service.dart';
import '../../services/iap_service.dart';
import '../../services/remote_config_service.dart';
import '../../strings.dart';
import '../shared_app_bar/my_page/my_page.dart';
import '../shared_app_bar/stone_shop/stone_shop_page.dart';

enum HeaderButtonType {
  profileOpen,
  openChatHigh,
  openChatLow,
  accept,
  deny,
}

class RandomChatPage extends StatefulWidget {
  final Channel channel;
  final FlintUser partner;
  final String randomName;

  const RandomChatPage({
    Key? key,
    required this.channel,
    required this.partner,
    required this.randomName,
  }) : super(key: key);

  @override
  State<RandomChatPage> createState() => _RandomChatPageState();
}

class _RandomChatPageState extends State<RandomChatPage> {
  static const double messageAvatarSize = 40;
  static const double titleAvatarSize = 38;
  static const double headerSidePadding = 20;
  static const double headerVerticalPadding = 7;
  static const int maxMessageLength = 30;
  final double _buttonHeight = Platform.isIOS ? 42 : 38;
  final _buttonWidth = (Get.width - 60) / 2;

  final _focusNode = FocusNode();
  final _screenshotController = ScreenshotController();
  final _messageTextEditingController = TextEditingController();
  late final RandomChatPageController _controller;
  StreamSubscription? _subscription;

  static const dateStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const userInfoStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const viewProfileStyle = TextStyle(
    height: 1.3,
    color: Colors.white,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonStyle = TextStyle(
    height: 1.3,
    color: CustomColors.blue,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const extendTimeButtonStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const guideStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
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

  static const messageTextFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: CustomColors.gold, width: 1.0));

  static const countdownStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 16,
      color: Colors.white,
      fontWeight: FontWeight.w400);

  Widget get stoneShopButton {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        icon: Image.asset(
          'assets/images/stone_shop.png',
          width: 24,
          height: 24,
        ),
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
  }

  Widget get reportButton {
    return IconButton(
      color: Colors.white,
      icon: Image.asset(
        'assets/images/chat_report.png',
        fit: BoxFit.fitWidth,
        width: 28,
      ),
      onPressed: _onTapReport,
    );
  }

  Widget sendButton({required bool isActive}) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, right: 10),
      child: SizedBox(
        width: 32,
        height: 32,
        child: CircleAvatar(
          backgroundColor:
              CustomColors.purple.withOpacity(isActive ? 1.0 : 0.5),
          child: const Padding(
            padding: EdgeInsets.only(right: 2),
            child: Icon(CupertinoIcons.paperplane_fill,
                color: Colors.white, size: 17),
          ),
        ),
      ),
    );
  }

  Widget dateDivider(DateTime date) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(
          height: 20,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.5),
            borderRadius: const BorderRadius.all(
              Radius.circular(10.0),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(Utilities.chatDividerFormatter.format(date),
                textAlign: TextAlign.center, style: dateStyle),
          ),
        ),
      ),
    );
  }

  Widget get profileHidden {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
                width: titleAvatarSize,
                height: titleAvatarSize,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: titleAvatarSize / 2,
                      backgroundColor: Colors.black.withOpacity(0.7),
                      child: ClipOval(
                        child: ImageFiltered(
                          imageFilter:
                              ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                          child: CachedNetworkImage(
                              imageUrl: widget.partner.profileImageList
                                      .firstWhereOrNull(
                                          (image) => image.represent)
                                      ?.imageUrl ??
                                  '',
                              fit: BoxFit.cover,
                              width: titleAvatarSize,
                              height: titleAvatarSize,
                              errorWidget: (_, __, ___) {
                                return const Icon(
                                  CupertinoIcons.question,
                                  size: titleAvatarSize / 2,
                                  color: Colors.grey,
                                );
                              },
                              progressIndicatorBuilder: (_, __, ___) {
                                return SharedWidgets.profilePlaceholder();
                              }),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: CircleAvatar(
                        backgroundImage: ExactAssetImage(
                            widget.partner.gender == 'male'
                                ? 'assets/images/anonymous_male.png'
                                : 'assets/images/anonymous_female.png'),
                      ),
                    ),
                  ],
                )),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.randomName,
                  style: userInfoStyle,
                ),
                Text(
                  Utilities.implicitAgeFromBirthdate(widget.partner.birthDate),
                  style: userInfoStyle,
                ),
              ],
            )
          ],
        ),
      ),
      onTap: () => _showSnackBar(Strings.profileHidden),
    );
  }

  Widget get profileOpen {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTapProfile,
      child: SizedBox(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Colors.black.withOpacity(0.7),
              child: ClipOval(
                child: CachedNetworkImage(
                    imageUrl: widget.partner.profileImageList
                            .firstWhereOrNull((image) => image.represent)
                            ?.imageUrl ??
                        '',
                    fit: BoxFit.cover,
                    width: titleAvatarSize,
                    height: titleAvatarSize,
                    errorWidget: (_, __, ___) {
                      return const Icon(CupertinoIcons.question,
                          size: 25, color: Colors.grey);
                    },
                    progressIndicatorBuilder: (_, __, ___) {
                      return SharedWidgets.profilePlaceholder();
                    }),
              ),
            ),
            const SizedBox(width: 5),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.partner.nickname ?? '',
                      style: userInfoStyle,
                    ),
                    Text(
                      ' • ${Utilities.ageFromBirthdate(widget.partner.birthDate)}',
                      style: userInfoStyle,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Container(
                    height: 18,
                    decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                        color: CustomColors.purple),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7),
                      child: Center(
                        child:
                            Text(Strings.viewProfile, style: viewProfileStyle),
                      ),
                    ))
              ],
            )
          ],
        ),
      ),
    );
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
                    maxLength: maxMessageLength,
                    buildCounter: (_,
                            {required int currentLength,
                            maxLength,
                            required isFocused}) =>
                        Container(
                            height: 13,
                            alignment: Alignment.bottomRight,
                            child: Text('$currentLength/$maxMessageLength',
                                style: currentLength < maxMessageLength
                                    ? counterTextStylePlain
                                    : counterTextStyleWarning)),
                  );
                })),
      ],
    );
  }

  Widget headerButton(
      {required HeaderButtonType type, ChatStates? acceptType}) {
    String title = '';

    if (type == HeaderButtonType.profileOpen) {
      title = Strings.profileOpenTitle;
    } else if (type == HeaderButtonType.openChatHigh ||
        type == HeaderButtonType.openChatLow) {
      title = Strings.openChatTitle;
    } else if (type == HeaderButtonType.accept) {
      title = Strings.acceptShort;
    } else if (type == HeaderButtonType.deny) {
      title = Strings.reject;
    }

    return SizedBox(
      width: _buttonWidth,
      height: _buttonHeight,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor: Colors.white,
        ),
        child: Text(
          title,
          style: buttonStyle,
          textAlign: TextAlign.center,
        ),
        onPressed: () {
          if (type == HeaderButtonType.profileOpen) {
            SharedWidgets.showStoneModalBottomSheet(
              type: ChargingType.ranchatProfileOpen,
              hasEnoughStone: IapService.to.availableStone.value >=
                  RemoteConfigService.to.remoteConfig
                      .getInt(Constants.stoneRanchatProfileOpenKey),
              cost: RemoteConfigService.to.remoteConfig
                  .getInt(Constants.stoneRanchatProfileOpenKey),
              onStoneUse: () => _controller.requestProfileExchange(
                  channelId: widget.channel.id!),
              context: context,
            );
          } else if (type == HeaderButtonType.openChatHigh) {
            SharedWidgets.showStoneModalBottomSheet(
              type: ChargingType.ranchatOpenChatHigh,
              hasEnoughStone: IapService.to.availableStone.value >=
                  RemoteConfigService.to.remoteConfig
                      .getInt(Constants.stoneOpenChatHighKey),
              cost: RemoteConfigService.to.remoteConfig
                  .getInt(Constants.stoneOpenChatHighKey),
              onStoneUse: () =>
                  _controller.requestOpenChat(channelId: widget.channel.id!),
              originalCost: RemoteConfigService.to.remoteConfig
                  .getInt(Constants.stoneOpenChatHighOriginalKey),
              context: context,
            );
          } else if (type == HeaderButtonType.openChatLow) {
            SharedWidgets.showStoneModalBottomSheet(
              type: ChargingType.ranchatOpenChatLow,
              hasEnoughStone: IapService.to.availableStone.value >=
                  RemoteConfigService.to.remoteConfig
                      .getInt(Constants.stoneOpenChatLowKey),
              cost: RemoteConfigService.to.remoteConfig
                  .getInt(Constants.stoneOpenChatLowKey),
              onStoneUse: () =>
                  _controller.requestOpenChat(channelId: widget.channel.id!),
              originalCost: RemoteConfigService.to.remoteConfig
                  .getInt(Constants.stoneOpenChatLowOriginalKey),
              context: context,
            );
          } else if (type == HeaderButtonType.accept) {
            if (acceptType == null) return;
            if (acceptType == ChatStates.PROFILE_OPEN_RECEIVED) {
              _controller.replyToProfileExchangeRequest(
                  channelId: widget.channel.id!, accept: true);
            } else if (acceptType == ChatStates.OPEN_CHAT_RECEIVED) {
              _controller.replyToOpenChatRequest(
                  channelId: widget.channel.id!, accept: true);
            }
          } else if (type == HeaderButtonType.deny) {
            if (acceptType == null) return;
            if (acceptType == ChatStates.PROFILE_OPEN_RECEIVED) {
              _controller.replyToProfileExchangeRequest(
                  channelId: widget.channel.id!, accept: false);
            } else if (acceptType == ChatStates.OPEN_CHAT_RECEIVED) {
              _controller.replyToOpenChatRequest(
                  channelId: widget.channel.id!, accept: false);
            }
          }
        },
      ),
    );
  }

  Widget get standbyHeader {
    return Container(
      width: double.infinity,
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: headerSidePadding, vertical: headerVerticalPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            headerButton(type: HeaderButtonType.profileOpen),
            const SizedBox(width: 20),
            headerButton(type: HeaderButtonType.openChatHigh),
          ],
        ),
      ),
    );
  }

  Widget get profileOpenSentHeader {
    return Container(
      width: double.infinity,
      height: 56,
      color: CustomColors.blue,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: headerSidePadding),
        child: Center(
          child: Text(
            Strings.profileOpenRequestSent,
            style: guideStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget get profileOpenReceivedHeader {
    return Container(
      width: double.infinity,
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: headerSidePadding, vertical: headerVerticalPadding),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                headerButton(
                    type: HeaderButtonType.accept,
                    acceptType: ChatStates.PROFILE_OPEN_RECEIVED),
                const SizedBox(width: 20),
                headerButton(
                    type: HeaderButtonType.deny,
                    acceptType: ChatStates.PROFILE_OPEN_RECEIVED),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                Strings.profileOpenReceivedGuide,
                style: guideStyle,
                textAlign: TextAlign.center,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget get openChatSentHeader {
    return Container(
      width: double.infinity,
      height: 56,
      color: CustomColors.blue,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: headerSidePadding),
        child: Center(
          child: Text(
            Strings.chatOpenRequestSent,
            style: guideStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget get openChatReceivedHeader {
    return Container(
      width: double.infinity,
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: headerSidePadding, vertical: headerVerticalPadding),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                headerButton(
                    type: HeaderButtonType.accept,
                    acceptType: ChatStates.OPEN_CHAT_RECEIVED),
                const SizedBox(width: 20),
                headerButton(
                    type: HeaderButtonType.deny,
                    acceptType: ChatStates.OPEN_CHAT_RECEIVED),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                Strings.openChatReceivedGuide,
                style: guideStyle,
                textAlign: TextAlign.center,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget get profileOpenAcceptedHeader {
    return Container(
      width: double.infinity,
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: headerSidePadding, vertical: headerVerticalPadding),
        child: headerButton(type: HeaderButtonType.openChatLow),
      ),
    );
  }

  // Has profile open button
  Widget get openChatAcceptedHeader {
    return Container(
      width: double.infinity,
      height: 56,
      color: CustomColors.blue,
      child: const Padding(
        padding: EdgeInsets.symmetric(
            horizontal: headerSidePadding, vertical: headerVerticalPadding),
        child: Text(
          Strings.openChatAcceptedGuide,
          style: guideStyle,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget get timerHeader {
    return GetBuilder<ChatService>(
        init: ChatService.to,
        builder: (chatService) {
          return chatService.expireAt == null
              ? Container()
              : Container(
                  width: double.infinity,
                  height: 50,
                  color: CustomColors.blue,
                  child: GetBuilder<RandomChatPageController>(
                      init: _controller,
                      builder: (controller) {
                        return controller.expired
                            ? const Center(
                                child: Text(
                                  Strings.timeExpired,
                                  style: countdownStyle,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CountdownTimer(
                                    endTime: chatService.expireAt,
                                    onEnd: () {
                                      controller.expired = true;
                                      controller.update();
                                    },
                                    widgetBuilder:
                                        (_, CurrentRemainingTime? time) {
                                      if (time == null) return const Text('');
                                      final hours = time.hours == null
                                          ? ''
                                          : '${time.hours}';
                                      final min =
                                          time.min == null ? '' : '${time.min}';
                                      final sec = time.sec == null
                                          ? '0'
                                          : '${time.sec}';
                                      return Text(
                                        hours.isEmpty
                                            ? min.isEmpty
                                                ? '${Strings.timeLeft} : ${sec}s'
                                                : '${Strings.timeLeft} : ${min}m ${sec}s'
                                            : '${Strings.timeLeft} : ${hours}h ${min}m ${sec}s',
                                        style: countdownStyle,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 15),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxHeight: 32),
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        shape: const RoundedRectangleBorder(
                                          side: BorderSide(
                                              color: Colors.white, width: 1.5),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(22),
                                          ),
                                        ),
                                        backgroundColor: Colors.transparent,
                                        textStyle: buttonStyle,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: Text(
                                          '${RemoteConfigService.to.remoteConfig.getInt(Constants.timeExtensionUnitKey)}${Strings.extendTimeSuffix}',
                                          style: extendTimeButtonStyle,
                                        ),
                                      ),
                                      onPressed: () {
                                        if (controller.expired) {
                                          SharedWidgets.showSnackBar(
                                            Strings.wait,
                                            Strings.timeExtensionNotAllowed,
                                          );
                                          return;
                                        }
                                        SharedWidgets.showStoneModalBottomSheet(
                                          type: ChargingType.ranchatExtendTime,
                                          hasEnoughStone: IapService
                                                  .to.availableStone.value >=
                                              RemoteConfigService
                                                  .to.remoteConfig
                                                  .getInt(Constants
                                                      .stoneRanchatExpressMatchKey),
                                          cost: RemoteConfigService
                                              .to.remoteConfig
                                              .getInt(Constants
                                                  .stoneRanchatExtendTimeKey),
                                          onStoneUse: () =>
                                              controller.extendTime(),
                                          context: context,
                                        );
                                      },
                                    ),
                                  )
                                ],
                              );
                      }),
                );
        });
  }

  Widget header(
      {required String profileOpenState, required String chatOpenState}) {
    if (profileOpenState == ChatStates.PROFILE_OPEN_SENT.name) {
      return profileOpenSentHeader;
    } else if (chatOpenState == ChatStates.OPEN_CHAT_SENT.name) {
      return openChatSentHeader;
    } else if (profileOpenState == ChatStates.PROFILE_OPEN_RECEIVED.name) {
      return profileOpenReceivedHeader;
    } else if (chatOpenState == ChatStates.OPEN_CHAT_RECEIVED.name) {
      return openChatReceivedHeader;
    } else if (chatOpenState == ChatStates.OPEN_CHAT_ACCEPTED.name) {
      return openChatAcceptedHeader;
    } else if (profileOpenState == ChatStates.PROFILE_OPEN_ACCEPTED.name) {
      return profileOpenAcceptedHeader;
    }
    return standbyHeader;
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.put(RandomChatPageController(), tag: widget.channel.id);
    _controller.onEnterChannel();

    ChatService.to.noShow.listen((_) {
      _showNoShowPopup();
      EventService.to.logEvent(type: EventLogType.ranchat_no_show);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _subscription?.cancel();
    Get.delete<RandomChatPageController>(tag: widget.channel.id);
    ChatService.to.noShow.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (Platform.isIOS) {
          return true;
        } else {
          _showExitPopup();
          return false;
        }
      },
      child: FocusDetector(
        onFocusGained: () {
          ChatService.to.fetchChatState();
        },
        child: GestureDetector(
          onTap: () => _focusNode.unfocus(),
          child: GetBuilder<ChatService>(
              init: ChatService.to,
              builder: (controller) {
                return Scaffold(
                  backgroundColor: CustomColors.blue,
                  appBar: AppBar(
                    elevation: 0.0,
                    centerTitle: true,
                    leading: IconButton(
                      color: Colors.white,
                      icon: Image.asset(
                        'assets/images/back.png',
                        fit: BoxFit.fitHeight,
                        height: 17,
                      ),
                      onPressed: _showExitPopup,
                    ),
                    actions: [reportButton, stoneShopButton],
                    title: controller.chatState?.profileOpenState ==
                                ChatStates.PROFILE_OPEN_ACCEPTED.name ||
                            controller.chatState?.chatOpenState ==
                                ChatStates.OPEN_CHAT_ACCEPTED.name
                        ? profileOpen
                        : profileHidden,
                  ),
                  body: Column(
                    children: [
                      header(
                        profileOpenState:
                            controller.chatState?.profileOpenState ?? '',
                        chatOpenState:
                            controller.chatState?.chatOpenState ?? '',
                      ),
                      timerHeader,
                      Expanded(
                        child: Screenshot(
                          controller: _screenshotController,
                          child: StreamMessageListView(
                            dateDividerBuilder: (date) => dateDivider(date),
                            messageBuilder: (context, details, messageList,
                                defaultMessageWidget) {
                              return defaultMessageWidget.copyWith(
                                  showUsername: false,
                                  showFlagButton: false,
                                  showSendingIndicator: false,
                                  userAvatarBuilder: (context, user) {
                                    if (int.parse(user.id) !=
                                        widget.partner.id) {
                                      return const CircleAvatar(
                                          backgroundImage: ExactAssetImage(
                                              'assets/images/app_icon_256.png'));
                                    }

                                    if (controller
                                            .chatState?.profileOpenState !=
                                        ChatStates.PROFILE_OPEN_ACCEPTED.name) {
                                      return GestureDetector(
                                        child: SizedBox(
                                            width: messageAvatarSize,
                                            height: messageAvatarSize,
                                            child: CircleAvatar(
                                              backgroundImage: ExactAssetImage(widget
                                                          .partner.gender ==
                                                      'male'
                                                  ? 'assets/images/anonymous_male.png'
                                                  : 'assets/images/anonymous_female.png'),
                                            )),
                                        onTap: () => _showSnackBar(
                                            Strings.profileHidden),
                                      );
                                    }

                                    return SizedBox(
                                        width: messageAvatarSize,
                                        height: messageAvatarSize,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: _onTapProfile,
                                          child: CircleAvatar(
                                            radius: messageAvatarSize / 2,
                                            backgroundColor:
                                                Colors.black.withOpacity(0.7),
                                            child: ClipOval(
                                              child: CachedNetworkImage(
                                                  imageUrl: widget.partner
                                                          .profileImageList
                                                          .firstWhereOrNull(
                                                              (image) => image
                                                                  .represent)
                                                          ?.imageUrl ??
                                                      '',
                                                  fit: BoxFit.cover,
                                                  width: messageAvatarSize,
                                                  height: messageAvatarSize,
                                                  errorWidget: (_, __, ___) {
                                                    return const Icon(
                                                        CupertinoIcons.question,
                                                        size: 25,
                                                        color: Colors.grey);
                                                  },
                                                  progressIndicatorBuilder:
                                                      (_, __, ___) {
                                                    return SharedWidgets
                                                        .profilePlaceholder();
                                                  }),
                                            ),
                                          ),
                                        ));
                                  });
                            },
                          ),
                        ),
                      ),
                      GetBuilder<RandomChatPageController>(
                          init: _controller,
                          builder: (controller) {
                            return controller.expired
                                ? Container()
                                : StreamMessageInput(
                                    focusNode: _focusNode,
                                    idleSendButton: sendButton(isActive: false),
                                    activeSendButton:
                                        sendButton(isActive: true),
                                    disableAttachments: true,
                                    showCommandsButton: true,
                                    enableMentionsOverlay: false,
                                  );
                          }),
                    ],
                  ),
                );
              }),
        ),
      ),
    );
  }

  void _onTapReport() async {
    _screenshotController.capture().then((Uint8List? image) {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => ReportChatPage(
            type: ChatType.random,
            screenshotData: image,
            reporteeId: widget.partner.id!,
          ),
        ),
      );
    }).catchError((onError) {
      // pdebugPrintrint('Screenshot Error : ${onError.toString()}');
    });
  }

  void _showSnackBar(String title) {
    final snackBar = SnackBar(
      content: Text(
        title,
        textAlign: TextAlign.center,
      ),
      elevation: 5,
      behavior: SnackBarBehavior.fixed,
      duration: const Duration(milliseconds: 1500),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _showExitPopup() {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.exit,
        color: CustomColors.warning,
        onPressed: () async {
          ChatService.to.finishRandomChat();
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
      ),
      SharedWidgets.closePopupButton(
        context: context,
        title: Strings.cancel,
      ),
    ];

    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.exitChat, buttons: buttons);
  }

  void _showNoShowPopup() {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.confirm,
        color: CustomColors.blue,
        onPressed: () async {
          ChatService.to.finishRandomChat();
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.noShow,
        buttons: buttons,
        barrierDismissible: false);
  }

  void _onTapProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => MyPage(
              user: widget.partner,
              comingFrom: ComingFrom.others,
              hideContents: false)),
    );
  }
}
