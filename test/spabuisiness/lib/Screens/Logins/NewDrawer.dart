import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flag/flag.dart';
import 'package:spabuisiness/Screens/Chats/parent_chat.dart';
import 'package:spabuisiness/Screens/Reservations/Calender.dart';
import 'package:spabuisiness/Screens/Salons/ListSalon.dart';
import '../Peaple/ListStaff.dart';
import '../Reservations/List_reservations.dart';
import '../Services/ServiceList.dart'; // Import the flag package for flags

// ignore: must_be_immutable
class NewCustomDrawer extends StatelessWidget {
  final int currentPage;

  NewCustomDrawer({
    Key? key,
    required this.currentPage,
  }) : super(key: key);
  String full_name = 'John Doe';
  String image = 'https://example.com/avatar.jpg';
  String selectedLanguage = 'English';
  List<String> drawerItems = [
    'Accueil',
    'List staff',
    'List salons',
    'Reservations',
    'Calendrier',
    'Messages',
    'Choisir language'
  ];
  List<IconData> drawerIcons = [
    Icons.home,
    Icons.people,
    Icons.store,
    Icons.event,
    Icons.calendar_today,
    Icons.message,
    Icons.language
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(25),
              bottomRight: Radius.circular(25),
            ),
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Color(0xFF005187),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.network(
                          image,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      full_name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: drawerItems.length,
                itemBuilder: (BuildContext context, int index) {
                  return ListTile(
                    title: Text(drawerItems[index]),
                    leading: Icon(drawerIcons[index]),
                    selected: currentPage == index,
                    onTap: () {
                      _navigateToPage(context, index);
                    },
                    trailing:
                        currentPage == index ? Icon(Icons.arrow_forward) : null,
                  );
                },
              ),
            ],
          ),
        ));
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Choisir une langue'),
          children: [
            _buildLanguageOption('English', FlagsCode.US, context),
            _buildLanguageOption('Arabic', FlagsCode.MA, context),
            _buildLanguageOption('French', FlagsCode.FR, context),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(
      String language, FlagsCode flagCode, BuildContext context) {
    String languageCode;
    String showlanguage = '';

    if (language == 'English') {
      showlanguage = selectedLanguage == 'Arabic' ? "الإنجليزية" : "English";
      languageCode = 'English';
    } else if (language == 'Arabic') {
      showlanguage = selectedLanguage == 'English' ? "العربية" : "Arabic";
      languageCode = 'Arabic';
    } else {
      showlanguage = selectedLanguage == 'Arabic' ? "الفرنسية" : "French";
      languageCode = 'French';
    }

    return SimpleDialogOption(
      onPressed: () {
        _saveLanguage(languageCode);
        Navigator.pop(context);
      },
      child: Row(
        children: [
          Flag.fromCode(
            flagCode,
            height: 20,
            width: 30,
            fit: BoxFit.fill,
          ),
          SizedBox(width: 10),
          Text(showlanguage),
          Spacer(),
          if (selectedLanguage == language) Icon(Icons.check),
        ],
      ),
    );
  }

  Future<void> _saveLanguage(String languageCode) async {
    // Save the selected language
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('language', languageCode);
  }

  void _navigateToPage(BuildContext context, int pageIndex) {
    // Handle navigation to the selected page
    switch (pageIndex) {
      case 0:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ServiceList()),
        );
        break;
      case 1:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ListStaff()),
        );
        break;
      case 2:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ListSalons()),
        );
        break;
      case 3:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Booked()),
        );
        break;
      case 4:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Calender()),
        );
        break;
      case 5:
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ChatListPage()),
        );
        break;
      case 6:
        _showLanguageDialog(context);
        break;
    }
    print('Navigating to page $pageIndex');
  }
}
