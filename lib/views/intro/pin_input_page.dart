import 'dart:async';
import 'package:flint/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/strings.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';


class PinInputPage extends StatefulWidget {
  const PinInputPage({Key? key}) : super(key: key);

  @override
  _PinInputPageState createState() => _PinInputPageState();
}

class _PinInputPageState extends State<PinInputPage> {
  final _endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 180;
  final _errorController = StreamController<ErrorAnimationType>();
  bool _timerExpired = false;
  bool _showActivityIndicator = false;

  static const authCodeTextStyle = TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 23,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );

  static const countdownTextStyleNormal = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.white,
      fontWeight: FontWeight.w500
  );

  static const countdownTextStyleExpired = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 12,
      color: Colors.red,
      fontWeight: FontWeight.w500
  );


  Widget get subtitle {
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: CountdownTimer(
            onEnd: _onEnded,
            endTime: _endTime,
            widgetBuilder: (_, CurrentRemainingTime? time) {
              if (time == null) {
                return const Text(
                  '0 : 0',
                  style: countdownTextStyleExpired
                );
              }

              final min = time.min == null ? '0' : '${time.min}';
              final sec = time.sec == null ? '0' : '${time.sec}';
              return Text(
                '$min : $sec',
                style: countdownTextStyleNormal,
              );
            },
          ),
        ),
        Text(
            UserInfoService.to.selectedCallingCode.value + ' ' + UserInfoService.to.phoneNumber,
            textAlign: TextAlign.start,
            style: SharedWidgets.subTitleTextStyle)
      ],
    );
  }

  Widget get authCodeTextField {
    return PinCodeTextField(
      appContext: context,
      length: 6,
      keyboardType: TextInputType.number,
      animationType: AnimationType.fade,
      pinTheme: PinTheme(
          shape: PinCodeFieldShape.underline,
          borderWidth: 1.5,
          fieldHeight: 44,
          fieldWidth: 40,
          selectedColor: Colors.white,
          inactiveColor: Colors.white.withOpacity(0.3),
          disabledColor: Colors.transparent,
          inactiveFillColor: Colors.transparent,
          activeColor: Colors.white,
          selectedFillColor: Colors.transparent,
          errorBorderColor: Colors.red,
      ),
      cursorColor: Colors.white,
      autoFocus: true,
      animationDuration: const Duration(milliseconds: 200),
      backgroundColor: Colors.transparent,
      errorAnimationController: _errorController,
      textStyle: authCodeTextStyle,
      onChanged: (value) => UserInfoService.to.pinCode = value,
    );
  }

  @override
  void dispose() {
    _errorController.close();
    super.dispose();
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
                    ? 'assets/images/pin_input_signup_bg.png'
                    : 'assets/images/pin_input_signin_bg.png',
                fit: BoxFit.fitHeight,
                height: double.infinity,
                width: double.infinity,
              ),
              SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        SharedWidgets.introHeadline(
                            image: 'assets/images/identity.png',
                            title: Strings.smsInputTitle,
                            subTitle: subtitle),
                        const SizedBox(height: 30),
                        authCodeTextField,
                        const SizedBox(height: 15),
                        SharedWidgets.textButton(
                            Strings.confirm,
                            CustomColors.purpleLight,
                            Colors.white,
                            _onTapConfirm),
                        const SizedBox(height: 10),
                        const Text(
                            Strings.pinInputInstruction,
                            style: SharedWidgets.buttonGuideTextStyle
                        )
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

  void _onEnded() {
    _timerExpired = true;
  }

  void _onTapConfirm() {
    if (UserInfoService.to.pinCode.length < 6) {
      _errorController.add(ErrorAnimationType.shake);
      Future.delayed(const Duration(milliseconds: 300), () {
        Vibrate.feedback(FeedbackType.error);
      });
    } else {
      if (_timerExpired) {
        SharedWidgets.showSnackBar(
            Strings.timerExpiredTitle,
            Strings.timerExpiredContent
        );
      } else {
        setState(() => _showActivityIndicator = true);
        UserInfoService.to.verifyCode();
      }
    }
  }
}
