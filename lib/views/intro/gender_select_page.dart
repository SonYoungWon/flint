import 'package:flint/services/user_info_service.dart';
import 'package:flint/strings.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/intro/birthdate_input_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum GenderType { male, female, preferMale, preferFemale, preferAll }

class GenderSelectPage extends StatefulWidget {
  const GenderSelectPage({required this.showBackButton, Key? key})
      : super(key: key);

  final bool showBackButton;

  @override
  State<GenderSelectPage> createState() => _GenderSelectPageState();
}

class _GenderSelectPageState extends State<GenderSelectPage> {
  static const male = 'male';
  static const female = 'female';
  static const all = 'all';
  static const double buttonDistance = 10;
  static const double sidePadding = 20;
  static const buttonSizeFixed = Size(110, 40);
  Size _buttonSizeFlexible =
      Size((Get.width - sidePadding * 2 - buttonDistance * 2) / 3, 40);
  bool _showActivityIndicator = false;

  Widget get subtitle {
    return Text(Strings.genderSelectDisclaimer,
        textAlign: TextAlign.start, style: SharedWidgets.subTitleTextStyle);
  }

  Widget genderButton(GenderType type) {
    String gender = '';
    String image = '';
    String title = '';

    switch (type) {
      case GenderType.male:
      case GenderType.preferMale:
        gender = male;
        image = 'assets/images/male.png';
        title = Strings.male;
        break;

      case GenderType.female:
      case GenderType.preferFemale:
        gender = female;
        image = 'assets/images/female.png';
        title = Strings.female;
        break;

      case GenderType.preferAll:
        gender = all;
        image = 'assets/images/gender_all.png';
        title = Strings.all;
        break;
    }

    double opacity = 0.0;
    if (type == GenderType.male || type == GenderType.female) {
      opacity = UserInfoService.to.user.value.gender == gender ? 1.0 : 0.4;
    } else {
      opacity =
          UserInfoService.to.user.value.preferGender == gender ? 1.0 : 0.4;
    }

    return TextButton.icon(
      style: TextButton.styleFrom(
        fixedSize: type == GenderType.male || type == GenderType.female
            ? buttonSizeFixed
            : _buttonSizeFlexible,
        textStyle: SharedWidgets.buttonTextStyle,
        backgroundColor: Colors.white.withOpacity(opacity),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonSizeFixed.height / 2),
        ),
      ),
      icon: SizedBox(
          width: type == GenderType.preferAll ? 22 : 18,
          height: type == GenderType.preferAll ? 22 : 18,
          child: Image.asset(image)),
      label: Text(title,
          style: const TextStyle(
              fontSize: 17,
              color: CustomColors.purpleLight,
              fontFamily: 'NotoSansKR',
              fontWeight: FontWeight.w500)),
      onPressed: () {
        setState(() {
          if (type == GenderType.male || type == GenderType.female) {
            UserInfoService.to.user.value.gender = gender;
          } else {
            UserInfoService.to.user.value.preferGender = gender;
          }
        });
      },
    );
  }

  Widget get genderSelector {
    return SizedBox(
      height: buttonSizeFixed.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          genderButton(GenderType.male),
          const SizedBox(width: buttonDistance),
          genderButton(GenderType.female),
        ],
      ),
    );
  }

  Widget get preferredGenderSelector {
    return SizedBox(
      height: buttonSizeFixed.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          genderButton(GenderType.preferMale),
          const SizedBox(width: buttonDistance),
          genderButton(GenderType.preferFemale),
          const SizedBox(width: buttonDistance),
          genderButton(GenderType.preferAll),
        ],
      ),
    );
  }

  Widget get dashLine {
    return Container(
      height: 1.5,
      width: 10,
      color: Colors.white,
    );
  }

  void _onTapConfirm() async {
    if (UserInfoService.to.user.value.gender == null ||
        UserInfoService.to.user.value.preferGender == null) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.genderNotSelected);
      return;
    }
    setState(() => _showActivityIndicator = true);
    final success = await UserInfoService.to.updateUserInfo();
    setState(() => _showActivityIndicator = false);
    if (success) {
      Get.to(() => const BirthdateInputPage(showBackButton: true));
    }
  }

  @override
  void initState() {
    super.initState();
    if (_buttonSizeFlexible.width > 110) {
      _buttonSizeFlexible = const Size(110, 40);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      ),
      body: Stack(
        children: [
          Image.asset(
            'assets/images/gender_select_bg.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.fitHeight,
          ),
          SafeArea(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: sidePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                SharedWidgets.introHeadline(
                    image: 'assets/images/gender.png',
                    title: Strings.genderSelectTitle,
                    subTitle: subtitle),
                const SizedBox(height: 40),
                genderSelector,
                const SizedBox(height: 25),
                SizedBox(
                  width: 25,
                  child: Image.asset(
                    'assets/images/home_divider_line.png',
                    fit: BoxFit.fitWidth,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  Strings.preferredGender,
                  textAlign: TextAlign.center,
                  style: SharedWidgets.titleTextStyle,
                ),
                const SizedBox(height: 15),
                preferredGenderSelector,
                const Spacer(),
                SharedWidgets.textButton(Strings.confirm,
                    CustomColors.purpleLight, Colors.white, _onTapConfirm),
                const SizedBox(height: 10),
                const Text(
                  Strings.genderSelectDisclaimer,
                  textAlign: TextAlign.center,
                  style: SharedWidgets.buttonGuideTextStyle,
                ),
                const SizedBox(height: 30),
              ],
            ),
          )),
          if (_showActivityIndicator)
            SharedWidgets.rotatingBallActivityIndicator
        ],
      ),
    );
  }
}
