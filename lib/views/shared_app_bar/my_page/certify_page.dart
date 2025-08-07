import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../strings.dart';
import 'package:flint/constants.dart' as Constants;
// UI
import 'package:flint/views/web_view_page.dart';
// Controllers
import '../../../theme/colors.dart';
import '../../posting/asset_picker.dart';
import '../../shared_widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flint/controllers/certify_page_controller.dart';
import '../../../controllers/media_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:keyboard_utils/widgets.dart'; // KeyboardAware


class CertifyPage extends StatefulWidget {
  final bool isMine;
  final int userId;
  final String? nickname;

  const CertifyPage({
    Key? key,
    required this.isMine,
    required this.userId,
    this.nickname
  }) : super(key: key);

  @override
  _CertifyPageState createState() => _CertifyPageState();
}

class _CertifyPageState extends State<CertifyPage> {
  static const double _sidePadding = 30;
  static const double _itemSpacing = 10;
  static const _animationDuration = Duration(milliseconds: 400);
  final _itemSize = (Get.width - _sidePadding * 2 - _itemSpacing * 3) / 4;
  final _controller = Get.put<CertifyPageController>(CertifyPageController());
  final _textEditingController = TextEditingController();
  bool _showActivityIndicator = false;

  static const itemTitleStyle = TextStyle(
    height: 1.1,
    color: CustomColors.blue,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const overlayTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const agreementTitle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const linkStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const instructionStyleBold = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const instructionStylePlain = TextStyle(
    color: Colors.grey,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const textFieldBorder = UnderlineInputBorder(
    borderSide: BorderSide(color: CustomColors.blue),
  );


  Widget get title {
    String title;
    if (widget.isMine) {
      title = Strings.certTitle;
    } else {
      title = '${widget.nickname}\n${Strings.certTitleSuffix}';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
          title,
          style: SharedWidgets.sectionTitleStyleWhite
      ),
    );
  }

  Widget get subtitle {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: GetBuilder<CertifyPageController>(
        builder: (controller) {
          final certifiedItems = controller.certItems.where((item) => item.status == CertStatus.CERTIFIED.name);
          return Text(
              widget.isMine
                    ? Strings.certSubtitle
                    : '${Strings.certCountPrefix} ${certifiedItems.length}${Strings.certCountSuffix}',
                style: SharedWidgets.sectionSubtitleStyleWhite);
        },
      )
    );
  }

  /// Only for CertStatus.SUBMITTED &  CertStatus.DENIED
  Widget itemOverlay(CertStatus status) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: const BorderRadius.all(
              Radius.circular(10.0),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SharedWidgets.avatarIcon(
                backgroundColor: Colors.white,
                imageSize: 25,
                iconSize: 42,
                imagePath: status == CertStatus.SUBMITTED
                    ? 'assets/images/submitted.png'
                    : 'assets/images/denied.png',
              ),
              const SizedBox(height: 2),
              Text(
                status == CertStatus.SUBMITTED
                    ? Strings.submitted
                    : Strings.denied,
                style: overlayTitleStyle,
                textAlign: TextAlign.center,
              )
            ],
          ),
        )
      ],
    );
  }

  Widget certItem(int index) {
    final certItem = _controller.certItems[index];
    final opacity = certItem.status == CertStatus.CERTIFIED.name ? 1.0 : 0.5;
    IconData? cornerIcon;
    Color? cornerIconColor;
    if (widget.isMine) {
      if (certItem.status == CertStatus.NONE.name) {
        cornerIcon = CupertinoIcons.plus_circle_fill;
        cornerIconColor = CustomColors.blue;
      } else if (certItem.status == CertStatus.CERTIFIED.name) {
        cornerIcon = CupertinoIcons.minus_circle_fill;
        cornerIconColor = CustomColors.greyDark;
      }
    }

    return GestureDetector(
      onTap: () => _onTapItem(index),
      child: Container(
        width: _itemSize,
        height: _itemSize,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(opacity),
          borderRadius: const BorderRadius.all(
            Radius.circular(10.0),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CachedNetworkImage(
                    imageUrl: certItem.icon ?? '',
                    fit: BoxFit.cover,
                    width: _itemSize * 0.45,
                    height: _itemSize * 0.45,
                    progressIndicatorBuilder: (_, __, ___) {
                      return SharedWidgets.imagePlaceholder(size: 35);
                    }),
                const SizedBox(height: 2),
                Text(
                  certItem.status == CertStatus.CERTIFIED.name
                      ? certItem.data ?? '-'
                      : certItem.title ?? '-',
                  style: itemTitleStyle,
                  textAlign: TextAlign.center,
                )
              ],
            ),
            if (cornerIcon != null)
              Positioned(
                  top: 1,
                  right: 1,
                  child: Icon(cornerIcon, color: cornerIconColor, size: 20)),
            if (widget.isMine && certItem.status == CertStatus.SUBMITTED.name)
              itemOverlay(CertStatus.SUBMITTED),
            if (widget.isMine && certItem.status == CertStatus.DENIED.name)
              itemOverlay(CertStatus.DENIED),
          ],
        ),
      ),
    );
  }

  Widget get certItems {
    return GetBuilder<CertifyPageController>(
        builder: (controller) =>
            Wrap(
              spacing: _itemSpacing,
              runSpacing: _itemSpacing,
              children: List.generate(
                  _controller.certItems.length, (index) => certItem(index), growable: false),
            ));
  }

  Widget get moreComingNotice {
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/images/certify.png',
            fit: BoxFit.fitWidth,
            width: 40,
          ),
          const SizedBox(height: 10),
          const Text(
            Strings.moreComingNotice,
            style: SharedWidgets.sectionSubtitleStyleWhite,
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget get textField {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _textEditingController,
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.only(right: 5, bottom: 6),
            border: textFieldBorder,
            enabledBorder: textFieldBorder,
            focusedBorder: textFieldBorder,
            hintText: Strings.descriptionHint,
            hintStyle: SharedWidgets.popupSubtitleStyle,
            suffixIconConstraints: BoxConstraints(
              maxWidth: 20,
              maxHeight: 20,
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 7),
              child: Icon(
                  CupertinoIcons.checkmark_alt_circle,
                  color: CustomColors.blue,
                  size: 20),
            )),
        style: SharedWidgets.textFieldTextStyleDark,
        cursorColor: CustomColors.blue,
        textCapitalization: TextCapitalization.sentences,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller.fetchCertItems(userId: widget.userId);
  }

  @override
  void dispose() {
    _controller.certItems.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            elevation: 0,
            actions: [
              SharedWidgets.closeButton(isWhite: true)
            ]),
        body: Stack(
          children: [
            Image.asset(
              'assets/images/splash_bg.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        subtitle,
                        certItems,
                        const Spacer(),
                        moreComingNotice,
                        const SizedBox(height: 60)
                      ],
                    ),
                    if (_showActivityIndicator)
                      SharedWidgets.rotatingBallActivityIndicator
                  ],
                ),
              ),
            ),
          ],
        )
    );
  }

  void _onTapItem(int index) async {
    if (!widget.isMine || _showActivityIndicator) return;

    final statusString = _controller.certItems[index].status;
    CertStatus? status;
    if (statusString == CertStatus.NONE.name) {
      status = CertStatus.NONE;
    } else if (statusString == CertStatus.SUBMITTED.name) {
      status = CertStatus.SUBMITTED;
    } else if (statusString == CertStatus.CERTIFIED.name) {
      status = CertStatus.CERTIFIED;
    } else if (statusString == CertStatus.DENIED.name) {
      status = CertStatus.DENIED;
    }
    if (status == null) return;

    switch (status) {
      case CertStatus.NONE:
      case CertStatus.DENIED:
        _showCertPopup(index: index, status: status);
        break;

      case CertStatus.SUBMITTED:
      case CertStatus.CERTIFIED:

      final actions = [
        ListTile(
          title: const Center(
            child: Text(
              Strings.confirmDelete,
              style: SharedWidgets.modalBottomSheetActionTitleStyle,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            _controller.cancelCert(certId: _controller.certItems[index].id, userId: widget.userId);
          },
        ),
      ];

      SharedWidgets.showModalBottomActionSheet(
          title: status == CertStatus.SUBMITTED
              ? Strings.evaluatingTitle
              : Strings.deleteCertTitle,
          actions: actions,
          context: context);
        break;
    }
  }

  /// Param status should be either of NONE or DENIED
  void _showCertPopup({required int index, required CertStatus status}) {
    Vibrate.feedback(FeedbackType.warning);
    CertifyPageController.to.policyAgreed = false;
    CertifyPageController.to.imageBytes = null;
    CertifyPageController.to.imagePath = null;
    CertifyPageController.to.update();
    _textEditingController.clear();

    final buttons = [
      GetBuilder<CertifyPageController>(builder: (controller) {
        return KeyboardAware(
          builder: (context, config) {
            return AnimatedOpacity(
              duration: _animationDuration,
              opacity: config.isKeyboardOpen ? 0.0 : 1.0,
              child: SharedWidgets.popupButton(
                  title: Strings.send,
                  color: !controller.policyAgreed || controller.imageBytes == null
                      ? CustomColors.blue.withOpacity(0.5)
                      : CustomColors.blue,
                  onPressed: () async {
                    if (controller.imageBytes == null || controller.imagePath == null) {
                      SharedWidgets.showSnackBar(Strings.wait, Strings.fileNotFound);
                      return;
                    }
                    if (!controller.policyAgreed) {
                      SharedWidgets.showSnackBar(Strings.wait, Strings.shouldAgree);
                      return;
                    }

                    Navigator.pop(context);
                    setState(() => _showActivityIndicator = true);

                    final url = await controller.uploadImage();
                    await controller.requestCert(
                        userId: widget.userId,
                        certId: controller.certItems[index].id,
                        url: url,
                        description: _textEditingController.text);
                    setState(() => _showActivityIndicator = false);
                  }),
            );
          }
        );
      }),
      if (status == CertStatus.NONE)
        KeyboardAware(builder: (context, config) {
          return AnimatedOpacity(
            duration: _animationDuration,
            opacity: config.isKeyboardOpen ? 0.0 : 1.0,
            child: SharedWidgets.closePopupButton(
                context: context, title: Strings.cancel),
          );
        }),
      if (status == CertStatus.DENIED)
        KeyboardAware(builder: (context, config) {
          return AnimatedOpacity(
            duration: _animationDuration,
            opacity: config.isKeyboardOpen ? 0.0 : 1.0,
            child: SharedWidgets.popupButton(
                title: Strings.cancelCert,
                color: CustomColors.greyDark,
                onPressed: () {
                  Navigator.pop(context);
                  _controller.cancelCert(
                      certId: _controller.certItems[index].id,
                      userId: widget.userId);
                }),
          );
        }),
    ];

    final requiredDocument = _controller.certItems[index].document;
    final title = status == CertStatus.NONE
        ? Strings.certPopupTitle
        : Strings.deniedPopupTitle;
    final requiredDocs = '${Strings.requiredDocs}$requiredDocument';
    final rejectionReason = '${Strings.denyReason}${_controller.certItems[index].reason}';
    const instruction = Strings.certPopupInstruction;

    // final instruction = status == CertStatus.NONE
    //     ? '${Strings.requiredDocs}$requiredDocument\n${Strings.certPopupInstruction}'
    //     : '${Strings.denyReason}${_controller.certItems[index].reason}\n${Strings.requiredDocs}$requiredDocument';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.symmetric(vertical: 10),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        title: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            title,
            style: SharedWidgets.popupTitleStyle,
          ),
        ),
        content: GetBuilder<CertifyPageController>(builder: (controller) {
            return SizedBox(
              width: Get.width - 40,
              height: 420,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Center(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              // Should update state inside StatefulBuilder widget
                              onTap: () async {
                                await MediaController.to.updatePhotosPermission();
                                if (!MediaController.to.isPhotoAccessGranted) return;

                                if (Platform.isIOS) {
                                  final XFile? image = await ImagePicker().pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 25
                                  );
                                  if (image == null) return;
                                  controller.imageBytes = await image.readAsBytes();
                                  controller.imagePath = image.path;
                                  controller.update();
                                }
                                else {
                                  Navigator.of(context).push(CupertinoPageRoute(
                                    fullscreenDialog: true,
                                    builder: (context) => const AssetPicker(
                                      triggerPage: TriggerPage.certify,
                                    ),
                                  ));
                                }
                              },
                              child: controller.imageBytes == null
                                  ? Image.asset(
                                      'assets/images/upload_file.png',
                                      fit: BoxFit.cover,
                                    )
                                  : Image.memory(
                                      controller.imageBytes!,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        ),
                        if (controller.imageBytes != null)
                          Positioned(
                            top: -10,
                            right: -10,
                            child: IconButton(
                              iconSize: 23,
                              color: Colors.white,
                              icon: const Icon(
                                CupertinoIcons.xmark_circle_fill,
                                color: Colors.black45,
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                controller.imageBytes = null;
                                controller.imagePath = null;
                                controller.update();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  textField,
                  const SizedBox(height: 20),
                  status == CertStatus.NONE
                      ? Text(
                          requiredDocs,
                          style: instructionStyleBold,
                        )
                      : Text(
                          rejectionReason,
                          style: instructionStyleBold,
                        ),
                  status == CertStatus.NONE
                      ? const Text(
                          Strings.certPopupInstruction,
                          style: instructionStylePlain,
                        )
                      : Text(
                          requiredDocs,
                          style: instructionStylePlain,
                        ),
                  const Spacer(),
                  KeyboardAware(builder: (context, config) {
                    return AnimatedOpacity(
                      duration: _animationDuration,
                      opacity: config.isKeyboardOpen ? 0.0 : 1.0,
                      child: SizedBox(
                        height: 20,
                        child: Row(
                          children: [
                            Theme(
                              data: ThemeData(
                                unselectedWidgetColor: Colors.grey,
                              ),
                              child: Checkbox(
                                  activeColor: CustomColors.blue,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: const CircleBorder(),
                                  checkColor: Colors.white,
                                  value: controller.policyAgreed,
                                  onChanged: (bool? newValue) {
                                    HapticFeedback.selectionClick();
                                    controller.policyAgreed = newValue ?? false;
                                    controller.update();
                                  }
                              ),
                            ),
                            const Text(
                                Strings.agreementDisclaimer,
                                style: agreementTitle
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  KeyboardAware(builder: (context, config) {
                    return AnimatedOpacity(
                      duration: _animationDuration,
                      opacity: config.isKeyboardOpen ? 0.0 : 1.0,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 40),
                        child: GestureDetector(
                          onTap: () => _presentAgreement(),
                          child: const Text(
                              Strings.seeAgreement,
                              style: linkStyle
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
        actions: buttons,
      ),
    );
  }

  void _presentAgreement() {
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => const WebViewPage(
          title: Strings.privacyPolicyAgreement,
          url: Constants.certAgreementUrl,
        ),
      ),
    );
  }
}
