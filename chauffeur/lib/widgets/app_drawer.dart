import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/backend/handlers/googleAuth.dart';
import 'package:chauffeur/payments/pages/daily_page.dart';
import 'package:chauffeur/screens/Dashboard.dart';
import 'package:chauffeur/screens/about_screen.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/login_screen.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:flutter/material.dart';
import 'package:flag/flag.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool _isHistoriqueOpen = false;
  String? googleId;
  String? name;
  String? email;
  String? valdie;
  String solde = '0';
  String image =
      "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    super.initState();
    fetchSavedUserData();
    _loadLanguage();
  }

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      googleId = prefs.getString('googleId2');
      name = prefs.getString('name2');
      email = prefs.getString('email2');
      valdie = prefs.getString('valide2');
      solde = prefs.getString('solde2') ?? '0';
      image = prefs.getString('profile2') ??
          "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.grey.shade100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        children: [
          customDrawerHeader(context),
          const SizedBox(height: 16),
          customDrawerBody(context),
          const SizedBox(height: 16),
          customDrawerFooter(),
        ],
      ),
    );
  }

  Widget customDrawerFooter() {
    if (valdie != '1') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 114, 14, 14).withOpacity(0.1),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              // Devenir chauffeur box
              child: MaterialButton(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onPressed: () {
                  print('Devenir chauffeur');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    translate('En verification'),
                    style: const TextStyle(
                      fontSize: FontSizes.large,
                      color: Color.fromARGB(255, 114, 14, 14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox();
  }

  Widget customDrawerBody(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              /* customDrawerItem(
                icon: Icons.wallet_outlined,
                title: 'Paiement',
                onTap: () {
                  print('Paiement');
                },
              ),
               customDrawerItem(
                icon: Icons.loyalty_outlined,
                title: 'Abonnements',
                onTap: () {
                  print('Abonnements');
                },
              ),*/
              customDrawerItem(
                icon: Icons.add,
                title: translate("Recherche traject"),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(
                        comesfromjail: false,
                      ),
                    ),
                    (Route<dynamic> route) => false,
                  );
                },
              ),
              customDrawerItem(
                icon: Icons.dashboard,
                title: translate("Dashboard"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Dashboard(),
                    ),
                  );
                },
              ),
              title(
                icon: Icons.history_sharp,
                title: translate("Mes commandes"),
                onTap: () {
                  setState(() {
                    _isHistoriqueOpen = !_isHistoriqueOpen;
                  });
                },
              ),
              if (_isHistoriqueOpen) ...[
                SubcustomDrawerItem(
                  icon: Icons.access_time,
                  title: translate("Mes trajets"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TrajetsScreen(),
                      ),
                    );
                  },
                ),
                SubcustomDrawerItem(
                  icon: Icons.business_center_outlined,
                  title: translate('Mes paiement'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DailyPage(),
                      ),
                    );
                  },
                ),
              ],
              customDrawerItem(
                icon: Icons.description,
                title: translate('Facture de clients'),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  String? token = prefs.getString('apitoken2');
                  String url =
                      "https://app.mojanah.com/redirect/$token?p=facture_client";

                  try {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } catch (e) {
                    throw 'Could not launch $url';
                  }
                },
              ),
              customDrawerItem(
                icon: Icons.person,
                title: translate('Facture de chauffeur'),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  String? token = prefs.getString('apitoken2');
                  String url =
                      "https://app.mojanah.com/redirect/$token?p=facture_chauffeur";

                  try {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } catch (e) {
                    throw 'Could not launch $url';
                  }
                },
              ),
              customDrawerItem(
                icon: Icons.bar_chart,
                title: translate('Rapport de soldes'),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  String? token = prefs.getString('apitoken2');
                  String url =
                      "https://app.mojanah.com/redirect/$token?p=rapport_soldes";

                  try {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } catch (e) {
                    throw 'Could not launch $url';
                  }
                },
              ),
              customDrawerItem(
                icon: Icons.star,
                title: translate('Gestion des avis'),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  String? token = prefs.getString('apitoken2');
                  String url =
                      "https://app.mojanah.com/redirect/$token?p=review";

                  try {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } catch (e) {
                    throw 'Could not launch $url';
                  }
                },
              ),
              customDrawerItem(
                icon: Icons.info_outline,
                title: translate('À propos'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
              customDrawerItem(
                icon: Icons.exit_to_app,
                title: translate('Déconnexion'),
                onTap: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.clear();
                  GoogleSignInHandler().singout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) =>
                        false, // Supprime toutes les autres pages de la pile
                  );
                },
              ),
              customDrawerItem(
                icon: Icons.language,
                title: translate('Choisir Langue'),
                onTap: () {
                  _showLanguageDialog(context);
                },
              ),
              customDrawerItem(
                icon: Icons.call,
                title: translate('Appelez mojanah'),
                onTap: () async {
                  String url = 'tel:+'
                      "632514789"; // Construct the tel: URL with the phone number

                  try {
                    await launchUrl(Uri.parse(url));
                  } catch (e) {
                    throw 'Could not launch $url';
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget SubcustomDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return MaterialButton(
      padding: const EdgeInsets.only(right: 00, left: 50),
      onPressed: onTap,
      child: ListTile(
        focusColor: Colors.grey.shade700,
        focusNode: FocusNode(),
        leading: Icon(
          icon,
          size: 28,
          color: Colors.grey.shade700,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget title({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return MaterialButton(
      onPressed: onTap,
      child: ListTile(
        focusColor: Colors.grey.shade700,
        focusNode: FocusNode(),
        leading: Icon(
          icon,
          size: 28,
          color: Colors.grey.shade700,
        ),
        title: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),
            const Spacer(),
            Icon(
              _isHistoriqueOpen
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              size: 28,
              color: Colors.grey.shade700,
            ),
            const SizedBox(
              width: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget customDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return MaterialButton(
      onPressed: onTap,
      child: ListTile(
        focusColor: Colors.grey.shade700,
        focusNode: FocusNode(),
        leading: Icon(
          icon,
          size: 28,
          color: Colors.grey.shade700,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget customDrawerHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: SafeArea(
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          },
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(image),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name ?? '',
                        style: const TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons
                                .monetization_on, // Choose the appropriate icon
                            color: Colors.grey,
                            size: 18,
                          ),
                          const SizedBox(
                              width: 5), // Add spacing between icon and text
                          Text(
                            '${solde != 'null' ? solde : '0'} MAD  | ',
                            style: const TextStyle(
                              fontSize: FontSizes.medium,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            translate('Voir le profil'),
                            style: const TextStyle(
                              fontSize: FontSizes.medium,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20.0))),
          title: Text(
            translate('Choisir une langue'),
          ),
          children: [
            _buildLanguageOption(
              translate('english'),
              '🇺🇸',
              Flag.fromCode(
                FlagsCode.US,
                height: 20,
                width: 30,
                fit: BoxFit.fill,
              ),
            ),
            _buildLanguageOption(
              translate('arabic'),
              '🇦🇪',
              Flag.fromCode(
                FlagsCode.MA,
                height: 20,
                width: 30,
                fit: BoxFit.fill,
              ),
            ),
            _buildLanguageOption(
              translate('French'),
              '🇫🇷',
              SizedBox(
                width: 30,
                child: Flag.fromCode(
                  FlagsCode.FR,
                  height: 20,
                  width: 30,
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(String language, String flag, Widget child) {
    String languageCode;
    String showlanguage = '';
    if (language == 'english') {
      showlanguage = selectedLanguage == 'arabic'
          ? "الإنجليزية"
          : selectedLanguage == 'english'
              ? language
              : "Anglais";
      languageCode = 'english';
    } else if (language == 'arabic') {
      showlanguage = selectedLanguage == 'arabic'
          ? "العربية"
          : selectedLanguage == 'english'
              ? language
              : "Arabe";

      languageCode = 'arabic';
    } else {
      showlanguage = selectedLanguage == 'arabic'
          ? "الفرنسية"
          : selectedLanguage == 'english'
              ? language
              : "french";
      languageCode = 'French';
    }

    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context);
        _saveLanguage(languageCode);
      },
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
            ),
            child: child,
          ),
          Text(language),
          const SizedBox(
            width: 20,
          ),
          if (selectedLanguage == language)
            const Icon(
              Icons.check,
              color: Colors.pink,
            ),
        ],
      ),
    );
  }

  Future<void> _saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', language);

    setState(() {
      selectedLanguage = language;
    });
  }
}
