import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/view/screens/Salons/ListSalon.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Salons/salon_availability.dart';
import 'package:spabuisiness/src/view/screens/Salons/saveSalon.dart';
import 'package:spabuisiness/src/view/screens/Salons/staff_availability.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class edit_salon_home extends StatefulWidget {
  final Salon salon;

  edit_salon_home({
    required this.salon,
  });
  @override
  _edit_salon_homeState createState() => _edit_salon_homeState();
}

class _edit_salon_homeState extends State<edit_salon_home> {
  PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;

  String _getTitle(int page) {
    switch (page) {
      case 0:
        return 'Modification du salon';
      case 1:
        return 'Disponibilité du salon';
      case 2:
        return 'Disponibilité du staff';
      default:
        return '3-Step Form';
    }
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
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
    return Scaffold(
      appBar: AppBar(
        title: Text((_getTitle(_currentPage).tr(context))),
        leading: IconButton(
          icon: Icon(Icons.arrow_back), // Icon for back action
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ListSalons()),
            );
          },
        ),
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
          SaveSalon(
            salon: widget.salon,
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
          edit_salon_availability(
            newsalon: "no",
            salonname: widget.salon.name,
            IDsalon: widget.salon.id.toString(),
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
          edit_staff_availability(
            IDsalon: widget.salon.id.toString(),
          ),
          /* StepTwo(),
          StepThree(),*/
        ],
      ),
    );
  }
}
