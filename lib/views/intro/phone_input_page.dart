import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/strings.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:get/get.dart';

class PhoneInputPage extends StatefulWidget {
  const PhoneInputPage({Key? key}) : super(key: key);

  @override
  State<PhoneInputPage> createState() => _PhoneInputPageState();
}

class _PhoneInputPageState extends State<PhoneInputPage> {
  bool _showActivityIndicator = false;

  static const callingCodeTextStyle =
      TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.white);

  static const phoneTextStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 24,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      letterSpacing: 5.0);

  Widget get subTitle {
    return Text(
        UserInfoService.to.isSignUp
            ? Strings.signupWithPhoneContent
            : Strings.signInWithPhoneContent,
        textAlign: TextAlign.start,
        style: SharedWidgets.subTitleTextStyle);
  }

  Widget get callingCodePicker {
    return FutureBuilder<List<CallingCode>>(
      future: UserInfoService.to.prepareCallingCodes(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return DropdownButtonHideUnderline(
            child: SizedBox(
              width: 200,
              child: DropdownButton2(
                items: snapshot.data
                    ?.map((item) => DropdownMenuItem<String>(
                          value: item.callingCode,
                          child: Text(
                            '${item.callingCode}' '(' '${item.name}' ')',
                            style: callingCodeTextStyle,
                          ),
                        ))
                    .toList(growable: false),
                onChanged: (value) => UserInfoService
                    .to.selectedCallingCode.value = value as String,
                dropdownStyleData: DropdownStyleData(
                  width: 150,
                  maxHeight: 300,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    color: Colors.black.withOpacity(0.8),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                    height: 45,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3)),
                // offset: const Offset(-3, -13),
                customButton: Row(
                  children: [
                    Obx(() => Text(UserInfoService.to.selectedCallingCode.value,
                        style: callingCodeTextStyle)),
                    const SizedBox(width: 2),
                    const Icon(
                      CupertinoIcons.chevron_down,
                      size: 15,
                      color: Colors.white,
                    )
                  ],
                ),
              ),
            ),
          );
        } else {
          return Container();
        }
      },
    );
  }

  Widget get phoneTextField {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: TextField(
        cursorColor: Colors.white,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: const InputDecoration(
          border: InputBorder.none,
        ),
        style: phoneTextStyle,
        onChanged: (value) => UserInfoService.to.phoneNumber = value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: FocusDetector(
        onFocusGained: () => setState(() => _showActivityIndicator = false),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: SharedWidgets.backButton(),
            ),
          ),
          body: Stack(
            children: [
              Image.asset(
                UserInfoService.to.isSignUp
                    ? 'assets/images/phone_input_signup_bg.png'
                    : 'assets/images/phone_input_signin_bg.png',
                fit: BoxFit.fitHeight,
                height: double.infinity,
                width: double.infinity,
              ),
              SafeArea(
                  child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    SharedWidgets.introHeadline(
                        image: 'assets/images/lock.png',
                        title: UserInfoService.to.isSignUp
                            ? Strings.signupWithPhoneTitle
                            : Strings.signInWithPhoneTitle,
                        subTitle: subTitle),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: Get.width - 40,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          // Padding(
                          //   padding: const EdgeInsets.only(left: 2),
                          //   child: callingCodePicker,
                          // ),
                          // Set padding to 65 when implement callingCodePicker
                          Padding(
                            padding: const EdgeInsets.only(left: 0),
                            child: phoneTextField,
                          ),
                        ],
                      ),
                    ),
                    Container(color: Colors.white, height: 1.5),
                    const SizedBox(height: 30),
                    SharedWidgets.textButton(Strings.requestSms,
                        CustomColors.purpleLight, Colors.white, () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      if (UserInfoService.to.phoneNumber.isEmpty) {
                        SharedWidgets.showSnackBar(
                            Strings.wait, Strings.phoneEmpty);
                      } else {
                        setState(() => _showActivityIndicator = true);
                        UserInfoService.to.requestSms();
                      }
                    }),
                  ],
                ),
              )),
              if (_showActivityIndicator)
                SharedWidgets.rotatingBallActivityIndicator
            ],
          ),
        ),
      ),
    );
  }
}
