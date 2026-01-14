import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/widgets/menu_item.dart';
import 'package:chauffeur/widgets/pop_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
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
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(
        title: translate('À propos'),
        color: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          aboutUs(),
          importantLinks(),
          const Spacer(),
          const SizedBox(height: 16),
          // developer par DEVTI THECHNOLOGIE
          RichText(
            text: TextSpan(
              text: translate('Développé par '),
              style: TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w300,
                color: Colors.grey.shade800,
              ),
              children: [
                TextSpan(
                  text: translate('DEVTI TECHNOLOGIE'),
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget importantLinks() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Liens importants'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          MenuItem(
            onTap: () async {
              String url = "https://mojanah.com/politique";
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            title: translate('Conditions d\'utilisation'),
            icon: Icons.description_outlined,
          ),
          MenuItem.divider(),
          MenuItem(
            onTap: () async {
              String url = "https://mojanah.com/politique";
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            title: translate('Politique de confidentialité'),
            icon: Icons.privacy_tip_outlined,
          ),
          MenuItem.divider(),
          MenuItem(
            onTap: () async {
              String url = "https://mojanah.com/contact";
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            title: translate('Contactez-nous'),
            icon: Icons.contact_support_outlined,
          ),
          MenuItem.divider(),
          MenuItem(
            onTap: () async {
              String url = "https://mojanah.com/about";
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            title: translate('À propos de nous'),
            icon: Icons.info_outline,
          ),
        ],
      ),
    );
  }

  Widget aboutUs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Version CI.1.0.0 (1.0.0+1)'),
            style: TextStyle(
              fontSize: FontSizes.large,
              fontWeight: FontWeight.w300,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            translate(
                'Mo Jannah est une application de covoiturage pour les trajets quotidiens. Elle permet de trouver des trajets partagés pour se déplacer en toute sécurité et à moindre coût.'),
            style: TextStyle(
              fontSize: FontSizes.medium,
              fontWeight: FontWeight.w300,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
