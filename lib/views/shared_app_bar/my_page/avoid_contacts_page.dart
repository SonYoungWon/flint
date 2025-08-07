import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../controllers/settings_controller.dart';
import '../../../services/user_info_service.dart';
import '../../../strings.dart';
import '../../../theme/colors.dart';
import '../../shared_widgets.dart';
import 'package:flint/constants.dart' as Constants;
import '../../web_view_page.dart';
import 'package:get/get.dart';


class AvoidContactsPage extends StatefulWidget {
  const AvoidContactsPage({Key? key}) : super(key: key);

  @override
  State<AvoidContactsPage> createState() => _AvoidContactsPageState();
}

class _AvoidContactsPageState extends State<AvoidContactsPage> {
  final _settingsController = Get.put(SettingsController());
  bool _avoidContactsActivated = false;
  bool _showActivityIndicator = false;

  static const titleStyle = TextStyle(
    fontSize: 20,
    color: CustomColors.greyDark,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const contentStyle = TextStyle(
    fontSize: 16,
    color: Colors.black,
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

  static const buttonTextStyle = TextStyle(
      fontSize: 15,
      color: Colors.white,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500
  );


  Widget get activateButton {
    return SizedBox(
      width: Get.width - 40,
      height: 44,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(22))),
          foregroundColor: Colors.white,
          backgroundColor: CustomColors.blue,
          textStyle: buttonTextStyle,
        ),
        onPressed: _onAccept,
        child: const Text(Strings.activateShareContact),
      ),
    );
  }

  Widget get turnOffButton {
    return SizedBox(
      width: Get.width - 40,
      height: 44,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(22))),
          foregroundColor: Colors.white,
          backgroundColor: CustomColors.blue,
          textStyle: buttonTextStyle,
        ),
        onPressed: _onTurnOff,
        child: const Text(Strings.turnOffAvoidContacts),
      ),
    );
  }

  Widget get decorationImage {
    return Image.asset(
      "assets/images/contact_list.png",
      height: 220,
      width: 220,
    );
  }
  
  Widget get privacyPolicy {
    return  RichText(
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
        ]));
  }

  Widget get deactivatedScreen {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Text(
          Strings.avoidContactsDescription,
          style: contentStyle,
        ),
        const Spacer(),
        activateButton,
        const SizedBox(height: 20),
        privacyPolicy,
        const SizedBox(height: 40),
      ],
    );
  }

  Widget get activatedScreen {
    return Column(
      children: [
        const SizedBox(height: 30),
        const Text(
          Strings.avoidContactsActivated,
          style: titleStyle,
        ),
        const SizedBox(height: 10),
        const Text(
          Strings.avoidContactsActivatedDescription,
          style: contentStyle,
        ),
        const Spacer(),
        decorationImage,
        const SizedBox(height: 5),
        turnOffButton,
        const SizedBox(height: 20),
        privacyPolicy,
        const SizedBox(height: 40),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _avoidContactsActivated = UserInfoService.to.user.value.avoidContacts ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: SharedWidgets.gradientDecoration),
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          Strings.avoidContacts,
          style: SharedWidgets.pageTitleStyle,
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SharedWidgets.backButton(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Stack(
            children: [
              _avoidContactsActivated
                  ? activatedScreen
                  : deactivatedScreen,
              if (_showActivityIndicator)
                SharedWidgets.rotatingBallActivityIndicator
            ],
          ),
        ),
      ),
    );
  }

  void _onAccept() async {
    final granted = await _settingsController
        .requestContactsPermission();
    if (granted) {
      setState(() => _showActivityIndicator = true);

      await _settingsController.collectUserContacts();
      final success = await UserInfoService.to.updateUserInfo();
      setState(() => _showActivityIndicator = false);
      if (success) {
        setState(() => _avoidContactsActivated = true);
      }
    } else {
      _showChangeSettingPopup();
      _settingsController.clearContacts();
      setState(() => _avoidContactsActivated = false);
    }
  }

  void _onTurnOff() async {
    setState(() => _showActivityIndicator = true);

    _settingsController.clearContacts();
    UserInfoService.to.user.value.avoidContacts = false;
    await UserInfoService.to.updateUserInfo();

    SharedWidgets.showSnackBar(Strings.success, Strings.avoidContactsDeactivated);

    setState(() {
      _avoidContactsActivated = false;
      _showActivityIndicator = false;
    });

    setState(() => _avoidContactsActivated = false);
    setState(() => _showActivityIndicator = false);
  }

  void _showChangeSettingPopup() {
    final buttons = [
      SharedWidgets.popupButton(
        title: Strings.openSettings,
        color: CustomColors.warning,
        onPressed: () async {
          Navigator.pop(context);
          openAppSettings();
        },
      ),
      SharedWidgets.closePopupButton(
        context: context,
        title: Strings.cancel,
      ),
    ];
    SharedWidgets.showDefaultPopup(
        type: DefaultPopupType.changeContactSetting,
        buttons: buttons
    );
  }
}
