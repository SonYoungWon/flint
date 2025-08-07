import 'package:flint/theme/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomTheme {
  static ThemeData get defaultTheme {
    return ThemeData(
      //primaryColor: CustomColors.black,
      hintColor: Colors.white,
      scaffoldBackgroundColor: Colors.white,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,

      // checkbox
      unselectedWidgetColor: CustomColors.greyDark,

      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(10.0),
        thumbColor: MaterialStateProperty.all(Colors.grey),
        thickness: MaterialStateProperty.all(3.0),
      ),

      // button
      buttonTheme: ButtonThemeData(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        //buttonColor: CustomColors.lightGrey,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(7))),
          // primary: Colors.white,
          //backgroundColor: CustomColors.darkGrey3,
          textStyle: const TextStyle(
              fontSize: 16,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500,
              letterSpacing: 3.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
        textStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'Montserrat',
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        //primary: CustomColors.darkGrey3.withOpacity(Constant.buttonsOpacity), // background color
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      )),
      // text
      fontFamily: 'NotoSansKR',
      primaryTextTheme: Typography.material2018().white,

      // for chat input only
      // for the other cases, set cursor color inside TextField
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CustomColors.purple,
      ),
      // Cupertino
      cupertinoOverrideTheme: const CupertinoThemeData(
        textTheme: CupertinoTextThemeData(
            // CupertinoNavigationBar back button
            primaryColor: Colors.white),
      ),
      appBarTheme: const AppBarTheme(
        foregroundColor: Colors.white,
        backgroundColor: CustomColors.blue,
      ),
    );
  }
}
