import 'package:flint/controllers/profile_mission_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../strings.dart';
import 'package:flint/constants.dart' as Constants;
// UI
import '../../shared_widgets.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_app_bar/my_page/profile_edit_page.dart';
import 'package:flint/views/shared_app_bar/my_page/certify_page.dart';
// Controllers
import 'package:flint/services/user_info_service.dart';
import '../../../services/remote_config_service.dart';
// External packages
import 'package:get/get.dart';
import 'package:focus_detector/focus_detector.dart';


class ProfileMissionPage extends StatefulWidget {
  const ProfileMissionPage({Key? key}) : super(key: key);

  @override
  State<ProfileMissionPage> createState() => _ProfileMissionPageState();
}

class _ProfileMissionPageState extends State<ProfileMissionPage> {
  final _controller = ProfileMissionController.to;


  static const missionTitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
    letterSpacing: -0.5,
  );

  static const tipStyle = TextStyle(
    color: Colors.grey,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const buttonStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const stoneAMountStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const guideStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );


  Widget missionButton({required MissionType type}) {
    final int stoneAmount;
    final String title;
    bool showTip = false;

    switch (type) {
      case MissionType.PHOTO:
        stoneAmount = RemoteConfigService.to.remoteConfig.getInt(Constants.stoneCompensationPhotoKey);
        title = Strings.missionTitlePhoto;
        showTip = true;
        break;

      case MissionType.INTRODUCTION:
        stoneAmount = RemoteConfigService.to.remoteConfig.getInt(Constants.stoneCompensationIntroductionKey);
        title = Strings.missionTitleIntroduction;
        showTip = true;
        break;

      case MissionType.CERTIFICATION:
        stoneAmount = RemoteConfigService.to.remoteConfig.getInt(Constants.stoneCompensationCertKey);
        title = Strings.missionTitleCert;
        break;

      case MissionType.ALL_CLEAR:
        stoneAmount = RemoteConfigService.to.remoteConfig.getInt(Constants.stoneCompensationAllClearKey);
        title = Strings.missionTitleAllClear;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: missionTitleStyle,
                  maxLines: 2,
                ),
                if (showTip)
                  GestureDetector(
                    onTap: () => _onTapTip(type: type),
                    child: Row(
                      children: const [
                        Icon(
                          CupertinoIcons.info,
                          size: 17,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 5),
                        Text(
                          Strings.parksTip,
                          style: tipStyle,
                          maxLines: 2,
                        )
                      ],
                    ),
                  ),
              ],
            ),
          ),
          GetBuilder<ProfileMissionController>(
              init: _controller,
              builder: (controller) {
                String title = '';
                Color color = CustomColors.blue;
                double opacity = 1.0;
                bool received = false;

                switch (type) {
                  case MissionType.PHOTO:
                    if (controller.missionState.photoState == MissionStates.NONE.name) {
                      title = Strings.apply;
                      color = CustomColors.blue;
                    } else if (controller.missionState.photoState == MissionStates.CLEARED.name) {
                      title = Strings.claim;
                      color = CustomColors.pink;
                    } else if (controller.missionState.photoState == MissionStates.RECEIVED.name) {
                      title = Strings.clear;
                      color = Colors.grey;
                      received = true;
                    }
                    break;

                  case MissionType.INTRODUCTION:
                    if (controller.missionState.introductionState == MissionStates.NONE.name) {
                      title = Strings.apply;
                      color = CustomColors.blue;
                    } else if (controller.missionState.introductionState == MissionStates.CLEARED.name) {
                      title = Strings.claim;
                      color = CustomColors.pink;
                    } else if (controller.missionState.introductionState == MissionStates.RECEIVED.name) {
                      title = Strings.clear;
                      color = Colors.grey;
                      received = true;
                    }
                    break;

                  case MissionType.CERTIFICATION:
                    if (controller.missionState.certState == MissionStates.NONE.name) {
                      title = Strings.apply;
                      color = CustomColors.blue;
                    } else if (controller.missionState.certState == MissionStates.CLEARED.name) {
                      title = Strings.claim;
                      color = CustomColors.pink;
                    } else if (controller.missionState.certState == MissionStates.RECEIVED.name) {
                      title = Strings.clear;
                      color = Colors.grey;
                      received = true;
                    }
                    break;

                  case MissionType.ALL_CLEAR:
                    if (controller.missionState.clearAllState == MissionStates.NONE.name) {
                      title = Strings.claim;
                      color = CustomColors.pink;
                      opacity = 0.3;
                    } else if (controller.missionState.clearAllState == MissionStates.CLEARED.name) {
                      title = Strings.claim;
                      color = CustomColors.pink;
                    } else if (controller.missionState.clearAllState == MissionStates.RECEIVED.name) {
                      title = Strings.clear;
                      color = Colors.grey;
                      received = true;
                    }
                    break;
                }

                return SizedBox(
                  width: 140,
                  height: 44,
                  child: Opacity(
                    opacity: opacity,
                    child: ElevatedButton(
                      onPressed: () {
                        switch (type) {
                          case MissionType.PHOTO:
                            if (controller.missionState.photoState ==
                                MissionStates.NONE.name) {
                              Navigator.of(context).push(
                                CupertinoPageRoute(
                                  fullscreenDialog: true,
                                  builder: (context) => const ProfileEditPage(
                                      isIntro: false, showBackButton: false),
                                ),
                              );
                            } else if (controller.missionState.photoState ==
                                MissionStates.CLEARED.name) {
                              _controller.claimStone(
                                  missionType: MissionType.PHOTO.name);
                            } else if (controller.missionState.photoState ==
                                MissionStates.RECEIVED.name) {
                              SharedWidgets.showSnackBar(
                                  Strings.missionCleared, '');
                            }
                            break;

                          case MissionType.INTRODUCTION:
                            if (controller.missionState.introductionState ==
                                MissionStates.NONE.name) {
                              Navigator.of(context).push(
                                CupertinoPageRoute(
                                  fullscreenDialog: true,
                                  builder: (context) => const ProfileEditPage(
                                      isIntro: false, showBackButton: false),
                                ),
                              );
                            } else if (controller
                                    .missionState.introductionState ==
                                MissionStates.CLEARED.name) {
                              _controller.claimStone(
                                  missionType: MissionType.INTRODUCTION.name);
                            } else if (controller
                                    .missionState.introductionState ==
                                MissionStates.RECEIVED.name) {
                              SharedWidgets.showSnackBar(
                                  Strings.missionCleared, '');
                            }
                            break;

                          case MissionType.CERTIFICATION:
                            if (controller.missionState.certState ==
                                MissionStates.NONE.name) {
                              Navigator.of(context).push(
                                CupertinoPageRoute(
                                  fullscreenDialog: true,
                                  builder: (context) => CertifyPage(
                                      isMine: true,
                                      userId:
                                          UserInfoService.to.user.value.id!),
                                ),
                              );
                            } else if (controller.missionState.certState ==
                                MissionStates.CLEARED.name) {
                              _controller.claimStone(
                                  missionType: MissionType.CERTIFICATION.name);
                            } else if (controller.missionState.certState ==
                                MissionStates.RECEIVED.name) {
                              SharedWidgets.showSnackBar(
                                  Strings.missionCleared, '');
                            }
                            break;

                          case MissionType.ALL_CLEAR:
                            if (controller.missionState.clearAllState ==
                                MissionStates.NONE.name) {
                              SharedWidgets.showSnackBar(
                                  Strings.wait, Strings.notAllCleared);
                            } else if (controller.missionState.clearAllState ==
                                MissionStates.CLEARED.name) {
                              _controller.claimStone(
                                  missionType: MissionType.ALL_CLEAR.name);
                            } else if (controller.missionState.clearAllState ==
                                MissionStates.RECEIVED.name) {
                              SharedWidgets.showSnackBar(
                                  Strings.missionCleared, '');
                            }
                            break;
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5))),
                        backgroundColor: color,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: buttonStyle,
                          ),
                          if (!received)
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Colors.white,
                                    ),
                                    borderRadius: const BorderRadius.all(Radius.circular(20))),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 7),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset('assets/images/stone.png',
                                          fit: BoxFit.fitWidth, width: 20),
                                      const SizedBox(width: 2),
                                      Text(
                                        '+$stoneAmount',
                                        style: stoneAMountStyle,
                                      ),
                                    ],
                                  ),
                                )),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
        ],
      ),
    );
  }

  Widget get profileMission {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Image.asset(
            'assets/images/profile_mission_header.png',
            width: Get.width,
          ),
          const SizedBox(height: 20),
          missionButton(type: MissionType.PHOTO),
          missionButton(type: MissionType.INTRODUCTION),
          missionButton(type: MissionType.CERTIFICATION),
          missionButton(type: MissionType.ALL_CLEAR),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller.checkMissionState();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        _controller.checkMissionState();
      },
      child: Scaffold(
        backgroundColor: CustomColors.superLightGrey1,
        body: Stack(
          children: [
            profileMission,
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Align(
                  alignment: Alignment.topRight,
                  child: SharedWidgets.closeButton(isWhite: true),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _onTapTip({required MissionType type}) {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.confirm,
        color: CustomColors.blue,
        fullSized: true,
        onPressed: () => Navigator.pop(context),
      ),
    ];

    if (type == MissionType.PHOTO) {
      SharedWidgets.showDefaultPopup(
          type: DefaultPopupType.photoTip,
          buttons: buttons,
          barrierDismissible: true
      );
    } else if (type == MissionType.INTRODUCTION) {
      SharedWidgets.showDefaultPopup(
          type: DefaultPopupType.introductionTip,
          buttons: buttons,
          barrierDismissible: true
      );
    }
  }
}
