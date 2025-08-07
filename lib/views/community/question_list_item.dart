import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/controllers/question_list_item_controller.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
import '../../models/data_model.dart';
import '../../services/location_service.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import '../shared_widgets.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:get/get.dart';
import '../../utilities.dart';

class QuestionListItem extends StatefulWidget {
  final Post question;

  const QuestionListItem({
    Key? key,
    required this.question,
  }) : super(key: key);

  @override
  State<QuestionListItem> createState() => _QuestionListItemState();
}

class _QuestionListItemState extends State<QuestionListItem> {
  static const double counterMinWidth = 55;
  static const double iconSize = 23;
  static const double avatarSize = 38;
  static const double thumbnailSize = 40;
  late final bool _isAnonymous;
  late final bool _isMine;
  late final QuestionListItemController _controller;

  final countStyle = const TextStyle(
    color: Colors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final titleStyle = const TextStyle(
    height: 1.2,
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final pollCountStyle = const TextStyle(
    height: 1.2,
    color: CustomColors.hotPink,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  final contentStyle = const TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const nicknameStylePlain = TextStyle(
    color: Colors.black,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const nicknameStyleMine = TextStyle(
    color: CustomColors.blue,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagTextStyle = TextStyle(
    height: 1.0,
    color: Colors.white,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const hotStyle = TextStyle(
    height: 1.0,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const pollIndicatorStyle = TextStyle(
    height: 1.0,
    color: CustomColors.red,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  Widget get nickname {
    final nickname = _isAnonymous
        ? widget.question.randomName ?? Constants.asterisks
        : widget.question.writer.nickname ?? 'Unknown';

    return Text(
      nickname,
      style: _isMine ? nicknameStyleMine : nicknameStylePlain,
      textAlign: TextAlign.start,
    );
  }

  Widget get reactionCount {
    return GetBuilder<QuestionListItemController>(
        init: _controller,
        global: false,
        builder: (controller) {
          return Container(
            constraints: const BoxConstraints(minWidth: counterMinWidth - 5),
            child: Row(
              children: [
                SizedBox(
                    width: iconSize,
                    height: iconSize,
                    child: CircleAvatar(
                      backgroundColor: controller.myReaction == null
                          ? Colors.grey
                          : CustomColors.warning,
                      child: Image.asset(
                        'assets/images/reaction.png',
                        height: 15,
                        width: 15,
                      ),
                    )),
                const SizedBox(width: 5),
                Text(
                  Utilities.countFormatter.format(controller.reactionCount),
                  style: countStyle,
                )
              ],
            ),
          );
        });
  }

  Widget get answerCount {
    return GetBuilder<QuestionListItemController>(
        init: _controller,
        global: false,
        builder: (controller) {
          return Container(
            constraints: const BoxConstraints(minWidth: counterMinWidth),
            child: Row(
              children: [
                SizedBox(
                    width: iconSize,
                    height: iconSize,
                    child: CircleAvatar(
                      backgroundColor: Colors.grey,
                      child: Image.asset(
                        'assets/images/answer.png',
                        height: 25,
                        width: 25,
                      ),
                    )),
                const SizedBox(width: 5),
                Text(
                  Utilities.countFormatter.format(controller.answerCount),
                  style: countStyle,
                )
              ],
            ),
          );
        });
  }

  Widget get title {
    final tag = widget.question.tags!.first;
    final hex = tag.color ??= Constants.defaultTagColor;

    return Row(
      children: [
        RowSuper(
          innerDistance: -15,
          children: [
            if (widget.question.hot)
              Container(
                  height: 18,
                  width: 55,
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                      color: Colors.red),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('HOT',
                          textAlign: TextAlign.start, style: hotStyle),
                    ),
                  )),
            if (widget.question.tags?.first != null)
              Container(
                  height: 18,
                  decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(100)),
                      color: Utilities.hexToColor(hex)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Center(
                      child: Text(tag.name,
                          textAlign: TextAlign.center, style: tagTextStyle),
                    ),
                  )),
          ],
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            widget.question.title ?? widget.question.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
        ),
      ],
    );
  }

  Widget get content {
    return Expanded(
      child: Text(
        widget.question.text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: contentStyle,
      ),
    );
  }

  Widget get pollIndicator {
    return Row(
      children: [
        Container(
            height: 18,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(100)),
              border: Border.all(color: CustomColors.hotPink, width: 1.5),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Center(
                child: Text(Strings.pollShort,
                    textAlign: TextAlign.center, style: pollIndicatorStyle),
              ),
            )),
        const SizedBox(width: 5),
        Text(
          '${widget.question.poll?.count}${Strings.pollCountSuffix}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: pollCountStyle,
        ),
      ],
    );
  }

  Widget get imageThumbnail {
    return widget.question.imageUrls == null ||
            widget.question.imageUrls!.isEmpty
        ? const SizedBox()
        : Padding(
            padding: const EdgeInsets.only(left: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                  imageUrl: widget.question.imageUrls!.first,
                  fit: BoxFit.cover,
                  width: thumbnailSize,
                  height: thumbnailSize,
                  errorWidget: (_, __, ___) {
                    return SharedWidgets.errorImage(imageSize: thumbnailSize);
                  },
                  progressIndicatorBuilder: (_, __, ___) {
                    return SharedWidgets.imagePlaceholder(size: thumbnailSize);
                  }),
            ),
          );
  }

  @override
  void initState() {
    super.initState();
    _controller =
        Get.put(QuestionListItemController(), tag: '${widget.question.id}');
    _isAnonymous =
        widget.question.tags!.first.anonymous && !widget.question.writer.admin;
    _isMine = widget.question.writer.id == UserInfoService.to.user.value.id;
    _controller.fetchReactionCount(postId: widget.question.id!);
    _controller.fetchAnswerCount(postId: widget.question.id!);
  }

  @override
  void dispose() {
    Get.delete<QuestionListItemController>(tag: '${widget.question.id}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onVisibilityGained: () {
        _controller.fetchReactionCount(postId: widget.question.id!);
        _controller.fetchAnswerCount(postId: widget.question.id!);
      },
      child: SizedBox(
        width: Get.width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 13),
              Row(
                children: [
                  _isAnonymous
                      ? SharedWidgets.anonymousAvatarProfileImage(
                          context: context,
                          user: widget.question.writer,
                          size: avatarSize,
                          randomName: widget.question.randomName ?? 'Unknown',
                          postId: widget.question.id!)
                      : SharedWidgets.avatarProfileImage(
                          user: widget.question.writer,
                          size: avatarSize,
                        ),
                  const SizedBox(width: 10),
                  nickname,
                  const Spacer(),
                  reactionCount,
                  const SizedBox(width: 3),
                  answerCount,
                ],
              ),
              const SizedBox(height: 12),
              title,
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.question.poll == null ? content : pollIndicator,
                  if (widget.question.poll != null) const Spacer(),
                  imageThumbnail
                ],
              ),
              const SizedBox(height: 13),
              const Divider(height: 0),
            ],
          ),
        ),
      ),
    );
  }
}
