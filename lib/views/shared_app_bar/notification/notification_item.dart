import 'package:flint/controllers/notification_page_controller.dart';
import 'package:flutter/material.dart';
import '../../../models/data_model.dart';
import '../../../strings.dart';
import '../../../utilities.dart';
import '../../shared_widgets.dart';
import '../../../theme/colors.dart';
import 'package:flint/constants.dart' as Constants;


enum SectionHeaderType {
  today,
  thisWeek,
  thisMonth,
  olderMonth
}

class NotificationItem extends StatelessWidget {
  static const double cellHeight = 70;
  final int index;
  final Noti notification;

  const NotificationItem({
    Key? key,
    required this.index,
    required this.notification,
  }) : super(key: key);


  static const sectionHeaderStyle = TextStyle(
    color: CustomColors.grey,
    fontSize: 18,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const nicknameStyle = TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const timeStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const titleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget sectionHeader({required String type, int? milliseconds}) {
    String title;
    if (type == SectionHeaderType.today.name) {
      title = Strings.sectionTitleToday;
    } else if (type == SectionHeaderType.thisWeek.name) {
      title = Strings.sectionTitleThisWeek;
    } else if (type == SectionHeaderType.thisMonth.name) {
      title = Strings.sectionTitleThisMonth;
    } else if (type == SectionHeaderType.olderMonth.name) {
      title = Strings.sectionTitleOlderMonth;
    } else {
      title = '';
    }

    return SizedBox(
      height: 45,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: sectionHeaderStyle,
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider(color: CustomColors.grey))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nickname = notification.anonymous
        ? notification.randomName ?? Constants.asterisks
        : notification.sender?.nickname ?? 'Unknown';

    int postId = -1;
    final String? postIdString = notification.data?['postId'];
    if (postIdString != null) postId = int.parse(postIdString);

    return Column(
      children: [
        if (notification.hasHeader ?? false)
          sectionHeader(type: notification.headerType!, milliseconds: notification.createdAt),
        SizedBox(
          height: cellHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              notification.anonymous
                  ? SharedWidgets.anonymousAvatarProfileImage(
                      context: context,
                      user: notification.sender,
                      size: 45,
                      randomName: nickname,
                      postId: postId)
                  : SharedWidgets.avatarProfileImage(
                      user: notification.sender,
                      size: 45,
                    ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          nickname,
                          style: nicknameStyle,
                          textAlign: TextAlign.start,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          notification.showElapsedTime ?? false
                              ? Utilities.timeStampFromMilliseconds(notification.createdAt)
                              : Utilities.dateFormatSingleLine.format(DateTime.fromMillisecondsSinceEpoch(notification.createdAt)),
                          style: timeStyle,
                        ),
                      ],
                    ),
                    Text(
                      notification.title ?? '',
                      style: titleStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: CustomColors.lightGrey,
                  size: 18,
                ),
                onPressed: () async {
                  SharedWidgets.showBottomSnackBar(title: Strings.notificationDeleted, context: context);
                  NotificationPageController.to.deleteNotification(index: index);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
