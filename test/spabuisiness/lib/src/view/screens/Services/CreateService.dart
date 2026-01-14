import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';

import '../../../../../translation/drawer_tr.dart';
import 'CreateServiceStep1.dart';
import 'CreateServiceStep2.dart';

class ThreeStepForm extends StatefulWidget {
  @override
  _ThreeStepFormState createState() => _ThreeStepFormState();
}

class _ThreeStepFormState extends State<ThreeStepForm> {
  ServiceModel Serivce = ServiceModel.empty();
  PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  List<int> catID = [];
  String _getTitle(int page) {
    switch (page) {
      case 0:
        return 'Création de service';
      case 1:
        return 'Création de service';
      case 2:
        return 'Etap 3';
      default:
        return '3-Step Form';
    }
  }

  String selectedLanguage = '';
  late SharedPreferences _prefs;
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

  //     ;
  //   });
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     print("i m selected");
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    print("hello sir");
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text((_getTitle(_currentPage)).tr(context)),
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.arrow_back),
        //     onPressed: _currentPage > 0
        //         ? () {
        //             _pageController.previousPage(duration: Duration(milliseconds: 500), curve: Curves.ease);
        //             setState(() {
        //               _currentPage--;
        //             });
        //           }
        //         : null,
        //   ),
        //   IconButton(
        //     icon: Icon(Icons.arrow_forward),
        //     onPressed: _currentPage < 2
        //         ? () {
        //             _pageController.nextPage(duration: Duration(milliseconds: 500), curve: Curves.ease);
        //             setState(() {
        //               _currentPage++;
        //             });
        //           }
        //         : null,
        //   ),
        // ],
      ),
      body: PageView(
        physics: NeverScrollableScrollPhysics(),
        controller: _pageController,
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page;
          });
        },
        children: [
          StepOne(
            updatecatid: (value) {
              setState(() {
                catID = value;
              });
            },
            update: (value) {
              setState(() {
                Serivce = value;
              });
            },
            Serivce: Serivce,
            onNext: () {
              _pageController.nextPage(
                duration: Duration(milliseconds: 500),
                curve: Curves.ease,
              );
              setState(() {
                _currentPage++;
              });
            },
          ),
          StepTwo(
            CatId: catID,
            Serivce: Serivce,
          ),
        ],
      ),
    );
  }
}
