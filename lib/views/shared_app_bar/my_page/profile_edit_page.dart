import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flint/strings.dart';
import '../../../models/profile_edit_sheet_data.dart';
import '../../../utilities.dart';
import 'package:flint/constants.dart' as Constants;
// UI
import '../../web_view_page.dart';
import '../../posting/asset_picker.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/views/intro/tag_selection_page.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/controllers/media_controller.dart';
import '../../../controllers/profile_image_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';


enum InputType {
  education,
  region,
  bloodType
}

class ProfileEditPage extends StatefulWidget {
  final bool isIntro;
  final bool showBackButton;

  const ProfileEditPage({
    Key? key,
    required this.isIntro,
    required this.showBackButton,
  }) : super(key: key);

  @override
  _ProfileEditPageState createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  static const animationDuration = Duration(milliseconds: 300);
  static const double sidePadding = 20;
  static const double tagSelectorHeight = 34;
  static const double imageSelectorHeight = 80;
  static const double tagHeight = 30;
  static const int minNicknameLength = 3;
  static const int maxNicknameLength = 8;
  static const int maxImageCount = 6;
  static const int minIntroductionLength = 30;
  static const int maxIntroductionLength = 500;
  static const aspectRatio = CropAspectRatio(ratioX: 1.0, ratioY: 1.0);
  final imageWidth = (Get.width - 80 - 2) / 3;
  // TODO: Update this Regex when publishes to the global market
  /// Korean, English, and digits only. No special characters.
  final _validCharacters = RegExp(r'^[ㄱ-ㅎ가-힣a-zA-Z0-9]+$');
  final _nicknameTextEditingController = TextEditingController();
  final _heightTextEditingController = TextEditingController();
  final _educationTextEditingController = TextEditingController();
  final _regionTextEditingController = TextEditingController();
  final _bloodTypeTextEditingController = TextEditingController();
  final _introductionTextEditingController = TextEditingController();
  final _profileImageScrollController = ScrollController();
  final _textFieldScrollController = ScrollController();
  bool _showActivityIndicator = false;
  bool _showImageGuide = false;

  static const titleTextStyleNarrow = TextStyle(
      fontSize: 17,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500,
      letterSpacing: -0.5
  );

  static const titleTextStyle = TextStyle(
      fontSize: 17,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500
  );

  static const guideStyle = TextStyle(
      fontSize: 15,
      color: Colors.white60,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const tagTextStyle = TextStyle(
    height: 1.1,
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const captionStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const imageGuideTitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 23,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const imageGuideStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const textFieldTextStyle = TextStyle(
      fontSize: 15,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const hintTextStyle = TextStyle(
    color: Colors.white54,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const counterTextStylePlain = TextStyle(
    height: 1.1,
    color: Colors.white60,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const counterTextStyleWarning = TextStyle(
    height: 1.1,
    color: Colors.red,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const introductionGuideStyle = TextStyle(
      fontSize: 14,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const disclaimerStyle = TextStyle(
      fontSize: 13,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const linkTextStyle = TextStyle(
    fontSize: 13,
    color: Colors.white,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.underline,
  );

  static const nicknameTextFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(
          color: Colors.white,
          width: 1.5)
  );

  final introductionTextFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: const BorderSide(
          width: 1.5,
          style: BorderStyle.solid,
          color: Colors.white
      )
  );

  Widget get lockIcon {
    return const Padding(
      padding: EdgeInsets.only(right: 5, top: 2),
      child: Icon(
        Icons.lock,
        color: Colors.white,
        size: 16,
      ),
    );
  }

  Widget get headline {
    return SizedBox(
      width: Get.width - 40,
      height: 90,
      child: Row(
        children: [
          if (widget.isIntro)
            Image.asset(
              'assets/images/edit_profile.png',
              fit: BoxFit.fitHeight,
              height: 40,
            ),
          if (widget.isIntro)
            const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 4),
                GestureDetector(
                  onTap: () => setState(() => _showImageGuide = !_showImageGuide),
                  child: Row(
                    children: [
                      Text(
                          widget.isIntro
                              ? Strings.introProfileTitle
                              : Strings.editProfileTitle,
                          textAlign: TextAlign.start,
                          style: titleTextStyleNarrow
                      ),
                      const SizedBox(width: 5),
                      const Padding(
                        padding: EdgeInsets.only(top: 2.5),
                        child: Icon(
                            Icons.info,
                            color: Colors.white,
                            size: 21),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(Strings.editProfileSubtitle,
                    textAlign: TextAlign.start,
                    style: SharedWidgets.subTitleTextStyle),
                const Spacer(flex: 5),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget profileImage({required int index, required String url, required bool selected}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Stack(
        children: [
          // To ignore avatarProfileImage's GestureDetector
          AbsorbPointer(
              child: SharedWidgets.avatarProfileImage(
                user: UserInfoService.to.user.value,
                size: imageSelectorHeight,
                imageUrl: url
              )),
          if (selected)
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                    width: imageSelectorHeight,
                    height: imageSelectorHeight,
                    decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                            width: selected ? 2 : 0,
                            color: CustomColors.purpleLight)),
                    ),
                Container(
                    width: 40,
                    height: 18,
                    decoration: BoxDecoration(
                        color: CustomColors.purpleLight,
                        borderRadius: BorderRadius.circular(9)),
                    child: const Center(
                      child: Text(
                        Strings.represent,
                        style: TextStyle(
                          height: 1.0,
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: 'NotoSansKR',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )),
              ],
            ),
          Positioned(
            top: -8,
            right: -3,
            child: SizedBox(
              width: 30,
              height: 30,
              child: IconButton(
                icon: const Icon(
                  CupertinoIcons.xmark_circle_fill,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => _onTapDelete(index),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget get imageSelector {
    return SizedBox(
      height: imageSelectorHeight,
      width: double.infinity,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 5),
            child: SizedBox(
              width: imageSelectorHeight,
              height: imageSelectorHeight,
              child: ElevatedButton(
                onPressed: () => _onTapNewImage(),
                style: ElevatedButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: Colors.white,
                ),
                child: const Icon(
                  CupertinoIcons.add,
                  color: Colors.black26,
                  size: 30,
                ),
              ),
            ),
          ),
          SizedBox(
            width: Get.width - imageSelectorHeight - 25,
            height: imageSelectorHeight,
            child: Theme(
              data: Theme.of(context).copyWith(
                canvasColor: Colors.transparent,
                shadowColor: Colors.white12,
              ),
              child: ReorderableListView.builder(
                padding: const EdgeInsets.only(right: 15),
                scrollController: _profileImageScrollController,
                scrollDirection: Axis.horizontal,
                onReorder: _onReorder,
                itemCount: UserInfoService.to.user.value.profileImageList.length,
                itemBuilder: (context, index) {
                  final image = UserInfoService.to.user.value.profileImageList[index];

                  return GestureDetector(
                      key: ValueKey(image.src),
                      onTap: () => _onTapImage(index),
                      child: profileImage(
                          index: index,
                          url: image.imageUrl ?? '',
                          selected: image.represent
                      )
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get nickname {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!widget.isIntro)
                lockIcon,
              const Text(
                  Strings.nicknameTitle,
                  style: titleTextStyle
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
              Strings.nicknameSubtitle,
              style: SharedWidgets.subTitleTextStyle
          ),
          SizedBox(
            width: double.infinity,
            height: 65,
            child: ValueListenableBuilder(
                  valueListenable: _nicknameTextEditingController,
                  builder: (context, TextEditingValue value, __) {
                    return TextField(
                      enabled: widget.isIntro,
                      cursorColor: Colors.white,
                      controller: _nicknameTextEditingController,
                      decoration: const InputDecoration(
                          hintText: Strings.nicknameHint,
                          hintStyle: hintTextStyle,
                          border: nicknameTextFieldBorder,
                          enabledBorder: nicknameTextFieldBorder,
                          disabledBorder: nicknameTextFieldBorder,
                          focusedBorder: nicknameTextFieldBorder),
                      style: textFieldTextStyle,
                      maxLength: maxNicknameLength,
                      buildCounter: (_,
                              {required int currentLength,
                              maxLength,
                              required isFocused}) =>
                          Container(
                              height: 13,
                              alignment: Alignment.center,
                              child: Text(
                                  currentLength.toString() +
                                      '/' +
                                      (maxNicknameLength.toString()),
                                  style: currentLength < maxNicknameLength
                                      ? counterTextStylePlain
                                      : counterTextStyleWarning)),
                    );
                  })),
        ],
      ),
    );
  }

  Widget get height {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  if (!widget.isIntro)
                    lockIcon,
                  const Text(
                      Strings.height,
                      style: titleTextStyle
                  ),
                ],
              ),
              const Spacer(),
              Text(
                  Strings.heightUnit,
                  style: SharedWidgets.subTitleTextStyle
              ),
            ],
          ),
          SizedBox(
              width: double.infinity,
              height: 65,
              child: ValueListenableBuilder(
                  valueListenable: _heightTextEditingController,
                  builder: (context, TextEditingValue value, __) {
                    return TextField(
                      enabled: UserInfoService.to.user.value.height == null,
                      cursorColor: Colors.white,
                      controller: _heightTextEditingController,
                      decoration: const InputDecoration(
                          border: nicknameTextFieldBorder,
                          enabledBorder: nicknameTextFieldBorder,
                          disabledBorder: nicknameTextFieldBorder,
                          focusedBorder: nicknameTextFieldBorder),
                      style: textFieldTextStyle,
                      keyboardType: TextInputType.number,
                    );
                  })),
        ],
      ),
    );
  }

  Widget bottomSheetInput(InputType type) {
    String title = '';
    TextEditingController? controller;

    switch(type) {
      case InputType.education:
        title = Strings.education;
        controller = _educationTextEditingController;
        break;
      case InputType.region:
        title = Strings.region;
        controller = _regionTextEditingController;
        break;
      case InputType.bloodType:
        title = Strings.bloodType;
        controller = _bloodTypeTextEditingController;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!widget.isIntro)
                lockIcon,
              Text(
                  title,
                  style: titleTextStyle
              ),
            ],
          ),
          Stack(
            children: [
              SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ValueListenableBuilder(
                      valueListenable: _heightTextEditingController,
                      builder: (context, TextEditingValue value, __) {
                        return TextField(
                          enabled: false,
                          cursorColor: Colors.white,
                          controller: controller,
                          decoration: const InputDecoration(
                              hintText: Strings.select,
                              hintStyle: hintTextStyle,
                              border: nicknameTextFieldBorder,
                              enabledBorder: nicknameTextFieldBorder,
                              disabledBorder: nicknameTextFieldBorder,
                              focusedBorder: nicknameTextFieldBorder),
                          style: textFieldTextStyle,
                        );
                      })),
              if (widget.isIntro || controller.text.isEmpty)
                GestureDetector(
                  onTap: () => _onTapTextField(type),
                  child: Container(
                    color: Colors.transparent,
                    width: double.infinity,
                    height: 50,
                  ),
                )
            ],
          ),
        ],
      ),
    );
  }

  Widget get introduction {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
              Strings.introductionTitle,
              style: titleTextStyle
          ),
          const Text(
              Strings.introductionGuide,
              style: guideStyle
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 120,
            child: Scrollbar(
              controller: _textFieldScrollController,
              child: TextField(
                scrollController: _textFieldScrollController,
                maxLines: 5,
                cursorColor: Colors.white,
                controller: _introductionTextEditingController,
                decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    border: introductionTextFieldBorder,
                    enabledBorder: introductionTextFieldBorder,
                    focusedBorder: introductionTextFieldBorder),
                style: textFieldTextStyle,
                maxLength: maxIntroductionLength,
                onChanged: (_) => setState(() {}),
                buildCounter: (_, {required int currentLength, maxLength, required isFocused}) =>
                    Row(
                      children: [
                        const Text(
                            Strings.introductionHint,
                            style: guideStyle
                        ),
                        const Spacer(),
                        Container(
                            height: 13,
                            alignment: Alignment.center,
                            child: Text(
                                currentLength.toString() + '/' + maxIntroductionLength.toString(),
                                style: minIntroductionLength <= currentLength && currentLength < maxIntroductionLength
                                    ? counterTextStylePlain
                                    : counterTextStyleWarning)),
                      ],
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get tagSelector {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
              Strings.tagSelectorTitle,
              style: titleTextStyle
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: tagSelectorHeight,
          child: Row(
            children: [
              Obx(() => Expanded(
                child: ListView.separated(
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: UserInfoService.to.user.value.tags.length,
                    itemBuilder: (BuildContext context, int index) {
                      final hex = UserInfoService.to.user.value.tags[index].color ??= Constants.defaultTagColor;
                      return Align(
                        child: Container(
                            height: tagHeight,
                            decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(Radius.circular(tagHeight / 2)),
                                color: Utilities.hexToColor(hex)
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Center(
                                child: Text(
                                    UserInfoService.to.user.value.tags[index].name,
                                    textAlign: TextAlign.center, style: tagTextStyle
                                ),
                              ),
                            )),
                      );
                    }),
              )),
              Padding(
                padding: const EdgeInsets.only(left: 5, right: 20),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  iconSize: 32,
                  color: Colors.black.withOpacity(0.6),
                  icon: const Icon(CupertinoIcons.plus_circle_fill),
                  onPressed: () => Get.to(() => const TagSelectionPage(showBackButton: true, isIntro: false)),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget get saveButton {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        children: [
          SharedWidgets.textButton(
              widget.isIntro ? Strings.confirm : Strings.save,
              CustomColors.purpleLight,
              Colors.white,
              _onTapConfirm),
          const SizedBox(height: 10),
          privacyPolicyDisclaimer,
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget get backgroundDimmer {
    return AnimatedSwitcher(
      duration: animationDuration,
      child: _showImageGuide
          ? Container(color: Colors.black.withOpacity(0.5))
          : Container(),
    );
  }

  Widget imageGuideImage({required String image, required String caption}) {
    return SizedBox(
      width: imageWidth,
      height: imageWidth*1.5,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(
            image,
            fit: BoxFit.fitWidth,
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            style: captionStyle,
          ),
        ],
      ),
    );
  }

  Widget imageGuideText(String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: imageGuideStyle,
        ),
        const Divider(
          thickness: 1,
          height: 10,
          color: CustomColors.lightGrey
        ),
      ],
    );
  }

  Widget get imageGuide {
    return AnimatedSwitcher(
        duration: animationDuration,
        child: _showImageGuide
            ? Center(
                child: Container(
                  width: Get.width - 40,
                  height: 445,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(
                      Radius.circular(10.0),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              Strings.imageGuideTitle,
                              style: imageGuideTitleStyle,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                imageGuideImage(
                                    image: 'assets/images/profile_example_1.png',
                                    caption: Strings.imageGuideCaption1),
                                imageGuideImage(
                                    image: 'assets/images/profile_example_2.png',
                                    caption: Strings.imageGuideCaption2),
                                imageGuideImage(
                                    image: 'assets/images/profile_example_3.png',
                                    caption: Strings.imageGuideCaption3),
                              ],
                            ),
                            const SizedBox(height: 10),
                            imageGuideText(Strings.imageGuide1),
                            imageGuideText(Strings.imageGuide2),
                            imageGuideText(Strings.imageGuide3),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          iconSize: 22,
                          color: CustomColors.greyDark,
                          icon: const Icon(CupertinoIcons.xmark_circle_fill),
                          onPressed: () {
                            setState(() => _showImageGuide = false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : IgnorePointer(child: Container()));
  }

  Widget introductionGuideItem({required int index, required bool recommended}) {
    String content = '';
    if (recommended) {
      switch(index) {
        case 0:
          content = Strings.introductionRecommended0;
          break;
        case 1:
          content = Strings.introductionRecommended1;
          break;
        case 2:
          content = Strings.introductionRecommended2;
          break;
        case 3:
          content = Strings.introductionRecommended3;
          break;
      }
    } else {
      switch(index) {
        case 0:
          content = Strings.introductionNotRecommended0;
          break;
        case 1:
          content = Strings.introductionNotRecommended1;
          break;
        case 2:
          content = Strings.introductionNotRecommended2;
          break;
        case 3:
          content = Strings.introductionNotRecommended3;
          break;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        children: [
          Icon(
            recommended ? Icons.check_circle : Icons.cancel,
            color: recommended ? CustomColors.navy : Colors.white,
            size: 18,
          ),
          const SizedBox(width: 5),
          Text(
            content,
            style: introductionGuideStyle,
          ),
        ],
      ),
    );
  }

  Widget introductionGuide({required bool recommended}) {
    String title = recommended
        ? Strings.introductionRecommendedTitle
        : Strings.introductionNotRecommendedTitle;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: titleTextStyle,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 124,
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: const BorderRadius.all(Radius.circular(8.0))
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  introductionGuideItem(index: 0, recommended: recommended),
                  introductionGuideItem(index: 1, recommended: recommended),
                  introductionGuideItem(index: 2, recommended: recommended),
                  introductionGuideItem(index: 3, recommended: recommended),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get privacyPolicyDisclaimer {
    return RichText(
        textAlign: TextAlign.center,
        text: TextSpan(children: [
          const TextSpan(
            text: Strings.privacyDisclaimerPrefix,
            style: disclaimerStyle,
          ),
          TextSpan(
              text: Strings.privacyPolicy,
              style: linkTextStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      fullscreenDialog: true,
                      builder: (context) => const WebViewPage(title: Strings.privacyPolicy, url: Constants.privacyPolicyUrl),
                    ),
                  );
                }),
          const TextSpan(
            text: Strings.privacyDisclaimerSuffix,
            style: disclaimerStyle,
          ),
        ]));
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isIntro) {
      _nicknameTextEditingController.text = UserInfoService.to.user.value.nickname ?? '';
      _introductionTextEditingController.text = UserInfoService.to.user.value.introduction ?? '';
      _heightTextEditingController.text =
          UserInfoService.to.user.value.height != null
              ? UserInfoService.to.user.value.height.toString()
              : '';
      _educationTextEditingController.text = UserInfoService.to.user.value.education ?? '';
      _regionTextEditingController.text = UserInfoService.to.user.value.region ?? '';
      _bloodTypeTextEditingController.text = UserInfoService.to.user.value.bloodType ?? '';
    }

    _forceSelectImage();
  }

  @override
  void dispose() {
    _profileImageScrollController.dispose();
    _textFieldScrollController.dispose();
    _nicknameTextEditingController.dispose();
    _heightTextEditingController.dispose();
    _educationTextEditingController.dispose();
    _regionTextEditingController.dispose();
    _bloodTypeTextEditingController.dispose();
    _introductionTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _showImageGuide = false);
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: WillPopScope(
        onWillPop: () async {
          if (Platform.isIOS) {
            return true;
          } else {
            if (!widget.isIntro
                && UserInfoService.to.user.value.height != null
                && UserInfoService.to.user.value.education != null
                && UserInfoService.to.user.value.region != null
                && UserInfoService.to.user.value.bloodType != null) {
              return true;
            }
            return false;
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              elevation: 0,
              leading: widget.showBackButton
                  ? Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: SharedWidgets.backButton(),
                    )
                  : null,
              actions: [
                if (!widget.isIntro
                    && UserInfoService.to.user.value.height != null
                    && UserInfoService.to.user.value.education != null
                    && UserInfoService.to.user.value.region != null
                    && UserInfoService.to.user.value.bloodType != null)
                  SharedWidgets.closeButton(isWhite: true)
              ]),
          body: Stack(
            children: [
              Image.asset(
                widget.isIntro
                    ? 'assets/images/edit_profile_bg.png'
                    : 'assets/images/splash_bg.png',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              SafeArea(
                  child: SingleChildScrollView(
                    child: SizedBox(
                  height: widget.isIntro
                      ? Platform.isIOS
                          ? 1530
                          : 1570
                      : 1650,
                  child: Column(
                        children: [
                          const SizedBox(height: 10),
                          headline,
                          const SizedBox(height: 10),
                          imageSelector,
                          const SizedBox(height: 40),
                          nickname,
                          const SizedBox(height: 30),
                          height,
                          const SizedBox(height: 30),
                          bottomSheetInput(InputType.education),
                          const SizedBox(height: 30),
                          bottomSheetInput(InputType.region),
                          const SizedBox(height: 30),
                          bottomSheetInput(InputType.bloodType),
                          const SizedBox(height: 30),
                          introduction,
                          const SizedBox(height: 30),
                          introductionGuide(recommended: false),
                          const SizedBox(height: 10),
                          introductionGuide(recommended: true),
                          const SizedBox(height: 30),
                          if (!widget.isIntro)
                            tagSelector,
                          if (!widget.isIntro)
                            const SizedBox(height: 30),
                          saveButton,
                        ],
                      ),
                    ),
                  )),
              backgroundDimmer,
              imageGuide,
              if (_showActivityIndicator)
                SharedWidgets.rotatingBallActivityIndicator
            ],
          ),
        ),
      ),
    );
  }

  void _onTapTextField(InputType type) {
    String title = '';
    Iterable<ListTile> actions = [];

    switch(type) {
      case InputType.education:
        title = Strings.education;
        actions = ProfileEditSheetData.educations.map((item) {
          return ListTile(
            title: Center(
              child: Text(
                item,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _educationTextEditingController.text = item;
            },
          );
        });
        break;

      case InputType.region:
        title = Strings.region;
        actions = ProfileEditSheetData.regions.map((item) {
          return ListTile(
            title: Center(
              child: Text(
                item,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _regionTextEditingController.text = item;
            },
          );
        });
        break;

      case InputType.bloodType:
        title = Strings.bloodType;
        actions = ProfileEditSheetData.bloodTypes.map((item) {
          return ListTile(
            title: Center(
              child: Text(
                item,
                style: SharedWidgets.modalBottomSheetActionTitleStyle,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _bloodTypeTextEditingController.text = item;
            },
          );
        });
        break;
    }

    SharedWidgets.showModalBottomActionSheet(
        title: title,
        actions: actions.toList(growable: false),
        context: context);
  }

  /// Returns true if valid
  bool _validateUserInput() {
    if (_nicknameTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.nicknameEmpty);
      return false;
    } else if (_nicknameTextEditingController.text.length < minNicknameLength) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.nicknameTooShort);
      return false;
    } else if (_nicknameTextEditingController.text.contains(' ')) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.nicknameHasWhiteSpace);
      return false;
    } else if (!_validCharacters.hasMatch(_nicknameTextEditingController.text.removeAllWhitespace)) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.nicknameFormatNowAllowed);
      return false;
    } else if (_introductionTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.introductionEmpty);
      return false;
    } else if (_introductionTextEditingController.text.length < minIntroductionLength) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.introductionTooShort);
      return false;
    } else if (UserInfoService.to.user.value.profileImageList.length < 2) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.moreImageNeeded);
      return false;
    } else if (_heightTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.heightEmpty);
      return false;
    } else if (_educationTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.educationEmpty);
      return false;
    } else if (_regionTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.regionEmpty);
      return false;
    } else if (_bloodTypeTextEditingController.text.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.bloodTypeEmpty);
      return false;
    } else if (int.parse(_heightTextEditingController.text) > 220 || int.parse(_heightTextEditingController.text) < 120) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.checkHeight);
      return false;
    }
    return true;
  }

  void _onReorder(int oldIndex, int newIndex) {
    HapticFeedback.lightImpact();

    // reorderables package doesn't need this but ReorderableListView needs this
    // https://api.flutter.dev/flutter/material/ReorderableListView-class.html
    if (oldIndex < newIndex) newIndex -= 1;

    setState(() {
      final image = UserInfoService.to.user.value.profileImageList.removeAt(oldIndex);
      UserInfoService.to.user.value.profileImageList.insert(newIndex, image);
    });

    for (int i = 0; i < UserInfoService.to.user.value.profileImageList.length; i++) {
      UserInfoService.to.user.value.profileImageList[i].order = i;
    }

    UserInfoService.to.updateUserInfo();
  }

  void _onTapNewImage() async {
    if (_showActivityIndicator) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.uploadingProfileImage);
      return;
    }

    if (UserInfoService.to.user.value.profileImageList.length >= maxImageCount) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.imageLimitReached);
      return;
    }

    await MediaController.to.updatePhotosPermission();
    if (!MediaController.to.isPhotoAccessGranted) return;

    if (Platform.isIOS) {
      final XFile? image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 30
      );

      if (image == null) return;
      MediaController.to.cropImage(isProfile: true, path: image.path, aspectRatio: aspectRatio).then((croppedFile) async {
        if (croppedFile != null) {
          final bytes = await croppedFile.readAsBytes();
          _uploadProfileImage(bytes);
        }
      });
    } else {
      MediaController.to.uploadCompleteListener = _onUploadComplete;
      Navigator.of(context).push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => const AssetPicker(triggerPage: TriggerPage.profile),
          )
      );
    }
  }

  void _uploadProfileImage(Uint8List imageBytes) async {
    setState(() => _showActivityIndicator = true);
    final controller = Get.put<ProfileImageController>(ProfileImageController());
    final key = await controller.uploadImage(imageBytes: imageBytes);
    _onUploadComplete(key);
  }

  void _onUploadComplete(String key) async {
    final image = ProfileImage(
        order: UserInfoService.to.user.value.profileImageList.length,
        represent: false,
        src: key
    );

    setState(() {
      UserInfoService.to.user.value.profileImageList.add(image);
    });

    _forceSelectImage();
    await UserInfoService.to.updateUserInfo();
    setState(() => _showActivityIndicator = false);

    _profileImageScrollController.jumpTo(_profileImageScrollController.position.maxScrollExtent);
  }

  void _onTapImage(int index) {
    HapticFeedback.selectionClick();
    final found = UserInfoService.to.user.value.profileImageList.firstWhereOrNull((image) => image.represent);
    setState(() {
      if (found != null) {
        found.represent = false;
      }
      UserInfoService.to.user.value.profileImageList[index].represent = true;
    });

    UserInfoService.to.updateUserInfo();
  }

  void _forceSelectImage() {
    final found = UserInfoService.to.user.value.profileImageList.firstWhereOrNull((image) => image.represent);
    if (found == null && UserInfoService.to.user.value.profileImageList.isNotEmpty) {
      setState(() {
        UserInfoService.to.user.value.profileImageList.first.represent = true;
      });
    }
  }

  void _onTapDelete(int index) {
    setState(() => UserInfoService.to.user.value.profileImageList.removeAt(index));
    _forceSelectImage();
    UserInfoService.to.updateUserInfo();
  }


  /// Profile image related operations are saved real time without confirm
  void _overrideUserData() {
    UserInfoService.to.user.value.nickname = _nicknameTextEditingController.text;
    UserInfoService.to.user.value.introduction = _introductionTextEditingController.text;
    UserInfoService.to.user.value.height = int.parse(_heightTextEditingController.text);
    UserInfoService.to.user.value.education = _educationTextEditingController.text;
    UserInfoService.to.user.value.region = _regionTextEditingController.text;
    UserInfoService.to.user.value.bloodType = _bloodTypeTextEditingController.text;
  }

  void _onTapConfirm() async {
    if (_validateUserInput()) {
      setState(() => _showActivityIndicator = true);

      _overrideUserData();
      final success = await UserInfoService.to.updateUserInfo()
          .catchError((Object obj) {
            SharedWidgets.showServerErrorMessage(obj);
          }).whenComplete(() {
            setState(() => _showActivityIndicator = false);
          });

      if (success) {
        if (widget.isIntro) {
          Get.to(() => TagSelectionPage(showBackButton: true, isIntro: widget.isIntro));
        } else {
          Get.back();
        }
      }
    }
  }
}
