import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/controllers/find_page_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';
import '../../controllers/my_page_controller.dart';
import '../../services/event_service.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../../utilities.dart';
import '../shared_app_bar/my_page/my_page.dart';


class HotPicksItem extends StatefulWidget {
  final FlintUser user;
  final double height;
  final int? expireAt;

  const HotPicksItem({
    Key? key,
    required this.user,
    required this.height,
    this.expireAt,
  }) : super(key: key);

  @override
  State<HotPicksItem> createState() => _HotPicksItemState();
}

class _HotPicksItemState extends State<HotPicksItem> {
  static const double defaultPadding = 20;

  bool _expired = false;

  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 16.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const locationStyle = TextStyle(
    color: Colors.white,
    fontSize: 15.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const countdownStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 14,
      color: Colors.white,
      fontWeight: FontWeight.w400
  );

  static const ageStyle = TextStyle(
      color: Colors.white,
      fontSize: 12.0,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500,
      height: 1.10
  );

  Widget get expiredCover {
    return Container(
      color: Colors.white38,
      child: const Center(
          child: Text(
            Strings.profileExpired,
            style: countdownStyle,
          )
      ),
    );
  }

  Widget get dimmer {
    return Opacity(
      opacity: 0.8,
      child: Column(
        children: [
          Image.asset(
              'assets/images/gradient_top.png',
              width: double.infinity,
              height: 40,
              fit: BoxFit.fill,
          ),
          const Spacer(),
          Image.asset(
              'assets/images/gradient_bottom.png',
              width: double.infinity,
              height: 40,
              fit: BoxFit.fill
          ),
        ],
      ),
    );
  }

  Widget get countdownTimer {
    return widget.expireAt == null
        ? Container()
        : CountdownTimer(
      onEnd: () => setState(() => _expired = true),
      endTime: widget.expireAt,
      widgetBuilder: (_, CurrentRemainingTime? time) {
        if (time == null) return const Text('');
        final days = time.days == null ? '0' : '${time.days}';
        final hours = time.hours == null ? '0' : '${time.hours}';
        final min = time.min == null ? '0' : '${time.min}';
        final sec = time.sec == null ? '0' : '${time.sec}';
        return Text(
          '${days}d ${hours}h ${min}m ${sec}s',
          style: countdownStyle,
        );
      },
    );
  }

  Widget get locationInfo {
    return Row(
      children: [
        const SizedBox(width: 3),
        Image.asset(
          'assets/images/vertical_separator.png',
          width: 20,
          height: 20,
        ),
        Image.asset(
          'assets/images/location.png',
          width: 16,
          height: 16,
        ),
        const SizedBox(width: 5),
        Text(
          widget.user.region ?? '',
          style: locationStyle,
        ),
      ],
    );
  }

  Widget get userInfo {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          widget.user.nickname ?? '',
          style: nicknameStyle,
        ),
        const SizedBox(width: 5),
        CircleAvatar(
          radius: 11,
          backgroundColor: widget.user.gender == 'male'
              ? CustomColors.blue
              : CustomColors.pink,
          child: Text(
            Utilities.ageFromBirthdate(widget.user.birthDate),
            style: ageStyle,
          ),
        ),
        if (widget.user.region != null)
          locationInfo
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width - defaultPadding * 2,
      height: widget.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: IgnorePointer(
          ignoring: _expired,
          child: GestureDetector(
            onTap: () {
              FindPageController.to.notifyFreeHotPicksOpen(targetId: widget.user.id!);
              EventService.to.logEvent(type: EventLogType.profile_open_hotpicks_free);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => MyPage(
                        user: widget.user,
                        comingFrom: ComingFrom.find,
                        hideContents: false)),
              );
            },
            child: Card(
              color: Colors.transparent,
              elevation: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    CachedNetworkImage(
                        imageUrl: widget.user.profileImageList.firstWhereOrNull((image) => image.represent)?.imageUrl ?? '',
                        fit: BoxFit.cover,
                        width: Get.width - defaultPadding * 2,
                        height: widget.height,
                        errorWidget: (_, __, ___) {
                          return const Icon(
                              CupertinoIcons.question,
                              size: 25,
                              color: Colors.grey);
                        },
                        progressIndicatorBuilder: (_, __, ___) {
                          return SharedWidgets.profilePlaceholder();
                        }),
                    dimmer,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 7),
                          countdownTimer,
                          const Spacer(),
                          userInfo,
                          const SizedBox(height: 7),
                        ],
                      ),
                    ),
                    if (_expired) expiredCover
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}