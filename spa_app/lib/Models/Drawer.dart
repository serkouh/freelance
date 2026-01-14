import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/page_transltion/drawer_tr.dart';
import 'package:spa_app/screens/Contact.dart';
import 'package:spa_app/screens/List_salon.dart';
import 'package:spa_app/screens/Profile.dart';
import 'package:spa_app/screens/boocked.dart';
import 'package:spa_app/screens/home_page.dart';
import 'package:spa_app/screens/login_view.dart';
import 'package:spa_app/screens/salon_list_favoris.dart';
import 'package:spa_app/screens/search_map.dart';

class CustomDrawer extends StatefulWidget {
  final String currentPage; // Add this variable for indicating the current page

  const CustomDrawer({required this.currentPage});
  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFFD91B5B),
        child: ListView(
          children: <Widget>[
            SizedBox(
              height: 20,
            ),
            DrawerHeader(
              decoration: const BoxDecoration(
                  color: Colors.pinkAccent,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0),
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0),
                  )),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFFD91B5B),
                    child: Image.asset(
                      'Assets/4086679.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Votre nom',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const Text(
                    'your.email@example.com',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Accueil', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Accueil', drawer_Arabic)
                        : 'Accueil',
                Icons.home, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            }),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Explore salon', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Explore salon', drawer_Arabic)
                        : 'Explore salon',
                Icons.place, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MyMap()),
              );
            }),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Tout les salon', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Tout les salon', drawer_Arabic)
                        : 'Tout les salon',
                Icons.explore, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ListSalonFavoris()),
              );
            }),
            const Divider(color: Colors.white),

            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Profile', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Profile', drawer_Arabic)
                        : 'Profile',
                Icons.account_circle, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            }),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Favoris', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Favoris', drawer_Arabic)
                        : 'Favoris',
                Icons.favorite, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ListSalon()),
              );
            }),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Réservation', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Réservation', drawer_Arabic)
                        : 'Réservation',
                Icons.schedule, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Booked()),
              );
            }),

            const Divider(color: Colors.white),

            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Contactez-nous', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Contactez-nous', drawer_Arabic)
                        : 'Contactez-nous',
                Icons.mail, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ContactUsPage()),
              );
            }),
            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Choisir language', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Choisir language', drawer_Arabic)
                        : 'Choisir language',
                Icons.language, () {
              _showLanguageDialog(context);
            }),

//  const Divider(color: Colors.white),

            _buildSubSection(
                false,
                selectedLanguage == "English"
                    ? translate('Déconnexion', drawer_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Déconnexion', drawer_Arabic)
                        : 'Déconnexion' '',
                Icons.logout, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginView()),
              );
            }),

            const SizedBox(height: 50),
// Add space at the end of the drawer
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> subSections) {
    return ExpansionTile(
      iconColor: Colors.white,
      collapsedIconColor: Colors.white,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      leading: Icon(icon, color: Colors.white),
      children: subSections,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text(selectedLanguage == "English"
              ? translate('Choisir une langue', drawer_English)
              : selectedLanguage == "Arabic"
                  ? translate('Choisir une langue', drawer_Arabic)
                  : 'Choisir une langue'),
          children: [
            _buildLanguageOption('English', '🇺🇸', 'English'),
            _buildLanguageOption('Arabic', '🇦🇪', 'Arabic'),
            _buildLanguageOption('French', '🇫🇷', 'French'),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(
      String language, String flag, String languageCode) {
    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context);
        _saveLanguage(languageCode);
      },
      child: Row(
        children: [
          Container(
            margin: EdgeInsets.only(right: 10),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              //  color: Colors.pink,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              flag,
              style: TextStyle(fontSize: 20),
            ),
          ),
          Text(language),
          SizedBox(
            width: 20,
          ),
          if (selectedLanguage == language)
            Icon(
              Icons.check,
              color: Colors.pink,
            ),
        ],
      ),
    );
  }

  Widget _buildSubSection(
      bool khez, String title, IconData icon, VoidCallback onTap) {
    return Stack(
      children: [
        if (widget.currentPage ==
            title) // Show white container only for the selected option
          Positioned.fill(
              child: Container(
            margin: EdgeInsets.only(
                right: 50.0, top: 3, bottom: 3), // Add margin to the right
            decoration: BoxDecoration(
              color: Colors.white, // Pink color
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(50.0),
                bottomRight: Radius.circular(50.0),
              ),
            ),
          )),
        Container(
          margin: EdgeInsets.only(left: khez ? 30 : 0),
          child: ListTile(
            title: Text(
              title,
              style: TextStyle(
                color: widget.currentPage == title
                    ? Color(0xFFD91B5B)
                    : Colors.white,
              ),
            ),
            leading: Icon(
              icon,
              color: widget.currentPage == title
                  ? Color(0xFFD91B5B)
                  : Colors.white,
            ),
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}
