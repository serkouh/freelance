// ignore: file_names
// ignore_for_file: file_names, constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'Dimens.dart';

class AppTheme {
  AppTheme._();

  static const Color appColor = Color(0xFF000000);

  static const MaterialColor customColor = MaterialColor( 0xFF000000, {
    50: Color.fromRGBO(0, 0, 0, .1),
    100: Color.fromRGBO(0, 0, 0, .2),
    200: Color.fromRGBO(0, 0, 0, .3),
    300: Color.fromRGBO(0, 0, 0, .4),
    400: Color.fromRGBO(0, 0, 0, .5),
    500: Color.fromRGBO(0, 0, 0, .6),
    600: Color.fromRGBO(0, 0, 0, .7),
    700: Color.fromRGBO(0, 0, 0, .8),
    800: Color.fromRGBO(0, 0, 0, .9),
    900: Color.fromRGBO(0, 0, 0, 1),
  });

  // ignore:
  static const Color red_error = Color(0xFFEE0000);
  static const Color text_color = Color(0xFF313131);
  static const Color walk_text_color = Color(0xFF48535E);
  static const Color walk_title_color = Color(0xFF050505);
  static const Color skip_color = Color(0xFFB3B2B2);
  static const Color gradient_btn_rigth = Color(0xFF80B8E9);
  static const List<Color> gradient_btn = [appColor, gradient_btn_rigth];
  static const Color dot_inselec = Color(0xFFB3B2B2);
  static const Color hint_text = Color(0xFFA4A6B3);
  static const Color title_text = Color.fromARGB(255, 21, 14, 126);
  static const Color sup_title_text = Color.fromARGB(255, 135, 137, 146);
  static const Color icon_select = Color(0xFF00AAC3);
  static const Color icon_inselect = Color(0xFF9A99A2);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color blue = Color(0xFF00AAC3);
  static const Color blueTrans = Color(0x4DEAEFFE);
  static const Color blueBorder = Color(0x3D00AAC3);

  static const Color edittext_border = Color(0xFFA4A6B3);

  //Text Font Style
  static const String fontCircularStdBlack = 'Circularstd-Black';
  static const String fontCircularStdBlackItalic = 'Circularstd-Blackitalic';
  static const String fontCircularStdBold = 'Circularstd-Bold';
  static const String fontCircularStdBoldItalic = 'Circularstd-Bolditalic';
  static const String fontCircularStdBook = 'Circularstd-Book';
  static const String fontCircularStdBookItalic = 'Circularstd-Bookitalic';
  static const String fontCircularStdMedium = 'Circularstd-Medium';
  static const String fontCircularStdMediumItalic = 'Circularstd-Mediumitalic';
  static const String fontPoppinsMedium = 'Poppins';

  //Text Style Theme
  static const TextStyle walk_title = TextStyle(
      color: walk_title_color,
      fontSize: Dimens.text_size_xXXxlarge,
      fontWeight: FontWeight.w700,
      fontFamily: fontPoppinsMedium);

  static const TextStyle walk_desc = TextStyle(
      color: Color(0xFF9A99A2),
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontCircularStdBook);

  static const TextStyle btn_text = TextStyle(
      color: Colors.white,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  static const TextStyle text_state_vehicule = TextStyle(
      color: blue,
      fontSize: Dimens.text_size_xsmallx,
      fontFamily: fontCircularStdBook);

  static const TextStyle text_state_user = TextStyle(
      color: icon_inselect,
      fontSize: Dimens.text_size_xsmallx,
      fontFamily: fontCircularStdBook);

  static const TextStyle text_upload_file = TextStyle(
      color: blue,
      fontSize: Dimens.text_size_xmedium,
      fontFamily: fontCircularStdBook);

  static const TextStyle btn_date_text = TextStyle(
      color: Colors.white,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  static const TextStyle btn_back_text = TextStyle(
      color: AppTheme.blue,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  static const TextStyle black_text = TextStyle(
      color: Colors.black,
      fontSize: Dimens.text_size_xmedium,
      fontFamily: fontCircularStdBook);

  static const TextStyle description_text = TextStyle(
      color: Color(0xFF485373),
      fontSize: Dimens.text_size_medium,
      fontFamily: AppTheme.fontCircularStdBook);

  static const TextStyle titre_text = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_xxlarge,
      fontFamily: AppTheme.fontPoppinsMedium);

  static const TextStyle btn_skip = TextStyle(
      color: skip_color,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontCircularStdBook);

  static const TextStyle title_text_style = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_large,
      fontFamily: fontPoppinsMedium);

  static const TextStyle title_login_text_style = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_xxlarge,
      fontWeight: FontWeight.w700,
      fontFamily: "Poppins");

  static const TextStyle sup_title_login_text_style = TextStyle(
      color: sup_title_text,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  static const TextStyle sup_title_filter_text_style = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_large,
      fontFamily: fontPoppinsMedium);

  static const TextStyle text_filter_text_style = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_xmedium,
      fontFamily: fontCircularStdBook);

  static const TextStyle forgot_password_text_style = TextStyle(
      color: sup_title_text,
      fontSize: Dimens.text_size_small,
      fontFamily: fontPoppinsMedium);

  static const TextStyle back_app_bar_text_style = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontCircularStdBook);

  //appbartitle
  static const TextStyle app_bar_title_style = TextStyle(
      color: Colors.white,
      fontFamily: AppTheme.fontPoppinsMedium,
      fontSize: Dimens.text_size_xXxlarge);

  //Edit Text
  static InputDecoration inputDecorationEditTextField(
      String hintText, String? errorText) {
    return InputDecoration(
      filled: true,
      hintText: hintText,
      hintStyle: TextStyle(
        color: hint_text,
        fontSize: Dimens.text_size_xsmal,
        fontFamily: fontPoppinsMedium,
      ),
      fillColor: Colors.transparent,
      labelStyle: const TextStyle(
          fontSize: Dimens.text_size_small,
          fontWeight: FontWeight.w400,
          fontFamily: AppTheme.fontPoppinsMedium),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: const BorderSide(color: text_color)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: const BorderSide(color: red_error)),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.all(Dimens.space_8px),
      errorText: errorText,
    );
  }

  static const TextStyle edit_text_style = TextStyle(
      color: black,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  static const TextStyle edit_text_style_gras = TextStyle(
      color: title_text,
      fontSize: Dimens.text_size_mediumx,
      fontFamily: fontPoppinsMedium);

  //Edit Text Password
  static InputDecoration inputDecorationEditTextFieldPassword(
    String hintText,
    String? errorText,
    bool obscureText,
    Function callBack,
  ) {
    return InputDecoration(
      filled: true,
      fillColor: Color.fromARGB(255, 234, 238, 250),
      hintText: hintText,
      labelStyle: const TextStyle(color: hint_text),
      contentPadding: const EdgeInsets.all(Dimens.space_8px),
      errorText: errorText,
      errorMaxLines: 2,
      hintStyle: TextStyle(
        color: hint_text,
        fontFamily: fontPoppinsMedium,
        fontSize: Dimens.text_size_xsmal,
      ),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: const BorderSide(color: text_color)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: const BorderSide(color: red_error)),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide.none),
      suffixIcon: IconButton(
        icon: Icon(
          obscureText ? Icons.visibility : Icons.visibility_off,
          color: const Color(0xFFCDCDCD),
        ),
        onPressed: () {
          callBack.call();
        },
      ),
    );
  }

  //Edit Text Disable
  static InputDecoration inputDecorationEditTextFieldDisableBorder(
      String hintText, String? errorText, String? suffixText) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      labelText: hintText,
      labelStyle: const TextStyle(color: hint_text),
      contentPadding: const EdgeInsets.all(Dimens.space_8px),
      errorText: errorText,
      border: InputBorder.none,
      suffix: Text(
        suffixText ?? "",
        style: edit_text_style_gras,
      ),
    );
  }

  static InputDecoration inputDecorationEditTextFieldPayment(
      String hintText, Widget? icon) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      labelText: hintText,
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: Dimens.space_8px),
        child: icon,
      ),
      hintStyle: TextStyle(
        color: hint_text,
        fontFamily: fontPoppinsMedium,
      ),
      contentPadding: const EdgeInsets.all(Dimens.space_8px),
      focusedErrorBorder:
          const OutlineInputBorder(borderSide: BorderSide(color: red_error)),
      errorBorder:
          const OutlineInputBorder(borderSide: BorderSide(color: red_error)),
      focusedBorder:
          const OutlineInputBorder(borderSide: BorderSide(color: appColor)),
      enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: edittext_border)),
      disabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: edittext_border)),
    );
  }
}
