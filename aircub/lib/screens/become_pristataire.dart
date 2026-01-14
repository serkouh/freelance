import 'package:aircub/screens/prostataire_profile_info_stepper.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/view/global-widgets/double_click_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class BecomePristataire extends StatefulWidget {
//   const BecomePristataire({Key? key}) : super(key: key);

//   @override
//   State<BecomePristataire> createState() => _BecomePristataireState();
// }

// class _BecomePristataireState extends State<BecomePristataire> {

class BecomePristataire extends StatelessWidget {
  // late SharedPreferences _prefs;
  // String selectedLanguage = '';

  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //   });
  // }

  // String translate(String key, Map<String, String> Arabic, Map<String, String> Eglish) {
  //   if (selectedLanguage == "English") {
  //     return Eglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     return Arabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  // @override
  // initState() {
  //   super.initState();
  //   _loadLanguage();
  // }

  String translate(key, val, val2) => key;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        Navigator.pop(context, false);
        return Future.value(false);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Image.asset(
            "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
            height: 20,
            color: const Color(0xFF005187),
          ),
          // leading: IconButton(
          //   icon: const Icon(Icons.menu, color: Color(0xFF005187)),
          //   onPressed: () {
          //     // Do this and that
          //   },
          // ),
          // actions: [
          //   IconButton(
          //     icon: const Icon(Icons.menu, color: Colors.transparent),
          //     onPressed: () {
          //       // _scaffoldKey.currentState?.openDrawer();
          //     },
          //   ),
          // ],
          // iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                translate("Nous avons besoin de plus d'informations de votre part pour devenir prestataire", AllArabic, AllEnglish),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: PristataireSignUpView(comes: false),
            ),
          ],
        ),
      ),
    );
  }
}
