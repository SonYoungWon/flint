import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_app_bar/my_page/profile_edit_page.dart';
import 'package:flutter/material.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/strings.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:intl/intl.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'dart:async';
import 'package:flint/constants.dart' as Constants;


enum TextFieldType {
  year,
  month,
  day
}

class BirthdateInputPage extends StatefulWidget {
  final bool showBackButton;

  const BirthdateInputPage({
    Key? key,
    required this.showBackButton,
  }) : super(key: key);

  @override
  State<BirthdateInputPage> createState() => _BirthdateInputPageState();
}

class _BirthdateInputPageState extends State<BirthdateInputPage> {
  static const _textFieldSize = Size(30, 45);
  final _errorControllerYear = StreamController<ErrorAnimationType>();
  final _errorControllerMonth = StreamController<ErrorAnimationType>();
  final _errorControllerDay = StreamController<ErrorAnimationType>();
  final _monthFocusNode = FocusNode();
  final _dayFocusNode = FocusNode();

  bool _showActivityIndicator = false;
  String _year = '';
  String _month = '';
  String _day = '';


  final _birthdateTextStyle = const TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 22,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );

  final _hintTextStyle = TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: Colors.white.withOpacity(0.5),
  );

  Widget get subtitle {
    return Text(
        Strings.personalInfoSubtitle,
        textAlign: TextAlign.start,
        style: SharedWidgets.subTitleTextStyle);
  }

  Widget get dashLine {
    return Container(
      height: 1.5,
      width: 10,
      color: Colors.white,
    );
  }

  Widget _birthdateTextField({required TextFieldType type}) {
    return SizedBox(
      width: type == TextFieldType.year ? _textFieldSize.width * 4 + 18 : _textFieldSize.width * 2 + 6,
      child: PinCodeTextField(
        cursorColor: Colors.white,
        appContext: context,
        focusNode: _focusNode(type),
        enablePinAutofill: false,
        length: type == TextFieldType.year ? 4 : 2,
        keyboardType: TextInputType.number,
        animationType: AnimationType.fade,
        pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(8),
            borderWidth: 1.5,
            fieldHeight: _textFieldSize.height,
            fieldWidth: _textFieldSize.width,
            selectedColor: Colors.white,
            inactiveColor: Colors.white.withOpacity(0.3),
            disabledColor: Colors.transparent,
            inactiveFillColor: Colors.transparent,
            activeColor: Colors.white,
            selectedFillColor: Colors.transparent,
            errorBorderColor: Colors.red
        ),
        autoFocus: type == TextFieldType.year,
        animationDuration: const Duration(milliseconds: 200),
        backgroundColor: Colors.transparent,
        errorAnimationController: _streamController(type),
        textStyle: _birthdateTextStyle,
        hintCharacter: _hintCharacter(type),
        hintStyle: _hintTextStyle,
        onChanged: (value) {
          switch (type) {
            case TextFieldType.year:
              _year = value;
              break;
            case TextFieldType.month:
              _month = value;
              break;
            case TextFieldType.day:
              _day = value;
              break;
          }
        },
        onCompleted: (v) {
          switch (type) {
            case TextFieldType.year:
              Future.delayed(const Duration(milliseconds: 100), () {
                FocusScope.of(context).requestFocus(_monthFocusNode);
              });
              break;
            case TextFieldType.month:
              Future.delayed(const Duration(milliseconds: 100), () {
                FocusScope.of(context).requestFocus(_dayFocusNode);
              });
              break;
          }
        },
      ),
    );
  }

  Widget get birthdateTextFields {
    return SizedBox(
      height: _textFieldSize.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _birthdateTextField(type: TextFieldType.year),
          const SizedBox(width: 5),
          dashLine,
          const SizedBox(width: 5),
          _birthdateTextField(type: TextFieldType.month),
          const SizedBox(width: 5),
          dashLine,
          const SizedBox(width: 5),
          _birthdateTextField(type: TextFieldType.day),
        ],
      ),
    );
  }

  StreamController<ErrorAnimationType> _streamController(TextFieldType type) {
    switch (type) {
      case TextFieldType.year:
        return _errorControllerYear;
      case TextFieldType.month:
        return _errorControllerMonth;
      case TextFieldType.day:
        return _errorControllerDay;
    }
  }

  String _hintCharacter(TextFieldType type) {
    switch (type) {
      case TextFieldType.year:
        return Strings.year;
      case TextFieldType.month:
        return Strings.month;
      case TextFieldType.day:
        return Strings.day;
    }
  }

  FocusNode? _focusNode(TextFieldType type) {
    switch (type) {
      case TextFieldType.year:
        return null;
      case TextFieldType.month:
        return _monthFocusNode;
      case TextFieldType.day:
        return _dayFocusNode;
    }
  }

  bool _validateUserInput() {
    if (_year.length < 4 || _month.length < 2 || _day.length < 2) return false;

    int? yearInt = int.tryParse(_year);
    int? monthInt = int.tryParse(_month);
    int? dayInt = int.tryParse(_day);

    if (yearInt == null || monthInt == null || dayInt == null) return false;

    debugPrint('Birthdate : ${yearInt.toString() + _month + _day}');

    if (monthInt > 12 || monthInt < 1) return false;
    if (dayInt > 31 || dayInt < 1) return false;

    final now = DateTime.now();
    final formatter = DateFormat('yyyy');
    final year = formatter.format(now);
    final int thisYear = int.parse(year);
    // 만 18세부터 OK
    return thisYear - yearInt > 18;
  }

  void _onTapConfirm() async {
    if (!_validateUserInput()) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.birthdateInvalid);
      return;
    }

    setState(() => _showActivityIndicator = true);
    UserInfoService.to.user.value.birthDate = _year + _month + _day;
    final success = await UserInfoService.to.updateUserInfo();
    setState(() => _showActivityIndicator = false);
    if (success) {
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: Constants.editProfileRouteName),
          builder: (context) => const ProfileEditPage(isIntro: true, showBackButton: true),
        ),
      );
    }
  }

  @override
  void dispose() {
    _errorControllerYear.close();
    _errorControllerMonth.close();
    _errorControllerDay.close();
    _dayFocusNode.dispose();
    _monthFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          elevation: 0,
          leading: widget.showBackButton
              ? Padding(
            padding: const EdgeInsets.only(left: 10),
            child: SharedWidgets.backButton(),
          ) : null,
        ),
        body: Stack(
          children: [
            Image.asset(
              'assets/images/birthdate_input_bg.png',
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
                          image: 'assets/images/birthdate.png',
                          title: Strings.birthdateInputTitle,
                          subTitle: subtitle),
                      const SizedBox(height: 30),
                      birthdateTextFields,
                      const Spacer(),
                      SharedWidgets.textButton(
                          Strings.confirm,
                          CustomColors.purpleLight,
                          Colors.white,
                          _onTapConfirm),
                      const SizedBox(height: 10),
                      const Text(
                        Strings.birthdateDisclaimer,
                        style: SharedWidgets.buttonGuideTextStyle,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                )),
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator
          ],
        ),
      ),
    );
  }
}