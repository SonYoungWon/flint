import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/invite_page_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../services/remote_config_service.dart';
import '../../../strings.dart';
import '../../../theme/colors.dart';
import '../../shared_widgets.dart';

class InvitePage extends StatefulWidget {
  const InvitePage({
    Key? key,
  }) : super(key: key);

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> {
  bool _showActivityIndicator = false;

  static const titleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const guideStyle = TextStyle(
    color: CustomColors.grey,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const codeStyle = TextStyle(
    color: CustomColors.grey,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  Widget get shareButton {
    return SharedWidgets.textButton(Strings.shareInviteLink, Colors.white,
        CustomColors.purpleLight, _onTapShare);
  }

  @override
  void initState() {
    super.initState();
    InvitePageController.to.generateInviteCode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            flexibleSpace:
                Container(decoration: SharedWidgets.gradientDecoration),
            automaticallyImplyLeading: false,
            elevation: 0,
            title: const Text(
              Strings.inviteFriend,
              style: SharedWidgets.pageTitleStyle,
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: SharedWidgets.backButton(),
            )),
        body: SafeArea(
          child: Center(
            child: Stack(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      const Text(Strings.inviteCode, style: titleStyle),
                      const SizedBox(height: 10),
                      Text(
                          '${Strings.inviteGuidePrefix} ${RemoteConfigService.to.remoteConfig.getInt(Constants.freeStoneRecommendation)}${Strings.inviteGuideSuffix}',
                          style: guideStyle),
                      const SizedBox(height: 20),
                      GetBuilder<InvitePageController>(
                          init: InvitePageController.to,
                          global: false,
                          builder: (controller) => GestureDetector(
                                onTap: () => _onTapCode(),
                                child: Container(
                                  width: Get.width - 40,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10)),
                                    border: Border.all(
                                        color: CustomColors.purple, width: 2),
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const SizedBox(width: 40),
                                        Text(
                                            controller.inviteCode ??
                                                Strings.generatingCode,
                                            style: codeStyle),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10),
                                          child: Icon(CupertinoIcons.doc_on_doc,
                                              size: 24,
                                              color: CustomColors.purple),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                      const Spacer(),
                      shareButton,
                      const SizedBox(height: 10),
                      const Text(Strings.inviteInstruction, style: guideStyle),
                    ],
                  ),
                ),
                if (_showActivityIndicator)
                  SharedWidgets.rotatingBallActivityIndicator,
              ],
            ),
          ),
        ));
  }

  void _onTapShare() async {
    if (InvitePageController.to.inviteCode == null) {
      SharedWidgets.showSnackBar(Strings.codeNotReady, '');
      return;
    }

    setState(() => _showActivityIndicator = true);
    await InvitePageController.to.shareCode();
    setState(() => _showActivityIndicator = false);
  }

  void _onTapCode() {
    if (InvitePageController.to.inviteCode == null) {
      SharedWidgets.showSnackBar(Strings.codeNotReady, '');
      return;
    }

    Clipboard.setData(
            ClipboardData(text: InvitePageController.to.inviteCode ?? ''))
        .then((_) {
      SharedWidgets.showBottomSnackBar(
          title: Strings.codeCopied, context: context);
    });
  }
}
