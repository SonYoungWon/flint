import 'dart:io';

import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/chat_page_controller.dart';
import 'package:flint/controllers/route_controller.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/chat/matching_list_item.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
// External packages
import 'package:get/get.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import '../../controllers/report_controller.dart';
// Controllers
import '../../services/chat_service.dart';
import '../../services/iap_service.dart';
import '../../services/remote_config_service.dart';
import '../../services/user_info_service.dart';
import '../../strings.dart';
import '../widgets/cert_mark.dart';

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

  final typeFilter = Filter.equal('type', 'messaging');
  final memberCountFilter = Filter.lessOrEqual('member_count', 2);
  late final memberFilter = Filter.in_(
    'members',
    [
      StreamChat.of(context).currentUser?.id ??
          UserInfoService.to.user.value.id.toString()
    ],
  );

  late final _channelListController = StreamChannelListController(
      client: ChatService.to.client,
      filter: Filter.and([typeFilter, memberCountFilter, memberFilter]),
      channelStateSort: const [SortOption('last_message_at')],
      // TODO: Watching presence will cause infinite loading indicator
      // presence just works even though it's set to false!!
      presence: false);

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
                      onTapListener: _onTapMatchingItem,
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

  Widget singleChannel(BuildContext context, List<Channel> channels, int index,
      StreamChannelListTile defaultTile) {
    final channel = channels[index];
    final partnerId = _chatPageController.findPartnerId(channel) ?? 0;

    // Not to show random chat room here. Filter not work!
    if (channel.memberCount == 3) return Container();

    return GetBuilder<ChatPageController>(
        init: _chatPageController,
        global: false,
        builder: (controller) {
          return AnimatedOpacity(
            duration: _animationDuration,
            opacity: controller.focusedChannelId == null ||
                    controller.focusedChannelId == channel.id
                ? 1.0
                : 0.3,
            child: Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: StreamChannelListTile(
                channel: channel,
                leading: StreamChannelAvatar(
                  channel: channel,
                  onTap: () => _chatPageController.onTapChannelAvatar(channel),
                ),
                title: channel.memberCount != null && channel.memberCount! < 2
                    ? const Text(
                        Strings.memberLeft,
                        style: nicknameStyle,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          StreamChannelName(
                              channel: channel, textStyle: nicknameStyle),
                          const SizedBox(width: 10),
                          CertMarkReactive(userId: partnerId)
                        ],
                      ),
                onTap: () {
                  ChatService.to
                      .enterChannel(partnerId: partnerId, partnerImage: '');
                },
                onLongPress: () async {
                  controller.focusedChannelId = channel.id;
                  controller.update();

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
                        _onTapLeaveChannel(channel);
                      },
                    ),
                    ListTile(
                      title: const Center(
                        child: Text(
                          Strings.reportLong,
                          style: SharedWidgets.modalBottomSheetActionTitleStyle,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _onTapReport(channel);
                      },
                    ),
                  ];

                  await SharedWidgets.showModalBottomActionSheet(
                      actions: actions, context: context);
                  controller.focusedChannelId = null;
                  controller.update();
                },
              ),
            ),
          );
        });
  }

  Widget get channelList {
    return Expanded(
      child: Visibility(
        visible: chatConnected,
        child: RefreshIndicator(
            displacement: 5,
            backgroundColor: CustomColors.softPink,
            color: Colors.white,
            onRefresh: _channelListController.refresh,
            child: StreamChannelListView(
              padding: EdgeInsets.zero,
              controller: _channelListController,
              itemBuilder: singleChannel,
              emptyBuilder: (_) => SharedWidgets.emptyContentPlaceholder(
                  title: Strings.noChannelsTitle),
              separatorBuilder: (_, __, ___) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(height: 0),
                );
              },
            )),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    ChatService.to.connectChatUser().then((_) {
      setState(() => chatConnected = true);
    });
    _chatPageController.fetchMatchingList();
  }

  @override
  void dispose() {
    _channelListController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        _chatPageController.fetchMatchingList();
        ChatService.to.currentChannelId = null;
        if (Platform.isAndroid) {
          _channelListController.refresh();
        }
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

  void _onTapMatchingItem(int index) async {
    final user = _chatPageController.matchingList[index].user!;
    Channel? channel =
        await ChatService.to.findChannelByMember(user.id.toString());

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
          if (channel == null) {
            _showOpenChatStonePopup(index: index, userId: user.id!);
          } else {
            // ChatService.to
            //     .enterChannel(type: ChannelType.plain, channel: channel);
            // _chatPageController.deleteMatchingItem(index);
          }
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
        title: channel == null ? null : Strings.channelAlreadyOpen,
        actions: actions,
        context: context);
  }

  void _openChat(int index, int userId) async {
    final channel = await ChatService.to.openChat(userId);
    if (channel != null) {
      IapService.to.checkAvailableStone();
      // ChatService.to.enterChannel(type: ChannelType.plain, channel: channel);
      _chatPageController.deleteMatchingItem(index);
    }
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

  void _onTapLeaveChannel(Channel channel) async {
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
          _channelListController.leaveChannel(channel);
        },
      ),
    ];

    SharedWidgets.showModalBottomActionSheet(
        title: Strings.deleteChatTitle, actions: actions, context: context);
  }

  void _onTapReport(Channel channel) {
    final userId = _chatPageController.findPartnerId(channel);
    if (userId == null) return;

    final buttons = [
      SharedWidgets.popupButton(
          title: Strings.confirmReport,
          color: CustomColors.warning,
          onPressed: () async {
            final success = await ReportController.to
                .report(type: ReportType.user, id: userId);
            if (success) Navigator.pop(context);
          }),
      SharedWidgets.closePopupButton(context: context, title: Strings.cancel)
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.report, buttons: buttons);
  }
}
