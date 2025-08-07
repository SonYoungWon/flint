import 'package:flint/controllers/chat_page_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/chat/report_chat_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screenshot/screenshot.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../../services/user_info_service.dart';
import '../../strings.dart';

class ChannelPage extends StatefulWidget {
  final Channel channel;

  const ChannelPage({Key? key, required this.channel}) : super(key: key);

  @override
  State<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends State<ChannelPage> {
  static const double avatarDimension = 40;
  static const double titleAvatarSize = 38;
  final _focusNode = FocusNode();
  final _screenshotController = ScreenshotController();

  static const dateStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const userInfoStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget get sendButtonIdle {
    return Padding(
      padding: const EdgeInsets.only(left: 5, right: 10),
      child: SizedBox(
        width: 32,
        height: 32,
        child: CircleAvatar(
          backgroundColor: CustomColors.purple.withOpacity(0.5),
          child: const Padding(
            padding: EdgeInsets.only(right: 2),
            child: Icon(CupertinoIcons.paperplane_fill,
                color: Colors.white, size: 17),
          ),
        ),
      ),
    );
  }

  Widget get sendButtonActive {
    return const Padding(
      padding: EdgeInsets.only(left: 5, right: 10),
      child: SizedBox(
        width: 32,
        height: 32,
        child: CircleAvatar(
          backgroundColor: CustomColors.purple,
          child: Padding(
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

  Widget get memberLeftTitle {
    return const Text(
      Strings.memberLeft,
      style: titleStyle,
    );
  }

  Widget get profile {
    return FutureBuilder<FlintUser?>(
      future: UserInfoService.to.lookupUserInfo(
          ChatPageController.to.findPartnerId(widget.channel) ?? 0),
      builder: (BuildContext context, AsyncSnapshot<FlintUser?> snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.none:
          case ConnectionState.active:
          case ConnectionState.waiting:
            return Container();
          case ConnectionState.done:
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error.toString()}');
            }
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SharedWidgets.avatarProfileImage(
                      user: snapshot.data,
                      size: titleAvatarSize,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      snapshot.data?.nickname ?? '',
                      style: userInfoStyle,
                    ),
                  ],
                ),
              ),
              onTap: () {
                if (snapshot.data == null) return;
                SharedWidgets.onTapProfileImage(user: snapshot.data!);
              },
            );
        }
      },
    );
  }

  Widget get reportButton {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        color: Colors.white,
        icon: Image.asset(
          'assets/images/chat_report.png',
          fit: BoxFit.fitWidth,
          width: 28,
        ),
        onPressed: _onTapReport,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _focusNode.unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          centerTitle: true,
          leading: SharedWidgets.backButton(),
          actions: [reportButton],
          title: widget.channel.memberCount != null &&
                  widget.channel.memberCount! < 2
              ? memberLeftTitle
              : profile,
        ),
        body: Column(
          children: [
            Expanded(
              child: Screenshot(
                controller: _screenshotController,
                child: StreamMessageListView(
                  dateDividerBuilder: (date) => dateDivider(date),
                  messageBuilder:
                      (context, details, messageList, defaultMessageWidget) {
                    return defaultMessageWidget.copyWith(
                        showUsername: false,
                        showFlagButton: false,
                        showSendingIndicator: false,
                        onUserAvatarTap: (user) => onTapAvatar(user),
                        userAvatarBuilder: (context, user) {
                          return StreamChannelAvatar(
                            channel: widget.channel,
                            // This should be set here, not in chat_theme.
                            // Don't know why
                            constraints: const BoxConstraints(
                                minWidth: avatarDimension,
                                minHeight: avatarDimension,
                                maxHeight: avatarDimension,
                                maxWidth: avatarDimension),
                            onTap: () => ChatPageController.to
                                .onTapChannelAvatar(widget.channel),
                          );
                        });
                  },
                ),
              ),
            ),
            StreamMessageInput(
              focusNode: _focusNode,
              idleSendButton: sendButtonIdle,
              activeSendButton: sendButtonActive,
              disableAttachments: true,
              showCommandsButton: true,
              enableMentionsOverlay: false,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void onTapAvatar(User user) async {
    HapticFeedback.selectionClick();
    final userInfo =
        await UserInfoService.to.lookupUserInfo(int.parse(user.id));
    if (userInfo != null) {
      SharedWidgets.onTapProfileImage(user: userInfo);
    }
  }

  void _onTapReport() async {
    final reporteeId = ChatPageController.to.findPartnerId(widget.channel);
    if (reporteeId == null) return;

    _screenshotController.capture().then((Uint8List? image) {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => ReportChatPage(
            type: ChatType.plain,
            screenshotData: image,
            reporteeId: reporteeId,
          ),
        ),
      );
    }).catchError((onError) {
      debugPrint('Screenshot Error : ${onError.toString()}');
    });
  }
}
