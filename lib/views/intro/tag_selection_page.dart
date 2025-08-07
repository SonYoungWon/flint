import 'package:flutter/material.dart';
import 'package:flint/strings.dart';
import 'package:get/get.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/services/user_info_service.dart';
import '../../../theme/colors.dart';


class TagSelectionPage extends StatelessWidget {
  final bool showBackButton;
  final bool isIntro;

  const TagSelectionPage({
    Key? key,
    required this.showBackButton,
    required this.isIntro,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserInfoService.to.fetchAvailableTags(isIntro: isIntro);
    });

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          elevation: 0,
          leading: showBackButton
              ? Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: SharedWidgets.backButton(),
                )
              : null,
      ),
      body: Stack(
        children: [
          Image.asset(
            'assets/images/interest_selection_bg.png',
            fit: BoxFit.fitHeight,
            height: double.infinity,
            width: double.infinity,
          ),
          Column(children: [
            Padding(
              padding: EdgeInsets.only(left: 20, top: MediaQuery.of(context).padding.top, right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 70),
                  SharedWidgets.welcomeHeadline(
                      title: Strings.tagTitle,
                      subTitle: Strings.tagContent),
                ],
              ),
            ),
            Expanded(
              child: Obx(() => ListView.builder(
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 100),
                  itemCount: UserInfoService.to.availableTags.length,
                  itemBuilder: (BuildContext context, int index) {
                    final found = UserInfoService.to.user.value.tags.firstWhereOrNull((tag) => tag.id == UserInfoService.to.availableTags[index].id);
                    final opacity = found != null
                        ? 1.0
                        : 0.5;

                    return ListTile(
                      title: Text(UserInfoService.to.availableTags[index].name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'NotoSansKR',
                              fontSize: 25,
                              color: Colors.white.withOpacity(opacity),
                              fontWeight: FontWeight.w400)),
                      onTap: () => UserInfoService.to.onTapTag(index),
                    );
                  })),
            ),
          ]),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SharedWidgets.textButton(
                      isIntro ? Strings.getStarted : Strings.save,
                      CustomColors.purpleLight,
                      Colors.white,
                      () => UserInfoService.to.updateUserTag(isIntro: isIntro))),
            ),
          ),
        ],
      ),
    );
  }
}