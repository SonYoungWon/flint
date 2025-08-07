import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../utilities.dart';
// UI
import '../../../../theme/colors.dart';
// Controllers
import '../../../../strings.dart';
import '../../../../models/data_model.dart';
import '../../../../controllers/notice_page_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';

import '../../shared_widgets.dart';
import '../my_page/image_zoom_viewer.dart';
import 'keyword_highlighter.dart';


class NoticePage extends StatefulWidget {
  final Notice notice;
  final String? keyword;

  const NoticePage({
    Key? key,
    required this.notice,
    this.keyword,
  }) : super(key: key);

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  static const double defaultPadding = 20;

  static const titleStylePlain = TextStyle(
    fontSize: 20,
    color: Colors.black,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const titleStyleHighlighted = TextStyle(
    fontSize: 20,
    color: CustomColors.purpleDark,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const contentStylePlain = TextStyle(
      fontSize: 16,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400,
      height: 1.5
  );

  static const contentStyleHighlight = TextStyle(
      fontSize: 16,
      color: CustomColors.purpleDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600,
      height: 1.5
  );

  static const infoStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 14,
      color: CustomColors.greyDark,
      fontWeight: FontWeight.w400
  );

  
  Widget get shareButton {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: IconButton(
        iconSize: 24,
        color: Colors.white,
        icon: const Icon(CupertinoIcons.share),
        onPressed: () => NoticePageController.to.shareNotice(widget.notice),
      ),
    );
  }

  Widget get dateAndReadCount {
    return Text(
      Utilities.dateFormatSingleLine.format(DateTime.fromMillisecondsSinceEpoch(widget.notice.createdAt)) +
          '  |  ' +
          Strings.readCount +
          ' ' +
          Utilities.countFormatter.format(widget.notice.readCount),
      style: infoStyle,
    );
  }

  Widget get likeButton {
    return Row(
      children: [
        Text(
          Utilities.countFormatter.format(widget.notice.likeCount),
          style: infoStyle,
        ),
        IconButton(
          iconSize: 25,
          color: widget.notice.liked ? Colors.red : CustomColors.greyDark,
          icon: Icon(widget.notice.liked
              ? CupertinoIcons.heart_fill
              : CupertinoIcons.heart),
          onPressed: () async {
            Vibrate.feedback(FeedbackType.success);
            setState(() => widget.notice.liked = !widget.notice.liked);
            final likeCount = await NoticePageController.to.likeNotice(noticeId: widget.notice.id);
            setState(() => widget.notice.likeCount = likeCount);
          },
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String? title;
    if (widget.notice.type == NoticeType.EVENT.name) {
      title = Strings.event;
    } else if (widget.notice.type == NoticeType.ANNOUNCE.name) {
      title = Strings.announcement;
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: SharedWidgets.gradientDecoration),
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Text(
          title ?? '',
          style: SharedWidgets.pageTitleStyle,
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SharedWidgets.backButton(),
        ),
        actions: [shareButton],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            if (widget.notice.imageUrl != null)
              GestureDetector(
                onTap: () => _onTapImage(widget.notice.imageUrl ?? ''),
                child: CachedNetworkImage(
                    imageUrl: widget.notice.imageUrl ?? '',
                    width: Get.width,
                    fit: BoxFit.fitWidth,
                    errorWidget: (_, __, ___) {
                      return SharedWidgets.errorImage(
                          imageSize: 100,
                          message: Strings.imageLoadingFailed + '\nURL : ${widget.notice.imageUrl}');
                    },
                    progressIndicatorBuilder: (_, __, ___) {
                      return SharedWidgets.imagePlaceholderLogoGrey(width: Get.width);
                    }),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Column(
                children: [
                  Row(
                    children: [
                      dateAndReadCount,
                      const Spacer(),
                      likeButton,
                    ],
                  ),
                  const SizedBox(height: 15),
                  KeywordHighlighter(
                      text: widget.notice.title,
                      keyword: widget.keyword,
                      style: titleStylePlain,
                      maxLines: 5,
                      highlightStyle: titleStyleHighlighted),
                  const SizedBox(height: 20),
                  KeywordHighlighter(
                      text: widget.notice.content,
                      keyword: widget.keyword,
                      style: contentStylePlain,
                      highlightStyle: contentStyleHighlight),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 40),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _onTapImage(String url) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => ImageZoomViewer(url: url),
      ),
    );
  }
}
