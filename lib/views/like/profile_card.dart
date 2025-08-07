import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/controllers/like_page_controller.dart';
import 'package:flint/controllers/route_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';

import '../../models/data_model.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../../utilities.dart';
import '../community/question_page.dart';
import '../shared_widgets.dart';
import '../widgets/cert_mark.dart';
import 'like_page.dart';

class ProfileCard extends StatelessWidget {
  static final double cardWidth = (Get.width - 30) / 2;
  static final double cardHeight = (Get.width - 30) / 2 * 1.4;

  final ListViewType type;
  final FlintUser user;
  final int? index;
  final String? randomName;
  final bool? hasPermission;
  final bool? premium;
  final String? message;
  final int? postId;

  // ProfileOpenRequest acceptedAt
  final int? acceptedAt;

  // ProfileLookup createAt
  final int? createAt;

  // Find tab nearby, active, authorized
  final int? expireAt;

  /// 72 hours in milliseconds
  final int validDuration = 1000 * 60 * 60 * 24 * 7;
  final double? distance;
  final Tag? matchingTag;

  const ProfileCard({
    Key? key,
    required this.type,
    required this.user,
    this.index,
    this.randomName,
    this.hasPermission,
    this.premium,
    this.message,
    this.postId,
    this.acceptedAt,
    this.createAt,
    this.expireAt,
    this.distance,
    this.matchingTag,
  }) : super(key: key);

  static const acceptButtonStyle = TextStyle(
    height: 1.1,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const countdownStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.white,
      fontWeight: FontWeight.w400);

  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const messageStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    height: 1.1,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const distanceStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    height: 1.2,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const ageStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  Widget get topDimmer {
    return Column(
      children: [
        Expanded(
          flex: 30,
          child: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black38, Colors.transparent])),
          ),
        ),
        Expanded(flex: 70, child: Container()),
      ],
    );
  }

  Widget get bottomDimmer {
    return Column(
      children: [
        Expanded(flex: 80, child: Container()),
        Expanded(
          flex: 20,
          child: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black38, Colors.transparent])),
          ),
        ),
      ],
    );
  }

  Widget get messageDimmer {
    return Column(
      children: [
        Expanded(flex: 40, child: Container()),
        Expanded(
          flex: 60,
          child: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black26, Colors.transparent])),
          ),
        ),
      ],
    );
  }

  Widget get blurCover {
    final degree = type == ListViewType.profile ? 18.0 : 25.0;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: degree, sigmaY: degree),
      child: Container(),
    );
  }

  Widget get deleteButton {
    return Align(
      alignment: Alignment.topRight,
      child: IconButton(
        iconSize: 22,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.xmark_circle_fill),
        onPressed: () {
          if (index == null) return;
          HapticFeedback.selectionClick();
          if (type == ListViewType.likeSent) {
            LikePageController.to.deleteLikeSent(index: index!);
          } else if (type == ListViewType.likeReceived) {
            LikePageController.to.rejectLike(index: index!);
          } else if (type == ListViewType.anonymousSent ||
              type == ListViewType.anonymousReceived) {
            LikePageController.to.deleteProfileOpenRequest(
                index: index!, isSent: type == ListViewType.anonymousSent);
          } else if (type == ListViewType.profile) {
            LikePageController.to.deleteProfileLookup(index: index!);
          }
        },
      ),
    );
  }

  Widget get nickname {
    return Text(
      user.nickname ?? '',
      style: nicknameStyle,
      textAlign: TextAlign.center,
    );
  }

  Widget get age {
    return Text(
      ' · ${Utilities.ageFromBirthdate(user.birthDate)}',
      style: ageStyle,
    );
  }

  Widget get distanceWidget {
    return distance == null
        ? Container()
        : Row(
            children: [
              if (type == ListViewType.profile &&
                  hasPermission != null &&
                  !hasPermission!)
                const SizedBox(width: 5),
              Image.asset(
                'assets/images/distance_white.png',
                width: 12,
                height: 12,
              ),
              const SizedBox(width: 5),
              Text(
                '${(distance! / 1000).toStringAsFixed(0)} km',
                style: distanceStyle,
                textAlign: TextAlign.start,
              ),
            ],
          );
  }

  Widget get lockIcon {
    return Padding(
      padding: const EdgeInsets.only(right: 3, top: 2),
      child: CircleAvatar(
        radius: 10,
        backgroundColor: CustomColors.burgundy,
        child: Image.asset(
          'assets/images/lock.png',
          width: 14,
          height: 14,
        ),
      ),
    );
  }

  Widget get userInfo {
    return Positioned(
      top: 13,
      left: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if ((type == ListViewType.profile ||
                      type == ListViewType.active ||
                      type == ListViewType.nearby ||
                      type == ListViewType.tagMatching ||
                      type == ListViewType.newMember ||
                      type == ListViewType.hotMember ||
                      type == ListViewType.authorized) &&
                  hasPermission != null &&
                  !hasPermission!)
                lockIcon,
              nickname,
              age
            ],
          ),
          const SizedBox(height: 2),
          distanceWidget
        ],
      ),
    );
  }

  Widget get certMark {
    return const Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 55,
          child: CertMarkStatic(),
        ),
      ),
    );
  }

  Widget get tag {
    return matchingTag == null
        ? Container()
        : Align(
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SharedWidgets.singleTag(tag: matchingTag!),
                ),
              ],
            ));
  }

  Widget get randomNamePositioned {
    return Positioned(
      top: 14,
      left: 10,
      child: Text(
        randomName ?? '',
        style: nicknameStyle,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget get acceptTextButton {
    return TextButton(
      style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),
          backgroundColor: premium != null && premium! == true
              ? CustomColors.gold
              : CustomColors.blue,
          textStyle: acceptButtonStyle,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          elevation: 3),
      onPressed: () {
        if (index == null) return;
        if (type == ListViewType.likeReceived) {
          LikePageController.to.acceptLike(index: index!);
        } else if (type == ListViewType.anonymousReceived) {
          LikePageController.to.acceptProfileOpenRequest(index: index!);
        }
      },
      child:
          const Text(Strings.acceptLong, style: TextStyle(color: Colors.white)),
    );
  }

  Widget get seeQuestionTextButton {
    return TextButton(
      style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),
          backgroundColor: Colors.black87,
          textStyle: acceptButtonStyle,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          elevation: 3),
      onPressed: () async {
        if (postId == null) return;
        final question =
            await RouteController.to.fetchQuestion(postId: postId!);
        Get.to(() => QuestionPage(
              question: question,
              triggeredFrom: TriggeredFrom.like,
            ));
      },
      child: const Text(Strings.seeQuestion),
    );
  }

  Widget get acceptButton {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SizedBox(
          width: 80,
          height: 34,
          child: acceptTextButton,
        ),
      ),
    );
  }

  Widget get seeQuestionButton {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: SizedBox(
          width: 80,
          height: 34,
          child: seeQuestionTextButton,
        ),
      ),
    );
  }

  Widget get allButtons {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (postId != null) seeQuestionTextButton,
          if (postId != null) const SizedBox(width: 5),
          acceptTextButton,
        ],
      ),
    );
  }

  Widget get premiumBorder {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(color: CustomColors.gold, width: 5),
          borderRadius: const BorderRadius.all(Radius.circular(8))),
    );
  }

  Widget get premiumMessage {
    return message == null
        ? Container()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 10),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                '"$message"',
                style: messageStyle,
              ),
            ),
          );
  }

  Widget countdownTimer({int? endTime, void Function()? onEnd}) {
    return endTime == null
        ? Container()
        : CountdownTimer(
            onEnd: onEnd,
            endTime: endTime,
            widgetBuilder: (_, CurrentRemainingTime? time) {
              if (time == null) return const Text('');
              final days = time.days == null ? '0' : '${time.days}';
              final hours = time.hours == null ? '0' : '${time.hours}';
              final min = time.min == null ? '0' : '${time.min}';
              final sec = time.sec == null ? '0' : '${time.sec}';
              return Text(
                '$days${Strings.day} $hours${Strings.hour} $min${Strings.minute} $sec${Strings.second}',
                style: countdownStyle,
              );
            },
          );
  }

  Widget get anonymousReceivedTimer {
    int? endTime = acceptedAt == null ? null : acceptedAt! + validDuration;

    return Positioned(
      left: 10,
      top: 50,
      child: countdownTimer(endTime: endTime),
    );
  }

  Widget get expirationTimer {
    int? endTime;
    if (createAt != null) {
      endTime = createAt! + validDuration;
    } else if (expireAt != null) {
      endTime = expireAt;
    }

    return endTime == null
        ? Container()
        : Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.bottomCenter,
              key: ValueKey(endTime),
              child: countdownTimer(endTime: endTime),
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = user.profileImageList
            .firstWhereOrNull((image) => image.represent)
            ?.imageUrl ??
        '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: cardWidth,
        height: cardHeight,
        child: Stack(
          children: [
            CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: cardWidth,
                height: cardHeight,
                errorWidget: (context, url, error) {
                  return SharedWidgets.errorImage(
                      imageSize: 70,
                      message: '${Strings.imageLoadingFailed}\nURL : $url');
                },
                progressIndicatorBuilder: (_, __, ___) {
                  return SharedWidgets.imagePlaceholderLogoGrey(
                      width: cardWidth, height: cardHeight);
                }),
            topDimmer,
            userInfo,
            if ((type == ListViewType.likeReceived ||
                    type == ListViewType.likeSent) &&
                message != null)
              messageDimmer,
            if ((type == ListViewType.likeReceived ||
                    type == ListViewType.likeSent) &&
                message != null)
              premiumMessage,
            if ((type == ListViewType.likeReceived ||
                    type == ListViewType.likeSent) &&
                premium != null &&
                premium! == true)
              premiumBorder,
            if (type == ListViewType.likeReceived) acceptButton,
            if (type == ListViewType.anonymousSent && acceptedAt == null)
              blurCover,
            if ((type == ListViewType.profile ||
                    type == ListViewType.active ||
                    type == ListViewType.nearby ||
                    type == ListViewType.authorized) &&
                hasPermission != null &&
                !hasPermission!)
              bottomDimmer,
            if ((type == ListViewType.profile ||
                type == ListViewType.active ||
                type == ListViewType.nearby ||
                type == ListViewType.authorized))
              expirationTimer,
            if ((type != ListViewType.active &&
                        type != ListViewType.nearby &&
                        type != ListViewType.authorized &&
                        type != ListViewType.tagMatching &&
                        type != ListViewType.newMember &&
                        type != ListViewType.hotMember) &&
                    (type != ListViewType.profile && acceptedAt == null) ||
                (type == ListViewType.profile &&
                    hasPermission != null &&
                    hasPermission!))
              deleteButton,
            if (type == ListViewType.anonymousSent && acceptedAt == null)
              randomNamePositioned,
            if (type == ListViewType.anonymousSent ||
                (type == ListViewType.anonymousReceived && acceptedAt != null))
              seeQuestionButton,
            if (type == ListViewType.anonymousReceived && acceptedAt == null)
              allButtons,
            if (type == ListViewType.anonymousReceived && acceptedAt != null)
              anonymousReceivedTimer,
            if (type == ListViewType.authorized &&
                type != ListViewType.active &&
                type != ListViewType.nearby &&
                type != ListViewType.authorized)
              certMark,
            if (type == ListViewType.tagMatching) tag
          ],
        ),
      ),
    );
  }
}
