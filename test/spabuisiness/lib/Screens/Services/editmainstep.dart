import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Services/ServiceList.dart';
import 'package:spabuisiness/Screens/Services/editStep2.dart';
import 'package:spabuisiness/Screens/Services/editstep1.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';

import '../../translation/drawer_tr.dart';

// ignore: must_be_immutable
class editThreeStepForm extends StatefulWidget {
  ServiceModel Serivce;

  editThreeStepForm({required this.Serivce});
  @override
  _editThreeStepFormState createState() => _editThreeStepFormState();
}

class _editThreeStepFormState extends State<editThreeStepForm> {
  PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  List<int> catID = [];
  String _getTitle(int page) {
    switch (page) {
      case 0:
        return 'Modifier le service';
      case 1:
        return 'Modifier le service';
      case 2:
        return 'Step 3';
      default:
        return '3-Step Form';
    }
  }

  String selectedLanguage = '';
  late SharedPreferences _prefs;
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back), // Icon for back action
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ServiceList()),
            );
          },
        ),
        backgroundColor: MainColor,
        title: Text(translate(_getTitle(_currentPage))),
        actions: [
          IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: _currentPage > 0
                ? () {
                    _pageController.previousPage(
                        duration: Duration(milliseconds: 500),
                        curve: Curves.ease);
                    setState(() {
                      _currentPage--;
                    });
                  }
                : null,
          ),
          IconButton(
            icon: Icon(Icons.arrow_forward),
            onPressed: _currentPage < 2
                ? () {
                    _pageController.nextPage(
                        duration: Duration(milliseconds: 500),
                        curve: Curves.ease);
                    setState(() {
                      _currentPage++;
                    });
                  }
                : null,
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page;
          });
        },
        children: [
          editStepOne(
            updatecatid: (value) {
              setState(() {
                catID = value;
              });
            },
            update: (value) {
              setState(() {
                widget.Serivce = value;
              });
            },
            Serivce: widget.Serivce,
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
          ediTStepTwo(
            CatId: catID,
            Serivce: widget.Serivce,
          ),
        ],
      ),
    );
  }
}
