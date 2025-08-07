import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import '../../controllers/my_page_controller.dart';
import '../../models/data_model.dart';
import 'package:get/get.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../../utilities.dart';
import '../shared_app_bar/my_page/my_page.dart';
import '../shared_widgets.dart';


class PastHotPicksItem extends StatefulWidget {
  final FlintUser user;
  final int? expireAt;

  const PastHotPicksItem({
    Key? key,
    required this.user,
    this.expireAt,
  }) : super(key: key);

  @override
  State<PastHotPicksItem> createState() => _PastHotPicksItemState();
}

class _PastHotPicksItemState extends State<PastHotPicksItem> {
  static final double cardWidth = (Get.width - 50) / 2;
  static final double cardHeight = (Get.width - 50) / 2 * 1.4;

  bool _expired = false;

  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const ageStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const countdownStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 13,
      color: Colors.white,
      fontWeight: FontWeight.w400
  );

  static const locationStyle = TextStyle(
    color: Colors.white,
    fontSize: 13.0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget get dimmer {
    return Opacity(
      opacity: 0.8,
      child: Column(
        children: [
          Image.asset(
            'assets/images/gradient_top.png',
            width: double.infinity,
            height: 80,
            fit: BoxFit.fill,
          ),
          const Spacer(),
          Image.asset(
              'assets/images/gradient_bottom.png',
              width: double.infinity,
              height: 30,
              fit: BoxFit.fill
          ),
        ],
      ),
    );
  }

  Widget get nickname {
    return Text(
      widget.user.nickname ?? '',
      style: nicknameStyle,
      textAlign: TextAlign.center,
    );
  }

  Widget get age {
    return CircleAvatar(
      radius: 10,
      backgroundColor: widget.user.gender == 'male'
          ? CustomColors.blue
          : CustomColors.pink,
      child: Text(
        Utilities.ageFromBirthdate(widget.user.birthDate),
        style: ageStyle,
      ),
    );
  }

  Widget get locationInfo {
    return Row(
      children: [
        Image.asset(
          'assets/images/location.png',
          width: 14,
          height: 14,
        ),
        const SizedBox(width: 5),
        Text(
          widget.user.region ?? '',
          style: locationStyle,
        ),
      ],
    );
  }

  Widget get countdownTimer {
    return widget.expireAt == null
        ? Container()
        : CountdownTimer(
      endTime: widget.expireAt,
      onEnd: () => setState(() => _expired = true),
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

  Widget get userInfo {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            nickname,
            const SizedBox(width: 5),
            age,
          ],
        ),
        if (widget.user.region != null)
          locationInfo
      ],
    );
  }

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: IgnorePointer(
        ignoring: _expired,
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => MyPage(
                      user: widget.user,
                      comingFrom: ComingFrom.find,
                      hideContents: false)),
            );
          },
          child: SizedBox(
            width: cardWidth,
            height: cardHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  CachedNetworkImage(
                      imageUrl: widget.user.profileImageList.firstWhereOrNull((image) => image.represent)?.imageUrl ?? '',
                      fit: BoxFit.cover,
                      width: cardWidth,
                      height: cardHeight,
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        userInfo,
                        const Spacer(),
                        countdownTimer,
                        const SizedBox(height: 10),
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
    );
  }
}
