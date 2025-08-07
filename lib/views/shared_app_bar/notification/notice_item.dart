import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// UI
import '../../../../theme/colors.dart';
// Controllers
import '../../../../models/data_model.dart';
import '../../../../strings.dart';
import '../../../../utilities.dart';
import 'package:flint/controllers/notice_page_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../shared_widgets.dart';
import 'keyword_highlighter.dart';


class NoticeItem extends StatelessWidget {
  static const double itemHeight = 90;
  static const double imageSize = 80;
  final Notice notice;
  final String? keyword;

  const NoticeItem({
    Key? key,
    required this.notice,
    this.keyword
  }) : super(key: key);

  static const titleStylePlain = TextStyle(
      fontSize: 15,
      color: Colors.black,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600,
  );

  static const titleStyleSearching = TextStyle(
    fontSize: 15,
    color: CustomColors.grey,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const titleStyleHighlight = TextStyle(
      fontSize: 15,
      color: CustomColors.purpleDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w600
  );

  static const infoStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 13,
      color: CustomColors.greyDark,
      fontWeight: FontWeight.w400
  );

  @override
  Widget build(BuildContext context) {
    String titlePrefix = '';
    if (notice.type == NoticeType.EVENT.name) {
      titlePrefix = '[${Strings.event}]';
    } else if (notice.type == NoticeType.ANNOUNCE.name) {
      titlePrefix = '[${Strings.announcement}]';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        height: itemHeight,
        child: Row(
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GetBuilder<NoticePageController>(
                      init: NoticePageController.to,
                      builder: (controller) => KeywordHighlighter(
                          text: '$titlePrefix ${notice.title}',
                          keyword: keyword,
                          maxLines: 2,
                          style: controller.textEditingController.text.isNotEmpty ? titleStyleSearching : titleStylePlain,
                          highlightStyle: titleStyleHighlight)),
                  const Spacer(),
                  Text(
                    Utilities.dateFormatSingleLine.format(DateTime.fromMillisecondsSinceEpoch(notice.createdAt)),
                    style: infoStyle,
                  ),
                  Row(
                    children: [
                      Text(
                        '${Strings.readCount} ${Utilities.countFormatter.format(notice.readCount)} ',
                        style: infoStyle,
                      ),
                      const SizedBox(width: 10),
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                            CupertinoIcons.heart,
                            color: CustomColors.greyDark,
                            size: 14),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        Utilities.countFormatter.format(notice.likeCount),
                        style: infoStyle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (notice.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: CachedNetworkImage(
                    imageUrl: notice.imageUrl!,
                    fit: BoxFit.cover,
                    width: imageSize,
                    height: imageSize,
                    errorWidget: (_, __, ___) {
                      return SharedWidgets.errorImage(
                          imageSize: 50,
                          message: Strings.imageLoadingFailed + '\nURL : ${notice.imageUrl}');
                    },
                    progressIndicatorBuilder: (_, __, ___) {
                      return SharedWidgets.imagePlaceholderLogoGrey(width: imageSize);
                    }),
              )
          ],
        ),
      ),
    );
  }
}
