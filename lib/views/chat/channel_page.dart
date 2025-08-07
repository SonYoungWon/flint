import 'package:flint/controllers/chat_page_controller.dart';
import 'package:flint/controllers/message_page_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/chat/report_chat_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../../services/user_info_service.dart';
import '../../strings.dart';

class ChatMessage {
  final String text;
  final bool isSentByMe;
  final DateTime timestamp;
  final String? profileImage;

  ChatMessage({
    required this.text,
    required this.isSentByMe,
    required this.timestamp,
    this.profileImage,
  });
}

class ChatMessageProp {
  final int id;
  final int createdAt;
  final int fromUser;
  final int toUser;
  final String text;
  final bool? readAt;

  ChatMessageProp({
    required this.id,
    required this.createdAt,
    required this.fromUser,
    required this.toUser,
    required this.text,
    this.readAt,
  });
}

class ChannelPage extends StatefulWidget {
  final int partnerId;
  final int myId;
  final String profileImage;
  final int? matchingIndex;

  const ChannelPage(
      {Key? key,
      required this.myId,
      required this.partnerId,
      required this.profileImage,
      this.matchingIndex})
      : super(key: key);

  @override
  State<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends State<ChannelPage> {
  final _messageController = Get.put(MessagePageController());
  final _messageControllerTo = MessagePageController.to;
  static const double avatarDimension = 40;
  static const double titleAvatarSize = 38;
  final _focusNode = FocusNode();
  final _screenshotController = ScreenshotController();

  final List<UserNoteContent> _messages = [];

  @override
  void initState() {
    super.initState();
    initMessageList();
  }

  @override
  void dispose() {
    _messageControllerTo.readNote(widget.partnerId).then((value) {});
    _focusNode.dispose();
    super.dispose();
  }

  void initMessageList() {
    _messageControllerTo.fetchUserMessageList(widget.partnerId).then((value) {
      if (value > 0) {
        if (widget.matchingIndex != null) {
          ChatPageController.to.deleteMatchingItem(widget.matchingIndex ?? 0);
        }
      }
    });
    _messageControllerTo.readNote(widget.partnerId).then((value) {});
  }

  void _handleSendMessage(String message) {
    setState(() {
      _messages.insert(
        0,
        UserNoteContent(
          id: 0,
          createdAt: DateTime.now().microsecondsSinceEpoch,
          fromUser: 24,
          toUser: widget.partnerId,
          text: message,
        ),
      );
    });
    _messageControllerTo.fetchNoteSend(message, widget.partnerId);
    if (widget.matchingIndex != null) {
      ChatPageController.to.deleteMatchingItem(widget.matchingIndex ?? 0);
    }
  }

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
      future: UserInfoService.to.lookupUserInfo(widget.partnerId ?? 0),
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
          title: profile,
        ),
        body: Column(
          children: [
            Expanded(child: Obx(() {
              if (_messageControllerTo.noteList.value.content == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return CustomChatList(
                  messages: _messageControllerTo.noteList.value.content!,
                  myId: widget.myId,
                  profileImage: widget.profileImage // 예시로 사용자 ID를 1로 설정
                  );
            })),
            ChatInputField(onSend: _handleSendMessage),
          ],
        ),
      ),
    );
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
    _screenshotController.capture().then((Uint8List? image) {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => ReportChatPage(
            type: ChatType.plain,
            screenshotData: image,
            reporteeId: widget.partnerId,
          ),
        ),
      );
    }).catchError((onError) {
      debugPrint('Screenshot Error : ${onError.toString()}');
    });
  }
}

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isSentByMe;
  final DateTime timestamp;
  final String? profileImage;

  const ChatBubble({
    Key? key,
    required this.message,
    required this.isSentByMe,
    required this.timestamp,
    this.profileImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final messageAlignment =
        isSentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor =
        isSentByMe ? Colors.blueAccent : Colors.grey.withOpacity(0.5);
    final textColor = isSentByMe ? Colors.white : Colors.black87;

    return Column(
      crossAxisAlignment: messageAlignment,
      children: [
        Row(
          mainAxisAlignment: isSentByMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start, // 내가 보낸 메시지는 오른쪽 정렬
          children: [
            isSentByMe
                ? Container()
                : Container(
                    margin: const EdgeInsets.only(left: 10),
                    child: SharedWidgets.avatarProfileImage(
                        user: FlintUser(
                          banned: false,
                          admin: false,
                          stone: 0,
                          tags: [],
                          profileImageList: [
                            ProfileImage(
                                order: 0,
                                represent: false,
                                src: profileImage ?? '')
                          ],
                        ),
                        size: 38,
                        imageUrl: profileImage),
                  ),
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isSentByMe ? 12 : 0),
                    bottomRight: Radius.circular(isSentByMe ? 0 : 12),
                    topLeft: const Radius.circular(12),
                    topRight: const Radius.circular(12),
                  ),
                ),
                child: Text(
                  message,
                  style: TextStyle(color: textColor, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 60, right: 10),
          child: Text(
            DateFormat('HH:mm').format(timestamp),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class CustomChatList extends StatelessWidget {
  final List<UserNoteContent> messages;
  final int myId;
  final String profileImage;

  const CustomChatList(
      {Key? key,
      required this.messages,
      required this.myId,
      required this.profileImage})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true, // 가장 최근 메시지를 아래에 표시
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final messageDate =
            DateTime.fromMillisecondsSinceEpoch(message.createdAt!);
        final formattedDate = DateFormat('yyyy-MM-dd').format(messageDate);

        bool showDate = true;
        try {
          if (index == 0) {
            showDate = false;
          }
          if (index > 0) {
            final previousMessageDate = DateTime.fromMillisecondsSinceEpoch(
                messages[index + 1].createdAt!);
            final previousFormattedDate =
                DateFormat('yyyy-MM-dd').format(previousMessageDate);

            if (formattedDate == previousFormattedDate) {
              showDate = false;
            }
          }
        } catch (e) {
          debugPrint('Error: $e');
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDate)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
            ChatBubble(
              message: message.text ?? '',
              isSentByMe: message.fromUser == myId,
              timestamp: messageDate,
              profileImage: profileImage,
            ),
          ],
        );
      },
    );
  }
}

class ChatInputField extends StatefulWidget {
  final Function(String) onSend;

  const ChatInputField({Key? key, required this.onSend}) : super(key: key);

  @override
  _ChatInputFieldState createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQueryData.fromView(
            WidgetsBinding.instance.platformDispatcher.views.single)
        .padding
        .bottom;
    return Padding(
      padding: EdgeInsets.only(
        left: 10,
        right: 10,
        bottom: bottomInset > 0 ? bottomInset : 5, // 하단 바 높이를 패딩에 반영
        top: 5,
      ),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: '메시지를 입력하세요...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 15), // 내부 패딩 조정
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.blueAccent),
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  widget.onSend(_controller.text);
                  _controller.clear();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
