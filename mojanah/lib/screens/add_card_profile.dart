import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddCardScreenProfile extends StatefulWidget {
  const AddCardScreenProfile({Key? key}) : super(key: key);

  @override
  _AddCardScreenProfileState createState() => _AddCardScreenProfileState();
}

class _AddCardScreenProfileState extends State<AddCardScreenProfile> {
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:
          PopAppBar(title: translate('Ajouter une carte'), color: Colors.black),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Numéro de carte'),
              style: const TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            TextFormField(
              decoration: InputStyles.secondaryInputOutlineDecoration(
                hintText: '1234 5678 9101 1121',
                prefixIcon: Icons.credit_card,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate('Date d\'expiration'),
                        style: const TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        decoration: InputStyles.secondaryInputOutlineDecoration(
                          hintText: 'MM/YY',
                          prefixIcon: Icons.calendar_today,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CVV',
                        style: TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        decoration: InputStyles.secondaryInputOutlineDecoration(
                          hintText: '123',
                          prefixIcon: Icons.lock,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              translate('Nom du titulaire'),
              style: const TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            TextFormField(
              decoration: InputStyles.secondaryInputOutlineDecoration(
                hintText: 'John Doe',
                prefixIcon: Icons.person,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: BtnStyles.primaryBtn(),
                      child: Text(
                        translate('Ajouter la carte'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // text about adding a card
                  Text(
                    translate('Tous les paiements sont sécurisés et cryptés'),
                    style: const TextStyle(
                      fontSize: FontSizes.small,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
