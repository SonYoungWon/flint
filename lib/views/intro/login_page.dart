import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flint/strings.dart';
import 'package:flutter/services.dart';
import 'package:flint/constants.dart' as Constants;
// UI
import 'package:flint/theme/colors.dart';
import 'package:flint/views/web_view_page.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/views/intro/phone_input_page.dart';
// Controllers
import 'package:flint/services/user_info_service.dart';
import '../../services/event_service.dart';
// External packages
import 'package:get/get.dart';


enum AgreementType {
  agreeAll,
  privacyPolicy,
  termsAndService,
  locationService,
  marketing,
}

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _agreeAll = false;
  bool _agreeTermsAndService = false;
  bool _agreeLocationService = false;
  bool _agreePrivacyPolicy = false;
  bool _agreeMarketing = false;

  bool get _allAgreed {
    return _agreePrivacyPolicy && _agreeTermsAndService && _agreeLocationService && _agreeMarketing;
  }
  bool get _requiredItemsAgreed {
    return _agreePrivacyPolicy && _agreeTermsAndService && _agreeLocationService;
  }

  static const subCopyTextStyle = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w500
  );

  static const plainTextStyle = TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w400
  );

  static const linkTextStyle = TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontFamily: 'NotoSansKR',
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
  );


  void _showAgreement(AgreementType type) {
    String title = '';
    String url = '';
    switch (type) {
      case AgreementType.privacyPolicy:
        title = Strings.privacyPolicy;
        url = Constants.privacyPolicyUrl;
        break;

      case AgreementType.termsAndService:
        title = Strings.agreementTermsAndService;
        url = Constants.termsAndServiceUrl;
        break;

      case AgreementType.locationService:
        title = Strings.agreementLocationService;
        url = Constants.locationServiceUrl;
        break;

      case AgreementType.marketing:
        title = Strings.agreementMarketing;
        url = Constants.marketingAgreementUrl;
        break;
    }

    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (context) => WebViewPage(title: title, url: url),
      ),
    );
  }

  Widget get checkBox1 {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white,
      ),
      child: Checkbox(
          activeColor: Colors.white,
          shape: const CircleBorder(),
          checkColor: CustomColors.purpleLight,
          value: _agreeAll,
          onChanged:(bool? newValue) {
            HapticFeedback.selectionClick();
            setState(() {
              _agreeAll = newValue ?? false;
              _agreePrivacyPolicy = newValue ?? false;
              _agreeTermsAndService = newValue ?? false;
              _agreeLocationService = newValue ?? false;
              _agreeMarketing = newValue ?? false;
            });
          }
      ),
    );
  }

  Widget get checkBox2 {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white,
      ),
      child: Checkbox(
          activeColor: Colors.white,
          shape: const CircleBorder(),
          checkColor: CustomColors.purpleLight,
          value: _agreeTermsAndService,
          onChanged: (bool? newValue) {
            HapticFeedback.selectionClick();
            setState(() {
              _agreeTermsAndService = newValue ?? false;
              if (newValue != null && !newValue) _agreeAll = false;
              if (_allAgreed) _agreeAll = true;
            });
          }
      ),
    );
  }

  Widget get checkBox3 {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white,
      ),
      child: Checkbox(
          activeColor: Colors.white,
          shape: const CircleBorder(),
          checkColor: CustomColors.purpleLight,
          value: _agreeLocationService,
          onChanged: (bool? newValue) {
            setState(() {
              HapticFeedback.selectionClick();
              _agreeLocationService = newValue ?? false;
              if (newValue != null && !newValue) _agreeAll = false;
              if (_allAgreed) _agreeAll = true;
            });
          }
      ),
    );
  }

  Widget get checkBox4 {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white,
      ),
      child: Checkbox(
          activeColor: Colors.white,
          shape: const CircleBorder(),
          checkColor: CustomColors.purpleLight,
          value: _agreePrivacyPolicy,
          onChanged: (bool? newValue) {
            HapticFeedback.selectionClick();
            setState(() {
              _agreePrivacyPolicy = newValue ?? false;
              if (newValue != null && !newValue) _agreeAll = false;
              if (_allAgreed) _agreeAll = true;
            });
          }
      ),
    );
  }

  Widget get checkBox5 {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white,
      ),
      child: Checkbox(
          activeColor: Colors.white,
          shape: const CircleBorder(),
          checkColor: CustomColors.purpleLight,
          value: _agreeMarketing,
          onChanged: (bool? newValue) {
            setState(() {
              HapticFeedback.selectionClick();
              _agreeMarketing = newValue ?? false;
              if (newValue != null && !newValue) _agreeAll = false;
              if (_allAgreed) _agreeAll = true;
            });
          }
      ),
    );
  }

  Widget agreementText(AgreementType type) {
    String title = '';
    Widget? checkboxWidget;

    switch (type) {
      case AgreementType.agreeAll:
        title = Strings.agreeAll;
        checkboxWidget = checkBox1;
        break;

      case AgreementType.termsAndService:
        title = Strings.agreementTermsAndService;
        checkboxWidget = checkBox2;
        break;

      case AgreementType.locationService:
        title = Strings.agreementLocationService;
        checkboxWidget = checkBox3;
        break;

      case AgreementType.privacyPolicy:
        title = Strings.privacyPolicy;
        checkboxWidget = checkBox4;
        break;

      case AgreementType.marketing:
        title = Strings.agreementMarketing;
        checkboxWidget = checkBox5;
        break;
    }

    if (type == AgreementType.agreeAll) {
      return SizedBox(
        height: 32,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            checkboxWidget,
            Text(title, style: plainTextStyle),
          ],
        ),
      );
    } else {
      return SizedBox(
        height: 32,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            checkboxWidget,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                      text: title,
                      style: linkTextStyle,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => _showAgreement(type)
                  ),
                  const TextSpan(
                    text: Strings.agreementPlain,
                    style: plainTextStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    EventService.to.logEvent(type: EventLogType.app_open);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/splash_bg.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.fill,
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                const Text(
                    Strings.subCopy,
                    textAlign: TextAlign.center,
                    style: subCopyTextStyle
                ),
                const SizedBox(height: 20),
                Image.asset(
                  'assets/images/home_divider_line.png',
                  width: 25,
                  fit: BoxFit.fitWidth,
                ),
                const SizedBox(height: 20),
                Image.asset(
                  'assets/images/logo.png',
                  width: 110,
                  fit: BoxFit.fitWidth,
                ),
                const Spacer(),
                SharedWidgets.textButton(
                    Strings.beginFlint,
                    CustomColors.purpleLight,
                    Colors.white,
                        () {
                  if (_requiredItemsAgreed) {
                    UserInfoService.to.isSignUp = true;
                    UserInfoService.to.marketingAgree.value = _allAgreed || _agreeMarketing;
                    Get.to(() => const PhoneInputPage());
                  } else {
                    SharedWidgets.showSnackBar(Strings.wait, Strings.notAgreed);
                  }
                }),
                const SizedBox(height: 20),
                SizedBox(
                  width: Get.width - 40,
                  child: Center(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: Strings.loginPlain + ' ',
                            style: plainTextStyle,
                          ),
                          TextSpan(
                              text: Strings.loginLink,
                              style: linkTextStyle,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  UserInfoService.to.isSignUp = false;
                                  Get.to(const PhoneInputPage());
                                }),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(color: Colors.white),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Column(
                    children: [
                      agreementText(AgreementType.agreeAll),
                      const SizedBox(height: 10),
                      agreementText(AgreementType.termsAndService),
                      agreementText(AgreementType.locationService),
                      agreementText(AgreementType.privacyPolicy),
                      agreementText(AgreementType.marketing),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          )
        ],
      ),
    );
  }
}