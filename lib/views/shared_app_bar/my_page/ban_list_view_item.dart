import 'package:flint/controllers/settings_controller.dart';
import 'package:flint/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/report_controller.dart';
import '../../../models/data_model.dart';
import '../../../strings.dart';
import '../../../theme/colors.dart';
import '../../shared_widgets.dart';

class BanListViewItem extends StatefulWidget {
  final int index;
  final SettingsController controller;

  const BanListViewItem(
      {Key? key, required this.index, required this.controller})
      : super(key: key);

  @override
  State<BanListViewItem> createState() => _BanListViewItemState();
}

class _BanListViewItemState extends State<BanListViewItem> {
  static const double cellHeight = 65;
  late final FlintUser _user;
  late final String _imageUrl;

  static const nicknameStyle = TextStyle(
    height: 1.2,
    color: Colors.black,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonTextStyle = TextStyle(
      height: 1.2,
      fontSize: 13,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  @override
  void initState() {
    super.initState();
    _user = widget.controller.bannedUsers[widget.index]['user'];
    _imageUrl = _user.profileImageList
            .firstWhereOrNull((image) => image.represent)
            ?.imageUrl ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    final isBanned = widget.controller.bannedUsers[widget.index]['isBanned'];

    return SizedBox(
      height: cellHeight,
      child: Padding(
        padding: const EdgeInsets.only(right: 7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                SharedWidgets.avatarProfileImage(
                  user: _user,
                  size: 45,
                ),
                const SizedBox(width: 10),
                Text(
                  _user.nickname ?? '',
                  style: nicknameStyle,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _onTapButton,
                  style: ElevatedButton.styleFrom(elevation: 0),
                  child: Text(isBanned ? Strings.cancelBan : Strings.ban,
                      style: TextStyle(
                          height: 1.2,
                          fontSize: 13,
                          color: isBanned
                              ? CustomColors.blue
                              : CustomColors.warning,
                          fontFamily: 'NotoSansKR',
                          fontWeight: FontWeight.w400)),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Container(
                height: 1,
                color: isBanned ? CustomColors.blue : CustomColors.warning)
          ],
        ),
      ),
    );
  }

  void _onTapButton() async {
    if (widget.controller.bannedUsers[widget.index]['isBanned']) {
      // Cancel ban
      ChatService.to.banChatMember(userId: _user.id!, isUnban: true);
      await ReportController.to.banUser(userId: _user.id!);
      widget.controller.fetchBanStatus(userId: _user.id!, index: widget.index);
    } else {
      final actions = [
        ListTile(
          title: const Center(
            child: Text(
              Strings.confirmBan,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () async {
            Navigator.pop(context);
            ChatService.to.banChatMember(userId: _user.id!);
            await ReportController.to.banUser(userId: _user.id!);
            widget.controller
                .fetchBanStatus(userId: _user.id!, index: widget.index);
          },
        ),
      ];

      SharedWidgets.showModalBottomActionSheet(
          title: Strings.banTitle, actions: actions, context: context);
    }
  }
}
