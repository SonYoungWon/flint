import 'dart:io';

import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/chat_page_controller.dart';
import 'package:flint/controllers/message_list_page_controller.dart';
import 'package:flint/controllers/route_controller.dart';
import 'package:flint/models/data_model.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/chat/matching_list_item.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
// External packages
import 'package:get/get.dart';

import '../../controllers/report_controller.dart';
// Controllers
import '../../services/chat_service.dart';
import '../../services/iap_service.dart';
import '../../services/remote_config_service.dart';
import '../../strings.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({Key? key}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  static const _animationDuration = Duration(milliseconds: 300);
  static const double sidePadding = 20;
  static const double matchingListHeight = 120;
  final _chatPageController = ChatPageController.to;

  final _messageListController = Get.put(MessageListPageController());
  final _messageListControllerTo = MessageListPageController.to;

  bool chatConnected = false;

  static const nicknameStyle = TextStyle(
    height: 1.25,
    color: Colors.black87,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const noMatchTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 23,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const howToMatchStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const askNowStyle = TextStyle(
    height: 1.1,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  Widget get profileTabSubtitle {
    return const Text(Strings.profileTabSubtitle,
        style: SharedWidgets.sectionSubtitleStyle);
  }

  Widget get matchList {
    return GetBuilder<ChatPageController>(
        init: _chatPageController,
        global: false,
        builder: (controller) {
          return SizedBox(
              width: double.infinity,
              height: matchingListHeight,
              child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.matchingList.length,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemBuilder: (context, index) {
                    final user = controller.matchingList[index].user!;
                    final imageUrl = user.profileImageList
                            .firstWhereOrNull((image) => image.represent)
                            ?.imageUrl ??
                        '';
                    return MatchingListItem(
                      key: ValueKey(user.id),
                      index: index,
                      user: user,
                      imageUrl: imageUrl,
                      onTapListener: (index) => _onTapMatchingItem(index, user),
                    );
                  }));
        });
  }

  Widget get matchListContainer {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              Strings.chatTitle,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontFamily: 'NotoSansKR',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 10),
          matchList,
          const SizedBox(height: 7),
        ],
      ),
    );
  }

  Widget get noMatchContainer {
    return Container(
      width: double.infinity,
      height: Platform.isIOS ? 169 : 172,
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(Strings.noMatchTitle, style: noMatchTitleStyle),
            const SizedBox(height: 7),
            const Text(Strings.howToMatch, style: howToMatchStyle),
            const SizedBox(height: 15),
            SizedBox(
              width: 150,
              height: 35,
              child: TextButton(
                style: TextButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(5))),
                  foregroundColor: CustomColors.blue,
                  backgroundColor: Colors.white,
                  textStyle: askNowStyle,
                ),
                child: const Text(Strings.askNow),
                onPressed: () => RouteController.to.onTapNewQuestion(),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget get matchStatContainer {
    return GetBuilder<ChatPageController>(
        init: _chatPageController,
        global: false,
        builder: (controller) {
          return Container(
            color: CustomColors.blue,
            child: AnimatedSwitcher(
                duration: _animationDuration,
                child: controller.matchingList.isEmpty
                    ? noMatchContainer
                    : matchListContainer),
          );
        });
  }

  Widget get sectionTitle {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Image.asset(
                  'assets/images/message.png',
                  height: 23,
                  width: 23,
                ),
              ),
              const SizedBox(width: 7),
              const Text(Strings.chatTabTitle,
                  style: SharedWidgets.sectionTitleStyle)
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: sidePadding),
          child: Text(Strings.chatTabSubtitle,
              style: SharedWidgets.sectionSubtitleStyle),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget get channelList {
    return Expanded(child: Obx(() {
      if (_messageListControllerTo.noteList.value.content == null ||
          _messageListControllerTo.noteList.value.content!.isEmpty) {
        return SharedWidgets.emptyContentPlaceholder(
          title: Strings.noChannelsTitle,
        );
      }
      return ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _messageListControllerTo.noteList.value.content!.length,
        itemBuilder: (context, index) {
          final note = _messageListControllerTo.noteList.value.content![index];
          return Column(
            children: [
              singleChannel(context, note),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(height: 0),
              ),
            ],
          );
        },
      );
    }));
  }

  Widget singleChannel(BuildContext context, UserNoteListContent note) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(
            note.opposite?.profileImageList[0].imageUrl ??
                ''), // Assuming profileImageUrl is a field in UserNoteContent
      ),
      title: Row(
        children: [
          Expanded(child: Text('${note.opposite?.nickname}')),
          SizedBox(
              child: Text(
            ' ${Utilities.timeStampFromMillisecondsKor(note.lastMessageSent ?? 0)}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          )),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(note.lastMessage ?? '내용없음',
                overflow: TextOverflow.ellipsis, maxLines: 2),
          ),
          const SizedBox(width: 10),
          // 중간에 양쪽의 위젯을 양쪽으로 분배
          if (note.unreadCount != 0)
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: CustomColors.blue,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                '${note.unreadCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () {
        _openChat(note.opposite!.id ?? 0, note.opposite!.id ?? 0,
            note.opposite!.profileImageList[0].imageUrl ?? '');
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _chatPageController.fetchMatchingList();
    _messageListControllerTo.fetchUserMessageAllList();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        _chatPageController.fetchMatchingList();
        _messageListControllerTo.fetchUserMessageAllList();
      },
      child: Scaffold(
        backgroundColor: CustomColors.blue,
        appBar: SharedWidgets.appBar(context),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              matchStatContainer,
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      sectionTitle,
                      channelList,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTapMatchingItem(int index, FlintUser user) async {
    final actions = [
      ListTile(
        title: const Center(
          child: Text(
            Strings.startChat,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          Navigator.pop(context);

          ChatService.to.enterChannel(
              partnerId: user.id!,
              partnerImage: user.profileImageList[0].imageUrl ?? '',
              matchingIndex: index);
          // _chatPageController.deleteMatchingItem(index);
        },
      ),
      ListTile(
        title: const Center(
          child: Text(
            Strings.viewProfile,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          SharedWidgets.onTapProfileImage(user: user);
        },
      ),
      ListTile(
        title: const Center(
          child: Text(
            Strings.deleteLong,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          _chatPageController.deleteMatchingItem(index);
        },
      ),
    ];

    SharedWidgets.showModalBottomActionSheet(
        title: Strings.chatTitle, actions: actions, context: context);
  }

  void _openChat(int index, int partnerId, String partnerImage) async {
    IapService.to.checkAvailableStone();
    ChatService.to
        .enterChannel(partnerId: partnerId, partnerImage: partnerImage);
    // _chatPageController.deleteMatchingItem(index);
  }

  void _showOpenChatStonePopup({required int index, required int userId}) {
    SharedWidgets.showStoneModalBottomSheet(
      type: ChargingType.chat,
      hasEnoughStone: IapService.to.availableStone.value >=
          RemoteConfigService.to.remoteConfig.getInt(Constants.openChatKey),
      cost: RemoteConfigService.to.remoteConfig.getInt(Constants.openChatKey),
      onStoneUse: _openChat,
      context: context,
      index: index,
      userId: userId,
    );
  }

  void _onTapLeaveChannel(int partnerId) async {
    final actions = [
      ListTile(
        title: const Center(
          child: Text(
            Strings.leave,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
        },
      ),
    ];

    SharedWidgets.showModalBottomActionSheet(
        title: Strings.deleteChatTitle, actions: actions, context: context);
  }

  void _onTapReport(int partnerId) {
    final buttons = [
      SharedWidgets.popupButton(
          title: Strings.confirmReport,
          color: CustomColors.warning,
          onPressed: () async {
            final success = await ReportController.to
                .report(type: ReportType.user, id: partnerId);
            if (success) Navigator.pop(context);
          }),
      SharedWidgets.closePopupButton(context: context, title: Strings.cancel)
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.report, buttons: buttons);
  }
}
