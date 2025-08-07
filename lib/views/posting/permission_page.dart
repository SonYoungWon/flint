import 'package:flint/controllers/media_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../strings.dart';
import 'dart:io';
import '../../theme/colors.dart';
import '../web_view_page.dart';
import 'package:flint/constants.dart' as Constants;


class PermissionPage extends StatelessWidget {
  const PermissionPage({Key? key}) : super(key: key);

  static const _titleTextStyle = TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500);

  static const _subtitleTextStyle = TextStyle(
      color: Colors.grey,
      fontSize: 16,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  static const _requiredTextStyle = TextStyle(
      color: Colors.blueAccent,
      fontSize: 16,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400);

  static const _grantedTextStyle = TextStyle(
    color: Colors.grey,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const infoTextStyle = TextStyle(
      height: 1.6,
      fontSize: 14,
      color: CustomColors.greyDark,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const linkTextStyle = TextStyle(
    height: 1.6,
    fontSize: 14,
    color: CustomColors.greyDark,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.underline,
  );


  @override
  Widget build(BuildContext context) {
    return GetBuilder<MediaController>(
      builder: (controller) => FocusDetector(
        onFocusGained: () => controller.updateAccessStatus(),
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: IconButton(
                  iconSize: 24,
                  color: Colors.white,
                  icon: const Icon(CupertinoIcons.xmark),
                  onPressed: () => Navigator.pop(context, controller.isAllAccessGranted),
                ),
              )
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    Strings.permissionTitle,
                    style: _titleTextStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    Strings.permissionSubtitle,
                    style: _subtitleTextStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 100),
                  TextButton(
                      child: Text(
                          controller.isCameraAccessGranted
                              ? Strings.cameraAccessGranted
                              : Strings.cameraAccessRequired,
                          style: controller.isCameraAccessGranted
                              ? _grantedTextStyle
                              : _requiredTextStyle),
                      onPressed: () {
                        if (controller.isCameraAccessGranted) {
                          openAppSettings();
                        } else {
                          controller.requestAccess(type: AccessRequestType.camera).then((_) {
                            if (controller.isAllAccessGranted) {
                              Navigator.pop(context, controller.isAllAccessGranted);
                            }
                          });
                        }
                      }
                  ),
                  const SizedBox(height: 10),
                  if (Platform.isIOS)
                    TextButton(
                    child: Text(
                        controller.isPhotoAccessGranted
                            ? Strings.photoAccessGranted
                            : Strings.photoAccessRequired,
                        style: controller.isPhotoAccessGranted
                            ? _grantedTextStyle
                            : _requiredTextStyle),
                    onPressed: () {
                      if (controller.isPhotoAccessGranted) {
                        openAppSettings();
                      } else {
                        controller.requestAccess(type: AccessRequestType.photo).then((_) {
                          if (controller.isAllAccessGranted) {
                            Navigator.pop(context, controller.isAllAccessGranted);
                          }
                        });
                      }
                    },
                  ),
                  const Spacer(),
                  RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(children: [
                        const TextSpan(
                          text: Strings.contactsDisclaimerPrefix,
                          style: infoTextStyle,
                        ),
                        TextSpan(
                            text: Strings.privacyPolicy,
                            style: linkTextStyle,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(context).push(
                                  CupertinoPageRoute(
                                    fullscreenDialog: true,
                                    builder: (context) => const WebViewPage(
                                        title: Strings.privacyPolicy,
                                        url: Constants.privacyPolicyUrl),
                                  ),
                                );
                              }),
                      ]))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
