import 'dart:async';
import 'dart:io';

import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/my_page_controller.dart';
import 'package:flint/controllers/question_page_controller.dart';
import 'package:flint/controllers/report_controller.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/chat_service.dart';
// Controllers
import 'package:flint/services/user_info_service.dart';
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/community/bar_graph.dart';
import 'package:flint/views/posting/posting_page.dart';
import 'package:flint/views/shared_app_bar/my_page/image_zoom_viewer.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bounceable/flutter_bounceable.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart'; // Keyboard subscription
// External packages
import 'package:get/get.dart';

import '../../controllers/community_page_controller.dart';
import '../../controllers/like_page_controller.dart';
import '../../services/iap_service.dart';
import '../../services/remote_config_service.dart';
import '../../strings.dart';
import '../../utilities.dart';

enum TriggeredFrom { community, like, myPage, push }

class QuestionPage extends StatefulWidget {
  const QuestionPage({
    Key? key,
    this.index,
    required this.triggeredFrom,
    required this.question,
  }) : super(key: key);

  final int? index;
  final TriggeredFrom triggeredFrom;
  final Post question;

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage>
    with SingleTickerProviderStateMixin {
  /// Header, content, image, reactionContainer, answerHeader, answerTextField
  static const int defaultContentCellCount = 6;
  static const int maxAnswerLength = 120;
  static const Duration animationDuration = Duration(milliseconds: 200);
  static const Duration fabAnimationDuration = Duration(milliseconds: 300);
  static const double defaultPadding = 20;
  static const double appBarItemWidth = 50;
  static const double checkboxSize = 27;
  static const double hiddenContentHeight = 65;
  static const double answerVerticalPadding = 28;
  static const double avatarSizeParent = 40;
  static const double avatarSizeChild = 32;
  static const double selectedMarkWidth = 20;
  static const double fabShowExtent = 2000;
  static const String nicknameDummy = '일곱글자닉네임 ';
  final _answerTextEditingController = TextEditingController();
  final _overlayTextEditingController = TextEditingController();
  final _answersScrollController = ScrollController();
  final _focusNode = FocusNode();
  final double answerTextWidth = Get.width - defaultPadding * 2;
  final double replyTextWidth = Get.width - defaultPadding * 3;
  late final bool _isAnonymous;
  late final bool _isMyQuestion;
  late final StreamSubscription<bool> _keyboardSubscription;
  late final _controller = Get.put(QuestionPageController(widget.question.id!),
      tag: '${widget.question.id}');
  late Post _question;

  TextFieldIntent _overlayTextFieldIntent = TextFieldIntent.newReply;
  bool _showOverlayTextField = false;
  bool _showActivityIndicator = false;
  int? _focusedItemIndex;
  int _selectedItemIndex = 0;
  double _imageRatio = 1.0;

  late final _fabAnimController =
      AnimationController(duration: fabAnimationDuration, vsync: this);

  late final _slideInAnimation = Tween<Offset>(
    begin: const Offset(2.5, 0.0),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _fabAnimController,
    curve: Curves.easeInOutBack,
  ));

  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const titleStyle = TextStyle(
    height: 1.2,
    color: Colors.black,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const contentStyle = TextStyle(
    height: 1.7,
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const allowMultiStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const answerStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const answerStyleSelected = TextStyle(
    color: CustomColors.blue,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const textFieldStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const textFieldStyleWhite = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const reactionCountStyle = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const reactionCountSuffixStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const answerCountStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const dropDownMenuStyle = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const counterTextStylePlain = TextStyle(
    height: 1.1,
    color: Colors.grey,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const counterTextStyleWarning = TextStyle(
    height: 1.1,
    color: Colors.red,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const parentNicknameStyle = TextStyle(
    height: 1.2,
    color: CustomColors.hotPink,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const answerNicknameStylePlain = TextStyle(
    height: 1.2,
    color: Colors.black,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const answerNicknameStyleColor = TextStyle(
    height: 1.2,
    color: CustomColors.blue,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const expandButtonStyle = TextStyle(
    height: 1.15,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const overlayTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const authorStyle = TextStyle(
    height: 1.3,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  UnderlineInputBorder get _textFieldBorder {
    return const UnderlineInputBorder(
      borderSide: BorderSide(
        color: CustomColors.superLightGrey0,
        width: 2,
      ),
    );
  }

  Widget get nickname {
    final nickname = _isAnonymous
        ? _question.randomName ?? Constants.asterisks
        : _question.writer.nickname ?? 'Unknown';

    return Text(
      nickname,
      style: nicknameStyle,
      textAlign: TextAlign.start,
    );
  }

  Widget get authorInfo {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTapAuthorInfo,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: RowSuper(
          invert: true,
          innerDistance: -15.0,
          children: [
            _isAnonymous
                ? SizedBox(
                    width: 40,
                    height: 40,
                    child: CircleAvatar(
                      backgroundImage: ExactAssetImage(
                          _question.randomName == Constants.sudoNickname
                              ? 'assets/images/app_icon_256.png'
                              : _question.writer.gender == 'male'
                                  ? 'assets/images/anonymous_male.png'
                                  : 'assets/images/anonymous_female.png'),
                    ))
                : CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.black.withOpacity(0.7),
                    child: ClipOval(
                      child: CachedNetworkImage(
                          imageUrl: _question.writer.profileImageList
                                  .firstWhereOrNull((image) => image.represent)
                                  ?.imageUrl ??
                              '',
                          fit: BoxFit.cover,
                          width: 40,
                          height: 40,
                          errorWidget: (_, __, ___) {
                            return const Icon(CupertinoIcons.question,
                                size: 25, color: Colors.grey);
                          },
                          progressIndicatorBuilder: (_, __, ___) {
                            return SharedWidgets.profilePlaceholder();
                          }),
                    ),
                  ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                  color:
                      _isAnonymous ? Colors.transparent : CustomColors.darkBlue,
                  borderRadius: const BorderRadius.all(Radius.circular(20))),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 28,
                  top: 3,
                  right: 8,
                  bottom: 4,
                ),
                child: Row(
                  children: [
                    nickname,
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.info_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get dropDownButton {
    final menuItems = _controller.dropdownItems(isMe: _isMyQuestion);
    final items = menuItems
        .map((item) => DropdownMenuItem<DropDownMenuType>(
              value: item.type,
              alignment: Alignment.center,
              child: Text(
                item.title,
                style: dropDownMenuStyle,
              ),
            ))
        .toList(growable: false);

    return DropdownButtonHideUnderline(
      child: SizedBox(
        width: 44,
        child: DropdownButton2(
          items: items,
          onChanged: (type) =>
              _onSelectDropdownMenu(type: type as DropDownMenuType),
          dropdownStyleData: DropdownStyleData(
            width: 100,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          buttonStyleData: const ButtonStyleData(
            width: 100,
          ),
          menuItemStyleData: const MenuItemStyleData(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2)),
          customButton:
              const Icon(Icons.more_vert, color: Colors.grey, size: 28),
        ),
      ),
    );
  }

  Widget get header {
    return Container(
      width: double.infinity,
      height: 85,
      color: CustomColors.superLightGrey1,
      child: Padding(
        padding: const EdgeInsets.only(left: defaultPadding, right: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (_question.tags?.first != null)
                  SharedWidgets.singleTag(
                      tag: _question.tags!.first, height: 20),
                // TODO: uncomment this to show date
                // const SizedBox(width: 10),
                // Text(
                //   Utilities.dateTimeString(_question.createdAt!),
                //   style: timeStyle,
                // ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                SizedBox(
                  width: Get.width - defaultPadding * 2 - 40,
                  child: Text(
                    _question.title ?? _question.text ?? '',
                    style: titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                dropDownButton
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget get contentPlain {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          _question.text,
          style: contentStyle,
        ),
      ),
    );
  }

  Widget get contentPoll {
    final hideResult = _question.poll!.options.every((option) =>
        !option.userIdList.contains(UserInfoService.to.user.value.id));
    final topAmount = _question.poll!.options
        .fold<int>(0, (max, option) => option.count > max ? option.count : max);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_question.title}',
            style: contentStyle,
          ),
          const SizedBox(height: 30),
          if (_question.poll?.allowMulti ?? false)
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Strings.allowMultiChoice,
                  style: allowMultiStyle,
                ),
              ],
            ),
          const SizedBox(height: 10),
          ListView.separated(
              separatorBuilder: (_, __) => const SizedBox(height: 20),
              itemCount: _question.poll?.options.length ?? 0,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 30),
              itemBuilder: (context, index) {
                if (_question.poll == null) return Container();

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final question = await _controller.vote(
                      questionIndex: widget.index,
                      optionIndex: index,
                    );
                    setState(() => _question = question);
                  },
                  child: BarGraph(
                    index: index,
                    total: _question.poll!.count,
                    highestCount: topAmount,
                    option: _question.poll!.options[index],
                    hideResult: hideResult,
                  ),
                );
              }),
          Text(
            '${Strings.pollCountPrefix} ${_question.poll?.count ?? 0}${Strings.pollCountSuffix}',
            style: contentStyle,
          ),
        ],
      ),
    );
  }

  Widget get image {
    if (_question.imageUrls == null || _question.imageUrls!.isEmpty)
      return const SizedBox();
    final url = _question.imageUrls!.first ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => ImageZoomViewer(url: url),
          ),
        );
      },
      child: SizedBox(
        width: Get.width,
        height: Get.width * _imageRatio,
        child: CachedNetworkImage(
            imageUrl: url,
            width: Get.width,
            fit: BoxFit.fitWidth,
            errorWidget: (_, __, ___) {
              return SharedWidgets.errorImage(
                  imageSize: 50, message: Strings.imageLoadingFailed);
            },
            progressIndicatorBuilder: (_, __, ___) {
              return SharedWidgets.imagePlaceholder(size: 100);
            }),
      ),
    );
  }

  Widget get reactionStatContainer {
    return SizedBox(
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Bounceable(
            scaleFactor: 0.6,
            duration: const Duration(milliseconds: 10),
            curve: Curves.elasticOut,
            onTap: () {
              HapticFeedback.lightImpact();
              _controller.updateReaction(type: ReactionType.HEART.name);
            },
            child: SharedWidgets.avatarIcon(
              iconSize: 50,
              imageSize: 27,
              backgroundColor:
                  _controller.reactionStat.emoji == ReactionType.HEART.name
                      ? CustomColors.warning
                      : Colors.grey,
              imagePath: 'assets/images/reaction.png',
            ),
          ),
          SizedBox(
            height: 35,
            width: 180,
            child: Center(
              child: RichText(
                text: TextSpan(children: <TextSpan>[
                  TextSpan(
                    text: Utilities.numberFormatter
                        .format(_controller.reactionCount),
                    style: reactionCountStyle,
                  ),
                  const TextSpan(
                    text: ' ${Strings.reactionCountSuffix}',
                    style: reactionCountSuffixStyle,
                  )
                ]),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget get answerStatContainer {
    return Container(
      width: double.infinity,
      height: 50,
      color: CustomColors.superLightGrey1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: Row(
          children: [
            RichText(
              text: TextSpan(children: <TextSpan>[
                TextSpan(
                  text:
                      Utilities.numberFormatter.format(_controller.answerCount),
                  style: answerCountStyle,
                ),
                const TextSpan(
                  text: ' ${Strings.answerCountSuffix}',
                  style: titleStyle,
                )
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget checkbox({required isNewAnswer}) {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.grey,
      ),
      child: SizedBox(
        height: checkboxSize,
        width: checkboxSize,
        child: Checkbox(
            activeColor: CustomColors.blue,
            shape: const CircleBorder(),
            checkColor: Colors.white,
            value: isNewAnswer
                ? _controller.shouldHideNewAnswer
                : _controller.shouldHideEditAnswer,
            onChanged: (_) {
              setState(() {
                HapticFeedback.selectionClick();
                if (isNewAnswer) {
                  _controller.shouldHideNewAnswer =
                      !_controller.shouldHideNewAnswer;
                } else {
                  _controller.shouldHideEditAnswer =
                      !_controller.shouldHideEditAnswer;
                }
              });
            }),
      ),
    );
  }

  Widget textFieldContainer({required TextFieldIntent intent, int? index}) {
    final hintText = intent == TextFieldIntent.newAnswer
        ? _isAnonymous
            ? Strings.hintTextAnonymous
            : ' ${_question.writer.nickname ?? 'Unknown'}${Strings.answerSuffix}'
        : null;

    final style = intent == TextFieldIntent.newAnswer
        ? textFieldStyle
        : textFieldStyleWhite;

    final controller = intent == TextFieldIntent.newAnswer
        ? _answerTextEditingController
        : _overlayTextEditingController;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding, vertical: 10),
          child: TextField(
              decoration: InputDecoration(
                  filled: intent == TextFieldIntent.newAnswer,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  enabledBorder: _textFieldBorder,
                  focusedBorder: _textFieldBorder,
                  hintText: hintText,
                  hintStyle: style,
                  suffixIconConstraints: const BoxConstraints(
                    maxWidth: 34,
                    maxHeight: 34,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: GestureDetector(
                      onTap: () {
                        if (controller.text.isEmpty) {
                          SharedWidgets.showSnackBar(
                              Strings.wait, Strings.noTextFound);
                        } else {
                          _controller.onSummitText(
                            intent: intent,
                            text: controller.text,
                            index: index,
                          );
                          setState(() => _showOverlayTextField = false);
                          FocusScope.of(context).unfocus();
                          controller.clear();
                        }
                      },
                      child: SharedWidgets.avatarIcon(
                          backgroundColor: CustomColors.blue,
                          imagePath: 'assets/images/pencil.png',
                          imageSize: 15),
                    ),
                  )),
              controller: controller,
              focusNode:
                  intent == TextFieldIntent.newAnswer ? null : _focusNode,
              maxLength: maxAnswerLength,
              maxLines: null,
              style: style,
              cursorColor: CustomColors.blue,
              textCapitalization: TextCapitalization.sentences,
              buildCounter: (_,
                  {required int currentLength, maxLength, required isFocused}) {
                return Row(
                  children: [
                    Text("$currentLength/$maxLength",
                        style: currentLength < maxAnswerLength
                            ? counterTextStylePlain
                            : counterTextStyleWarning),
                    const Spacer(),
                    if (!_isAnonymous)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            HapticFeedback.selectionClick();
                            if (intent == TextFieldIntent.newAnswer) {
                              _controller.shouldHideNewAnswer =
                                  !_controller.shouldHideNewAnswer;
                            } else {
                              _controller.shouldHideEditAnswer =
                                  !_controller.shouldHideEditAnswer;
                            }
                          });
                        },
                        child: SizedBox(
                          height: 40,
                          width: 220,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              checkbox(
                                  isNewAnswer:
                                      intent == TextFieldIntent.newAnswer),
                              Icon(
                                CupertinoIcons.lock_fill,
                                color: intent == TextFieldIntent.newAnswer
                                    ? _controller.shouldHideNewAnswer
                                        ? CustomColors.blue
                                        : Colors.grey
                                    : _controller.shouldHideEditAnswer
                                        ? CustomColors.blue
                                        : Colors.grey,
                                size: 15,
                              ),
                              Text(
                                  intent == TextFieldIntent.newAnswer
                                      ? Strings.privateAnswer
                                      : Strings.privateReply,
                                  style: TextStyle(
                                    color: intent == TextFieldIntent.newAnswer
                                        ? _controller.shouldHideNewAnswer
                                            ? CustomColors.blue
                                            : Colors.grey
                                        : _controller.shouldHideEditAnswer
                                            ? CustomColors.blue
                                            : Colors.grey,
                                    fontSize: 13,
                                    fontFamily: 'NotoSansKR',
                                    fontWeight: FontWeight.w400,
                                  )),
                            ],
                          ),
                        ),
                      )
                  ],
                );
              }),
        ),
        const SizedBox(height: 20),
        if (intent == TextFieldIntent.newAnswer)
          Container(
            width: double.infinity,
            height: 10,
            color: CustomColors.superLightGrey1,
          ),
      ],
    );
  }

  Widget get hiddenContent {
    return Row(
      children: [
        Padding(
          padding: EdgeInsets.only(top: Platform.isIOS ? 0 : 2, right: 1),
          child: const Icon(
            CupertinoIcons.lock_fill,
            color: Colors.grey,
            size: 16,
          ),
        ),
        const Text(
          Strings.hiddenContent,
          style: answerStyle,
        )
      ],
    );
  }

  Widget get deletedContent {
    return Row(
      children: [
        Padding(
          padding: EdgeInsets.only(top: Platform.isIOS ? 0 : 4, right: 1),
          child: const Icon(
            CupertinoIcons.exclamationmark_circle,
            color: Colors.black54,
            size: 20,
          ),
        ),
        const SizedBox(width: 2),
        const Text(
          Strings.deletedAnswer,
          style: answerStyle,
        )
      ],
    );
  }

  Widget answerText({required Answer answer}) {
    if (answer.deleted) {
      return deletedContent;
    }
    if (answer.hidden ?? false) {
      return hiddenContent;
    }

    String parentName = '';
    if (answer.parentId != null) {
      parentName = _controller.parentNickname(parentId: answer.parentId!);
    }

    return RichText(
      text: TextSpan(
        style: answerStyle,
        children: [
          if (!answer.public!)
            const WidgetSpan(
              child: Padding(
                padding: EdgeInsets.only(bottom: 3, right: 1),
                child: Icon(
                  CupertinoIcons.lock_fill,
                  color: Colors.grey,
                  size: 16,
                ),
              ),
            ),
          if (parentName.isNotEmpty)
            TextSpan(text: '$parentName ', style: parentNicknameStyle),
          TextSpan(
              text: answer.text,
              style:
                  answer.selected ?? false ? answerStyleSelected : answerStyle),
        ],
      ),
    );
  }

  Widget answerItem(
      {required int index, required Answer answer, required bool isReply}) {
    final isMine = answer.writer.id == UserInfoService.to.user.value.id;
    final isAuthor = answer.writer.id == widget.question.writer.id;
    final isAdmin = answer.writer.admin;
    final nickname = isAdmin
        ? answer.writer.nickname ?? 'Unknown'
        : answer.randomName ?? Constants.asterisks;

    return AnimatedOpacity(
      opacity: answer.deleted
          ? 0.5
          : _focusedItemIndex == null || _focusedItemIndex == index
              ? 1.0
              : 0.3,
      duration: animationDuration,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTapAnswer(index),
        child: SizedBox(
          width: double.infinity,
          height: answer.deleted || (answer.hidden ?? false)
              ? hiddenContentHeight + answerVerticalPadding
              : _answerTextHeight(
                    text: answer.text ?? '',
                    isReply: isReply,
                    selected: answer.selected ?? false,
                  ) +
                  answerVerticalPadding +
                  (isReply ? avatarSizeChild : avatarSizeParent),
          child: Padding(
            padding: EdgeInsets.only(
                left: isReply ? defaultPadding * 2 : defaultPadding,
                right: defaultPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IgnorePointer(
                      ignoring: answer.deleted,
                      child: isAdmin
                          ? SharedWidgets.avatarProfileImage(
                              user: answer.writer,
                              size:
                                  isReply ? avatarSizeChild : avatarSizeParent,
                            )
                          : SharedWidgets.anonymousAvatarProfileImage(
                              context: context,
                              user: answer.writer,
                              size:
                                  isReply ? avatarSizeChild : avatarSizeParent,
                              randomName: nickname,
                              postId: _question.id!),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              nickname,
                              style: isMine
                                  ? answerNicknameStyleColor
                                  : answerNicknameStylePlain,
                            ),
                            const SizedBox(width: 5),
                            if (isAuthor)
                              Container(
                                decoration: const BoxDecoration(
                                    color: CustomColors.blue,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20))),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 1),
                                  child: Text(
                                    Strings.author,
                                    style: authorStyle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        // TODO: uncomment this to show date
                        // Text(
                        //   Utilities.dateString(answer.createdAt!),
                        //   style: dateStyle,
                        // ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    if (answer.selected ?? false)
                      Image.asset(
                        'assets/images/selected.png',
                        width: selectedMarkWidth,
                      ),
                    if (answer.selected ?? false) const SizedBox(width: 8),
                    Expanded(child: answerText(answer: answer)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget expandButton(
      {required Answer item, required int collapsedItemsCount}) {
    return SizedBox(
      height: 25,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            backgroundColor: Colors.grey,
            elevation: 0),
        child: Row(
          children: [
            const Icon(
              CupertinoIcons.chevron_down,
              size: 13,
              color: Colors.white,
            ),
            const SizedBox(width: 3),
            Text(
              '${Strings.expandPrefix} [$collapsedItemsCount]',
              style: expandButtonStyle,
            ),
          ],
        ),
        onPressed: () {
          _controller.expandReplies(item: item);
        },
      ),
    );
  }

  Widget collapseButton({required Answer item}) {
    return SizedBox(
      height: 25,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 17),
            backgroundColor: Colors.grey,
            elevation: 0),
        child: const Row(
          children: [
            Icon(
              CupertinoIcons.chevron_up,
              size: 13,
              color: Colors.white,
            ),
            SizedBox(width: 3),
            Text(
              Strings.close,
              style: expandButtonStyle,
            ),
          ],
        ),
        onPressed: () {
          _controller.collapseReplies(item: item);
        },
      ),
    );
  }

  // Put everything in this listView
  Widget get contentListView {
    return GetBuilder<QuestionPageController>(
        init: _controller,
        global: false,
        builder: (controller) {
          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scroll) {
              controller.handleScrollEvent(scroll: scroll);
              _fabAnimController.animateTo(
                  scroll.metrics.pixels > fabShowExtent ? 1.0 : -1.0);
              return true;
            },
            child: ListView.separated(
                controller: _answersScrollController,
                padding: const EdgeInsets.only(bottom: 120),
                // Fake item count to put collapse button at the end
                itemCount:
                    controller.answers.length + defaultContentCellCount + 1,
                // Insert expandButton or collapseButton using separatorBuilder
                separatorBuilder: (BuildContext context, int index) {
                  if (index < defaultContentCellCount) return const SizedBox();
                  index -= defaultContentCellCount;

                  final item = controller.answers[index];

                  if (item.parentId != null &&
                      item.expanded! &&
                      controller.answers.length > index + 1 &&
                      controller.answers[index + 1].parentId != null &&
                      !controller.answers[index + 1].expanded!) {
                    return Padding(
                      padding: const EdgeInsets.only(
                          left: defaultPadding * 2, right: defaultPadding),
                      child: Row(
                        children: [
                          expandButton(
                              item: item,
                              collapsedItemsCount:
                                  controller.collapsedItemsCount(item)),
                          const SizedBox(width: 5),
                          const Expanded(child: Divider(height: 0))
                        ],
                      ),
                    );
                  }

                  if (item.parentId != null &&
                      item.expanded! &&
                      (item.id == controller.answers.last.id ||
                          (controller.answers.length > index + 1 &&
                              controller.answers[index + 1].parentId ==
                                  null)) &&
                      index - 1 >= 0 &&
                      controller.answers[index - 1].parentId != null &&
                      controller.answers[index - 1].expanded!) {
                    return Padding(
                      padding: const EdgeInsets.only(
                          left: defaultPadding * 2, right: defaultPadding),
                      child: Row(
                        children: [
                          collapseButton(item: item),
                          const SizedBox(width: 5),
                          const Expanded(child: Divider(height: 0))
                        ],
                      ),
                    );
                  }

                  if (item.parentId != null && !item.expanded!) {
                    return const SizedBox();
                  }

                  return Padding(
                    padding: EdgeInsets.only(
                        left: item.parentId == null
                            ? defaultPadding
                            : defaultPadding * 2,
                        right: defaultPadding),
                    child: const Divider(height: 0),
                  );
                },
                itemBuilder: (context, index) {
                  switch (index) {
                    case 0:
                      return header;
                    case 1:
                      return _question.poll == null
                          ? contentPlain
                          : contentPoll;
                    case 2:
                      return image;
                    case 3:
                      return reactionStatContainer;
                    case 4:
                      return answerStatContainer;
                    case 5:
                      return textFieldContainer(
                          intent: TextFieldIntent.newAnswer);

                    default:
                      index -= defaultContentCellCount;
                      if (index == controller.answers.length ||
                          !controller.answers[index].expanded!) {
                        return const SizedBox();
                      }
                      return answerItem(
                          index: index,
                          answer: controller.answers[index],
                          isReply: controller.answers[index].parentId != null);
                  }
                }),
          );
        });
  }

  Widget get overlayTextField {
    return AnimatedOpacity(
      opacity: _showOverlayTextField ? 1.0 : 0.0,
      duration: animationDuration,
      child: IgnorePointer(
        ignoring: !_showOverlayTextField,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black87,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Text(_controller.selectedAnswerText,
                        style: overlayTextStyle)),
              ),
              textFieldContainer(
                  intent: _overlayTextFieldIntent, index: _selectedItemIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget get fabScrollToTop {
    return SlideTransition(
      position: _slideInAnimation,
      child: Padding(
        padding: EdgeInsets.only(
            bottom: widget.triggeredFrom == TriggeredFrom.push
                ? MediaQuery.of(context).padding.bottom
                : 0),
        child: FloatingActionButton(
          heroTag: null,
          backgroundColor: CustomColors.blue,
          child: const Icon(
            Icons.keyboard_double_arrow_up_rounded,
            size: 31,
          ),
          onPressed: () {
            _answersScrollController.animateTo(
              _answersScrollController.position.minScrollExtent,
              duration: animationDuration,
              curve: Curves.fastOutSlowIn,
            );
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _question = widget.question;
    _isAnonymous =
        _question.tags!.first.anonymous && !widget.question.writer.admin;
    _isMyQuestion = _question.writer.id == UserInfoService.to.user.value.id;
    _controller.fetchReactionStat();
    _controller.fetchAnswerCount();
    _controller.fetchAnswers(page: 0);
    _controller.notifyRead(questionId: _question.id!);

    _keyboardSubscription =
        KeyboardVisibilityController().onChange.listen((bool visible) {
      if (!mounted) return;
      if (visible) {
        _fabAnimController.animateTo(-1.0);
      } else {
        setState(() => _showOverlayTextField = false);
      }
    });

    _setImageRatio();
  }

  @override
  void dispose() {
    Get.delete<QuestionPageController>(tag: '${widget.question.id}');
    _focusNode.dispose();
    _answersScrollController.dispose();
    _keyboardSubscription.cancel();
    _answerTextEditingController.dispose();
    _overlayTextEditingController.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _focusedItemIndex = null;
          _showOverlayTextField = false;
        });
        FocusScope.of(context).unfocus();
        _overlayTextEditingController.clear();
      },
      child: Scaffold(
        appBar: AppBar(
            backgroundColor: CustomColors.blue,
            automaticallyImplyLeading: false,
            elevation: 2,
            leading: widget.triggeredFrom != TriggeredFrom.push
                ? SharedWidgets.backButton()
                : const SizedBox(width: appBarItemWidth),
            leadingWidth: appBarItemWidth,
            title: authorInfo,
            centerTitle: true,
            actions: widget.triggeredFrom == TriggeredFrom.push
                ? [SharedWidgets.closeButton(isWhite: true)]
                : [const SizedBox(width: appBarItemWidth)]),
        floatingActionButton: fabScrollToTop,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: Stack(
          children: [
            contentListView,
            overlayTextField,
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator,
          ],
        ),
      ),
    );
  }

  void _onTapAuthorInfo() {
    if (_isAnonymous) {
      if (_isMyQuestion) return;

      SharedWidgets.showStoneModalBottomSheet(
        context: context,
        type: ChargingType.profileOpenRequest,
        hasEnoughStone: IapService.to.availableStone.value >=
            RemoteConfigService.to.remoteConfig
                .getInt(Constants.profileOpenRequestKey),
        cost: RemoteConfigService.to.remoteConfig.getInt(Constants.hotPicksKey),
        nickname: _question.randomName,
        onStoneUse: () {
          LikePageController.to.requestProfileOpen(
              targetId: _question.writer.id!,
              randomName: _question.randomName ?? '',
              postId: _question.id);
        },
      );
    } else {
      SharedWidgets.onTapProfileImage(user: _question.writer);
    }
  }

  void _onSelectDropdownMenu({required DropDownMenuType type}) async {
    HapticFeedback.selectionClick();

    switch (type) {
      case DropDownMenuType.edit:
        final Post? editedQuestion = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => PostingPage(
                    question: _question,
                  )),
        );

        if (!mounted) return;
        if (editedQuestion != null) {
          setState(() => _question = editedQuestion);

          if (widget.triggeredFrom == TriggeredFrom.community &&
              widget.index != null) {
            CommunityPageController.to.questions[widget.index!] =
                editedQuestion;
            CommunityPageController.to.update();
          } else if (widget.triggeredFrom == TriggeredFrom.myPage &&
              widget.index != null) {
            try {
              final controller = Get.find<MyPageController>(
                  tag: '${UserInfoService.to.user.value.id}');
              controller.myQuestions[widget.index!] = editedQuestion;
              controller.update();
            } catch (error) {
              debugPrint('MyPageController not found');
            }
          }
        }

        break;

      case DropDownMenuType.delete:
        final actions = [
          ListTile(
            title: const Center(
              child: Text(
                Strings.confirmDelete,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () async {
              Navigator.pop(context);
              final success =
                  await _controller.deleteQuestion(id: _question.id!);
              if (success) {
                if (widget.triggeredFrom == TriggeredFrom.community &&
                    widget.index != null) {
                  CommunityPageController.to.questions.removeAt(widget.index!);
                  CommunityPageController.to.update();
                  Navigator.pop(context);
                } else if (widget.triggeredFrom == TriggeredFrom.myPage &&
                    widget.index != null) {
                  Navigator.pop(context, widget.index!);
                }
              }
            },
          ),
        ];

        SharedWidgets.showModalBottomActionSheet(
            title: Strings.deleteQuestionTitle,
            actions: actions,
            context: context);

        break;

      case DropDownMenuType.report:
        final buttons = [
          SharedWidgets.popupButton(
              title: Strings.confirmReport,
              color: CustomColors.warning,
              onPressed: () async {
                final success = await ReportController.to
                    .report(type: ReportType.question, id: _question.id!);
                if (success) Navigator.pop(context);
              }),
          SharedWidgets.closePopupButton(
              context: context, title: Strings.cancel)
        ];

        SharedWidgets.showDefaultPopup(
            type: DefaultPopupType.report, buttons: buttons);

        break;

      case DropDownMenuType.ban:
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
              ChatService.to.banChatMember(userId: _question.writer.id!);
              final isBanned = await ReportController.to
                  .banUser(userId: _question.writer.id!);
              if (isBanned) {
                if (widget.triggeredFrom == TriggeredFrom.community &&
                    widget.index != null) {
                  CommunityPageController.to.questions.removeAt(widget.index!);
                  CommunityPageController.to.update();
                  Navigator.pop(context);
                } else if (widget.triggeredFrom == TriggeredFrom.myPage &&
                    widget.index != null) {
                  Navigator.pop(context, widget.index);
                }
              }
            },
          ),
        ];

        SharedWidgets.showModalBottomActionSheet(
            title: Strings.banTitle, actions: actions, context: context);

        break;

      case DropDownMenuType.share:
        setState(() => _showActivityIndicator = true);
        await _controller.shareQuestion(question: _question);
        setState(() => _showActivityIndicator = false);

        break;
    }
  }

  void _onTapAnswer(int index) async {
    if (_controller.answers[index].deleted) {
      SharedWidgets.showBottomSnackBar(
          title: Strings.deletedAnswer, context: context);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _focusedItemIndex = index;
      _selectedItemIndex = index;
    });

    final selectedItem = _controller.answers[index];
    // answer or a reply?
    final isAnswer = selectedItem.parentId == null;
    final isMyAnswer =
        selectedItem.writer.id == UserInfoService.to.user.value.id;
    final isHidden = _controller.answers[index].hidden ?? false;
    List<Widget>? actions;

    if (isMyAnswer) {
      actions = [
        ListTile(
          title: const Center(
            child: Text(
              Strings.editLong,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            _overlayTextEditingController.text =
                _controller.answers[index].text ?? '';
            if (_controller.answers[index].public != null) {
              _controller.shouldHideEditAnswer =
                  !_controller.answers[index].public!;
            }

            _controller.updateSelectedAnswerText(index: index);
            setState(() {
              _overlayTextFieldIntent = TextFieldIntent.editAnswerOrReply;
              _showOverlayTextField = true;
            });
            _focusNode.requestFocus();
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
            _controller.deleteAnswer(index: index);
          },
        ),
      ];
    } else {
      actions = [
        ListTile(
            title: const Center(
              child: Text(
                Strings.profileOpenPrefix,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              SharedWidgets.showStoneModalBottomSheet(
                context: context,
                type: ChargingType.profileOpenRequest,
                hasEnoughStone: IapService.to.availableStone.value >=
                    RemoteConfigService.to.remoteConfig
                        .getInt(Constants.profileOpenRequestKey),
                cost: RemoteConfigService.to.remoteConfig
                    .getInt(Constants.hotPicksKey),
                nickname: selectedItem.randomName,
                onStoneUse: () {
                  LikePageController.to.requestProfileOpen(
                      targetId: selectedItem.writer.id!,
                      randomName: selectedItem.randomName ?? '',
                      postId: _question.id);
                },
              );
            }),
        ListTile(
          title: const Center(
            child: Text(
              Strings.reportLong,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            final buttons = [
              SharedWidgets.popupButton(
                  title: Strings.confirmReport,
                  color: CustomColors.warning,
                  onPressed: () async {
                    final success = await ReportController.to
                        .report(type: ReportType.reply, id: selectedItem.id!);
                    if (success) Navigator.pop(context);
                  }),
              SharedWidgets.closePopupButton(
                  context: context, title: Strings.cancel)
            ];
            SharedWidgets.showDefaultPopup(
                type: DefaultPopupType.report, buttons: buttons);
          },
        ),
        if (_isMyQuestion)
          ListTile(
            title: const Center(
              child: Text(
                Strings.confirmBan,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () async {
              Navigator.pop(context);

              final actions = [
                ListTile(
                  title: const Center(
                    child: Text(
                      Strings.confirmBan,
                      style: SharedWidgets.modalBottomSheetActionTitleStyle,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ChatService.to
                        .banChatMember(userId: selectedItem.writer.id!);
                    ReportController.to
                        .banUser(userId: selectedItem.writer.id!);
                  },
                ),
              ];

              SharedWidgets.showModalBottomActionSheet(
                  title: Strings.banTitle, actions: actions, context: context);
            },
          ),
      ];

      if (_isMyQuestion && isAnswer && !selectedItem.selected!) {
        final selectAnswerButton = ListTile(
          title: const Center(
            child: Text(
              Strings.selectAnswer,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            _controller.selectAnswer(index: index);
          },
        );
        actions.insert(0, selectAnswerButton);
      }

      if (!isMyAnswer && !isHidden) {
        final replyButton = ListTile(
          title: const Center(
            child: Text(
              Strings.reply,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            _controller.shouldHideEditAnswer = !selectedItem.public!;
            _controller.updateSelectedAnswerText(index: index);
            setState(() {
              _overlayTextFieldIntent = TextFieldIntent.newReply;
              _showOverlayTextField = true;
            });
            _focusNode.requestFocus();
          },
        );
        actions.insert(0, replyButton);
      }
    }

    await SharedWidgets.showModalBottomActionSheet(
        actions: actions, context: context);

    setState(() => _focusedItemIndex = null);
  }

  void _setImageRatio() {
    if (_question.imageUrls == null || _question.imageUrls!.isEmpty) return;
    final url = _question.imageUrls!.first ?? '';

    Image image = Image(image: CachedNetworkImageProvider(url));
    image.image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener(
        (ImageInfo info, _) {
          final ratio =
              info.image.height.toDouble() / info.image.width.toDouble();
          setState(() => _imageRatio = ratio);
        },
      ),
    );
  }

  // Initial setup
  double _answerTextHeight(
      {required String text, required bool isReply, required bool selected}) {
    if (isReply) text += nicknameDummy;
    double maxWidth = isReply ? replyTextWidth : answerTextWidth;
    if (selected) maxWidth -= (selectedMarkWidth + 8);

    final size = (TextPainter(
            text: TextSpan(text: text, style: answerStyle),
            textDirection: TextDirection.ltr)
          ..layout(maxWidth: maxWidth))
        .size;
    return size.height;
  }
}
