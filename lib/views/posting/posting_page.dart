import 'dart:io';
import 'package:flint/utilities.dart';
import 'package:flint/views/posting/poll_option_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flutter/services.dart';
import '../../strings.dart';
// UI
import '../community/question_page.dart';
import 'camera_screen.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'asset_picker.dart';
import 'package:flint/views/posting/permission_page.dart';
// Controllers
import 'package:flint/services/posting_service.dart';
import 'package:flint/services/user_info_service.dart';
import '../../models/data_model.dart';
import '../../controllers/media_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intersperse/intersperse.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:focus_detector/focus_detector.dart';


class PostingPage extends StatefulWidget {
  const PostingPage({
    Key? key,
    this.question,
  }) : super(key: key);

  /// none-null if it's in editing mode
  final Post? question;

  @override
  State<PostingPage> createState() => _PostingPageState();
}

class _PostingPageState extends State<PostingPage> with TickerProviderStateMixin {
  static const _animationDuration = Duration(milliseconds: 200);
  static const double defaultPadding = 20;
  static const double tagSelectorHeight = 40;
  static const int presentationDelay = 500;
  static const int maxTitleLength = 30;
  static const int maxContentLength = 500;
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _contentFocusNode = FocusNode();
  late final PostingService _postingService;
  late QuestionType _type;

  bool _titleFocused = false;
  bool _contentFocused = false;
  bool _isUploading = false;


  static const barButtonStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const titleTextStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const guideStyle = TextStyle(
    height: 1.2,
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const newOptionStyle = TextStyle(
    height: 1.15,
    color: Colors.grey,
    fontSize: 18,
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

  static const addImageStyle = TextStyle(
    color: Colors.grey,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const allowMultiStyle = TextStyle(
    height: 1.2,
    color: CustomColors.greyDark,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );


  /// Prevent user from pressing any buttons on the screen
  Widget get uploadingIndicator {
    return Stack(
      children: [
        Container(color: Colors.black.withOpacity(0.3)),
        SharedWidgets.rotatingBallActivityIndicator
      ],
    );
  }

  Widget get title {
    return SizedBox(
      width: Get.width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: Text(
            widget.question == null
                ? (UserInfoService.to.user.value.nickname ?? '') + Strings.questionTitleSuffix
                : widget.question!.poll == null
                    ? Strings.editingTitlePlain
                    : Strings.editingTitlePoll,
            textAlign: TextAlign.left,
            style: titleTextStyle),
      ),
    );
  }

  Widget get cancelButton {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: TextButton(
        child: const Text(
          Strings.cancel,
          style: barButtonStyle,
        ),
        onPressed: () => Get.back(),
      ),
    );
  }

  Widget get uploadButton {
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: TextButton(
        child: Text(
          widget.question == null ? Strings.upload : Strings.finish,
          style: barButtonStyle,
        ),
        onPressed: _postQuestion,
      ),
    );
  }

  Widget get lockIcon {
    return const Icon(
      CupertinoIcons.lock_circle_fill,
      color: CustomColors.greyDark,
      size: 21,
    );
  }

  PreferredSizeWidget get editingAppBar {
    return AppBar(
      backgroundColor: CustomColors.blue,
      automaticallyImplyLeading: false,
      leading: widget.question == null ? cancelButton : SharedWidgets.backButton(),
      leadingWidth: widget.question == null ? 70 : 50,
      actions: [uploadButton],
    );
  }

  PreferredSize get defaultAppBar {
    return PreferredSize(
      preferredSize: Size.fromHeight(MediaQuery.of(context).padding.top + (Platform.isIOS ? 44.0 : 64)),
      child: AppBar(
        backgroundColor: CustomColors.blue,
        automaticallyImplyLeading: false,
        leading: widget.question == null
            ? cancelButton
            : SharedWidgets.backButton(),
        leadingWidth: widget.question == null ? 70 : 50,
        actions: [uploadButton],
        bottom: widget.question == null ? PreferredSize(
          preferredSize: const Size.fromHeight(44.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedOpacity(
                opacity: _type == QuestionType.plain ? 1.0 : 0.5,
                duration: _animationDuration,
                child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: CustomColors.blue),
                    child: const Text(
                      Strings.plainQuestion,
                      style: SharedWidgets.tabBarTitleStyle,
                    ),
                    onPressed: () => setState(() => _type = QuestionType.plain)),
              ),
              const SizedBox(width: 20),
              AnimatedOpacity(
                opacity: _type == QuestionType.poll ? 1.0 : 0.5,
                duration: _animationDuration,
                child: TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: CustomColors.blue),
                    child: const Text(
                      Strings.pollQuestion,
                      style: SharedWidgets.tabBarTitleStyle,
                    ),
                    onPressed: () => setState(() => _type = QuestionType.poll)),
              ),
            ],
          ),
        ) : null,
      ),
    );
  }

  Widget get selectedTag {
    final tag = widget.question?.tags?.first;
    if (tag == null) return Container();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Row(
        children: [
          lockIcon,
          const SizedBox(width: 5),
          SharedWidgets.singleTag(tag: tag, height: 21)
        ],
      ),
    );
  }

  Widget get tagSelector {
    return GetBuilder<PostingService>(
      init: _postingService,
      builder: (controller) {
        return SizedBox(
          width: Get.width,
          height: tagSelectorHeight,
          child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.postingTags.length,
              itemBuilder: (BuildContext context, int index) {
                final hex = controller.postingTags[index].color ??= Constants.defaultTagColor;
                return Padding(
                  // side margin for items at each end
                  padding: EdgeInsets.only(
                      left: index == 0 ? defaultPadding - 4 : 0,
                      right: index == controller.postingTags.length - 1
                          ? defaultPadding - 4
                          : 0),
                  child: GestureDetector(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 4),
                      child: Container(
                          decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(
                                  Radius.circular(tagSelectorHeight / 2)),
                              color: Utilities.hexToColor(hex).withOpacity(
                                  controller.selectedTag != null &&
                                          controller.selectedTag ==
                                              controller.postingTags[index]
                                      ? 1.0
                                      : 0.2)),
                          child: Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(controller.postingTags[index].name,
                                  textAlign: TextAlign.center,
                                  style: tagTextStyle),
                            ),
                          )),
                    ),
                    onTap: () => _postingService.onTapTag(index),
                  ),
                );
              }),
        );
      },
    );
  }

  Widget get tagGuide {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: const [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            color: CustomColors.greyDark,
            size: 21,
          ),
          SizedBox(width: 5),
          Text(
            Strings.tagGuide,
            style: guideStyle,
          ),
        ],
      ),
    );
  }

  Widget get pollOptionGuide {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          widget.question == null
              ? const Icon(
                  CupertinoIcons.exclamationmark_circle_fill,
                  color: CustomColors.greyDark,
                  size: 21,
                )
              : lockIcon,
          const SizedBox(width: 5),
          Text(
            widget.question == null
                ? Strings.pollOptionGuide
                : Strings.optionEditingNotAllowed,
            style: guideStyle,
          ),
        ],
      ),
    );
  }

  Widget get tagSection {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 20),
          title,
          const SizedBox(height: 10),
          widget.question == null ? tagSelector : selectedTag,
          const SizedBox(height: 10),
          if (widget.question == null)
            tagGuide,
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget get titleTextField {
    return Focus(
      onFocusChange: (focused) => setState(() => _titleFocused = focused),
      child: TextField(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.only(left: 20, top: 15, bottom: 15),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: ' ' + Strings.titleHint,
            hintStyle: SharedWidgets.hintTextStyle,
            prefixIcon: widget.question != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 20, right: 3),
                    child: lockIcon,
                  )
                : null,
            prefixIconConstraints: widget.question != null
                ? const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(maxWidth: 50),
            suffixIcon: AnimatedOpacity(
              opacity: _titleFocused && _titleController.text.isNotEmpty ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IconButton(
                icon: const Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _titleController.clear()),
              ),
            ),
          ),
          controller: _titleController,
          enabled: widget.question == null,
          maxLines: null,
          maxLength: maxTitleLength,
          style: SharedWidgets.textFieldStyle,
          cursorColor: CustomColors.blue,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          buildCounter: (_, {required int currentLength, maxLength, required isFocused}) {
            return Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Container(
                  height: 13,
                  alignment: Alignment.bottomRight,
                  child: Text(
                      currentLength.toString() +
                          '/' +
                          (maxTitleLength.toString()),
                      style: currentLength < maxTitleLength
                          ? counterTextStylePlain
                          : counterTextStyleWarning)),
            );
          }),
    );
  }

  Widget get contentTextField {
    return Focus(
      onFocusChange: (focused) => setState(() => _contentFocused = focused),
      child: TextField(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.only(left: 20, top: 15, bottom: 15),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: ' ' + Strings.contentHint,
            hintStyle: SharedWidgets.hintTextStyle,
            suffixIconConstraints: const BoxConstraints(maxWidth: 50),
            suffixIcon: AnimatedOpacity(
              opacity: _contentFocused && _contentController.text.isNotEmpty ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IconButton(
                icon: const Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _contentController.clear()),
              ),
            ),
          ),
          focusNode: _contentFocusNode,
          controller: _contentController,
          maxLength: maxContentLength,
          maxLines: null,
          style: SharedWidgets.textFieldStyle,
          cursorColor: CustomColors.blue,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (content) {
            setState(() {});
            if (widget.question != null) {
              widget.question!.text = content;
            }
          },
          buildCounter: (_, {required int currentLength, maxLength, required isFocused}) {
            return Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Container(
                  height: 13,
                  alignment: Alignment.bottomRight,
                  child: Text(
                      currentLength.toString() +
                          '/' +
                          (maxContentLength.toString()),
                      style: currentLength < maxContentLength
                          ? counterTextStylePlain
                          : counterTextStyleWarning),
              ),
            );
          }
      ),
    );
  }

  Widget get pollEditor {
    return GetBuilder<PostingService>(
        init: _postingService,
        builder: (controller) {
          final poll = widget.question == null ? controller.poll : widget.question!.poll;
          if (poll == null) return Container();

          return Column(
            children: [
              pollOptionGuide,
              const SizedBox(height: 20),
              ListView.separated(
                  separatorBuilder: (_, __) => const SizedBox(height: 20),
                  itemCount: poll.options.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 30),
                  itemBuilder: (context, index) {
                    return PollOptionItem(
                      key: ValueKey(poll.options[index].id),
                      index: index,
                      option: poll.options[index],
                      controller: controller,
                      editable: widget.question == null,
                    );
                  }),
              if (widget.question == null)
                GestureDetector(
                  onTap: () => controller.addPollOption(),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    color: Colors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.add,
                          size: 23,
                          color: Colors.grey,
                        ),
                        Text(
                          Strings.newOption,
                          style: newOptionStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (widget.question == null) {
                    controller.onTapAllowMulti();
                  } else {
                    setState(() {
                      widget.question!.poll!.allowMulti = !widget.question!.poll!.allowMulti;
                    });
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        Strings.allowMultiChoice,
                        style: allowMultiStyle,
                      ),
                      Theme(
                        data: ThemeData(
                          unselectedWidgetColor: CustomColors.greyDark,
                        ),
                        child: Checkbox(
                            activeColor: CustomColors.greyDark,
                            shape: const CircleBorder(),
                            checkColor: Colors.white,
                            value: widget.question == null
                                ? controller.poll.allowMulti
                                : widget.question!.poll?.allowMulti,
                            onChanged: (bool? _) {
                              if (widget.question == null) {
                                controller.onTapAllowMulti();
                              } else {
                                setState(() => widget.question!.poll!.allowMulti = !widget.question!.poll!.allowMulti);
                              }
                            }),
                      ),
                    ],
                  ),
                ),
              )
            ],
          );
        });
  }

  Widget get addImageButton {
    return Column(
      children: [
        GestureDetector(
          child: Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              color: Colors.white,
            ),
            child: const Center(
                child: Icon(
              CupertinoIcons.add,
              color: Colors.grey,
              size: 45,
            )),
          ),
          onTap: () => _addImage(hasRemove: false),
        ),
        const SizedBox(height: 5),
        const Text(
          Strings.addImage,
          style: addImageStyle,
        )
      ],
    );
  }

  Widget memoryImage(Uint8List imageBytes){
    return Padding(
      padding: const EdgeInsets.only(
        left: 20,
        top: 10,
        right: 20,
        bottom: 20,
      ),
      child: GestureDetector(
        onTap: () => _addImage(hasRemove: true),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: Get.width,
            child: Image.memory(
              imageBytes,
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ),
    );
  }

  Widget get imageSection {
    return GetBuilder<PostingService>(
        init: _postingService,
        builder: (controller) {
          return widget.question == null
              ? controller.imageBytes == null
                  ? addImageButton
                  : memoryImage(controller.imageBytes!)
              : (widget.question!.imageUrls == null || widget.question!.imageUrls!.isEmpty) && controller.imageBytes == null
                  ? addImageButton
                  : controller.imageBytes != null
                      ? memoryImage(controller.imageBytes!)
                      : Padding(
                          padding: const EdgeInsets.only(
                            left: defaultPadding,
                            top: 10,
                            right: defaultPadding,
                            bottom: 40,
                          ),
                          child: GestureDetector(
                            onTap: () => _addImage(hasRemove: true),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                  imageUrl: widget.question?.imageUrls?.first ?? '',
                                  fit: BoxFit.cover,
                                  width: Get.width - defaultPadding * 2,
                                  errorWidget: (_, __, ___) {
                                    return const Icon(
                                      CupertinoIcons.question,
                                      size: 25,
                                      color: Colors.grey,
                                    );
                                  },
                                  progressIndicatorBuilder: (_, __, ___) {
                                    return SharedWidgets.imagePlaceholderLogoGrey(width: Get.width - defaultPadding * 2);
                                  }),
                            ),
                          ),
                        );
        });
  }

  @override
  void initState() {
    super.initState();
    _postingService = Get.put(PostingService(), tag: 'posting');
    _type = widget.question == null
        ? QuestionType.plain
        : widget.question!.poll == null
            ? QuestionType.plain
            : QuestionType.poll;

    if (widget.question != null) {
      _titleController.text = widget.question!.title ?? widget.question!.text;
      _contentController.text = widget.question!.text;
      _postingService.selectedTag = widget.question!.tags?.first;
    } else {
      _postingService.fetchQuestionTags();
    }
  }

  @override
  void dispose() {
    Get.delete<PostingService>(tag: 'posting');
    _postingService.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        if (widget.question != null && widget.question!.poll == null) {
          _contentFocusNode.requestFocus();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: CustomColors.superLightGrey1,
          appBar: widget.question == null ? defaultAppBar : editingAppBar,
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    tagSection,
                    const SizedBox(height: 30),
                    imageSection,
                    const SizedBox(height: 20),
                    titleTextField,
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                        duration: _animationDuration,
                        child: _type == QuestionType.plain
                            ? contentTextField
                            : pollEditor),
                    const SizedBox(height: 30),
                    SizedBox(height: MediaQuery.of(context).padding.bottom),
                  ],
                ),
              ),
              if (_isUploading)
                uploadingIndicator,
            ],
          ),
        ),
      ),
    );
  }

  void _postQuestion() async {
    if (_isUploading) return;
    FocusScope.of(context).unfocus();

    final isValid = _postingService.validateUserInput(
      isEditing: widget.question != null,
      type: _type,
      title: _titleController.text,
      content: _contentController.text,
    );
    if (!isValid) return;

    setState(() => _isUploading = true);

    if (widget.question == null) {
      final post = await _postingService.postQuestion(
        type: _type,
        title: _titleController.text,
        content: _contentController.text,
      );

      SharedWidgets.showSnackBar(
        Strings.postingCompleteTitle,
        Strings.postingCompleteContent,
        duration: 1,
      );

      Future.delayed(const Duration(seconds: 1), () {
        Get.until((route) => Get.currentRoute == '/home');
        Get.to(() => QuestionPage(
          question: post,
          triggeredFrom: TriggeredFrom.community,
        ));
      });
    } else {
      widget.question!.text = _contentController.text;
      final question = await _postingService.updateQuestion(question: widget.question!);
      SharedWidgets.showSnackBar(Strings.editCompleteTitle, '');
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pop(context, question);
      });
    }

    setState(() => _isUploading = false);
  }

  void _addImage({bool? hasRemove = false}) {
    List<Widget> actions = [
      ListTile(
        title: const Center(
          child: Text(
            Strings.takePhoto,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          MediaController.to.updateAccessStatus().then((_) {
            MediaController.to.isAllAccessGranted ? _presentCameraView() : _presentPermissionPage(isCamera: true);
          });
          Navigator.pop(context);
        },
      ),
      ListTile(
        title: const Center(
          child: Text(
            Strings.browseAlbum,
            style: SharedWidgets.modalBottomSheetActionTitleStyle,
          ),
        ),
        onTap: () {
          MediaController.to.updateAccessStatus().then((_) {
            MediaController.to.isAllAccessGranted
                ? _presentAssetPicker()
                : _presentPermissionPage(isCamera: false);
          });
          Navigator.pop(context);
        },
      ),
      if (hasRemove!)
        ListTile(
          title: const Center(
            child: Text(
              Strings.deleteShort,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            PostingService.to.imageBytes = null;
            PostingService.to.update();
            setState(() {
              widget.question!.images = null;
              widget.question!.imageUrls = null;
            });
          },
        ),
    ];

    final actionsInterspersed = intersperse(const Divider(height: 0), actions);

    showModalBottomSheet(
        elevation: 10,
        context: context,
        isDismissible: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(10),
          ),
        ),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        builder: (context) {
          return Wrap(
            children: [
              const SizedBox(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Center(
                      child: Text(
                        Strings.addImage,
                        style: SharedWidgets.modalBottomSheetTitleStyle,
                        textAlign: TextAlign.left,
                      )),
                ),
              ),
              const Divider(height: 0),
              ...actionsInterspersed,
              const Divider(height: 0),
              SizedBox(height: MediaQuery.of(context).padding.bottom)
            ],
          );
        });
  }

  void _presentPermissionPage({required bool isCamera}) async {
    bool granted = await Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const PermissionPage(),
      ),
    );

    if (granted) {
      if (isCamera) {
        Future.delayed(const Duration(milliseconds: presentationDelay), () {
          _presentCameraView();
        });
      } else {
        Future.delayed(const Duration(milliseconds: presentationDelay), () {
          _presentAssetPicker();
        });
      }
    }
  }

  void _presentAssetPicker() async {
    if (Platform.isIOS) {
      final XFile? image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 30
      );

      if (image == null) return;
      MediaController.to.cropImage(isProfile: false, path: image.path).then((cropped) async {
        final bytes = await cropped?.readAsBytes();
        if (bytes != null) {
          PostingService.to.imageBytes = bytes;
          PostingService.to.update();
        }
      });
    } else {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => const AssetPicker(triggerPage: TriggerPage.posting),
        ),
      );
    }
  }

  void _presentCameraView() async {
    Navigator.push(
      context,
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const CameraScreen(),
      ),
    );
  }
}