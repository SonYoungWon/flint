import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../controllers/home_page_controller.dart';
import '../../controllers/notice_page_controller.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../../../../models/data_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';


class NoticePopup extends StatefulWidget {
  final Notice notice;

  const NoticePopup({
    Key? key,
    required this.notice,
  }) : super(key: key);

  @override
  State<NoticePopup> createState() => _NoticePopupState();
}

class _NoticePopupState extends State<NoticePopup> {
  static const double footerHeight = 50;
  late final String _titlePrefix;
  final _scrollController = ScrollController();

  static const titleStyle = TextStyle(
    fontSize: 18,
    color: Colors.black,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const contentStyle = TextStyle(
      fontSize: 15,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
      height: 1.5
  );

  static const infoStyle = TextStyle(
      fontSize: 12,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
  );

  static const noMoreTodayStyle = TextStyle(
      fontSize: 15,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600,
  );

  Widget get noMoreTodayButton {
    return GestureDetector(
      onTap: () => HomePageController.to.onTapNoMoreToday(widget.notice.id),
      child: const SizedBox(
        width: 170,
        height: footerHeight,
        child: Align(
          alignment: Alignment.centerLeft,
            child: Text(Strings.noMoreToday, style: noMoreTodayStyle)
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.notice.type == NoticeType.EVENT.name) {
      _titlePrefix = '[${Strings.event}]';
    } else if (widget.notice.type == NoticeType.ANNOUNCE.name) {
      _titlePrefix = '[${Strings.announcement}]';
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10), // Image border
            child: Container(
              color: Colors.white,
              height: 550,
              child: Column(
                children: [
                  Expanded(
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        scrollDirection: Axis.vertical,
                        child: Column(
                          children: [
                            if (widget.notice.imageUrl != null)
                              CachedNetworkImage(
                                  imageUrl: widget.notice.imageUrl ?? '',
                                  width: double.infinity,
                                  fit: BoxFit.fitWidth,
                                  errorWidget: (_, __, ___) {
                                    return SharedWidgets.errorImage(
                                        imageSize: 100,
                                        message: Strings.imageLoadingFailed + '\nURL : ${widget.notice.imageUrl}');
                                  },
                                  progressIndicatorBuilder: (_, __, ___) {
                                    return SharedWidgets.imagePlaceholderLogoGrey(width: Get.width);
                                  }),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  Text(
                                      '$_titlePrefix ${ widget.notice.title}',
                                      style: titleStyle,
                                      maxLines: 5),
                                  const SizedBox(height: 20),
                                  Text(
                                      widget.notice.content ?? '',
                                      style: contentStyle,
                                      maxLines: 1000),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(height: 0),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 5),
                    child: SizedBox(
                      height: footerHeight,
                      child: Row(
                        children: [
                          widget.notice.revivalPopup
                              ? noMoreTodayButton
                              : const Text(Strings.whereToFindNotice,
                                  style: infoStyle, maxLines: 2),
                          const Spacer(),
                          IconButton(
                            iconSize: 22,
                            color: CustomColors.greyDark,
                            icon: const Icon(
                                CupertinoIcons.xmark_circle_fill),
                            onPressed: () {
                              HomePageController.to.notice = null;
                              HomePageController.to.update();
                            },
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
