/*import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({Key? key}) : super(key: key);

  @override
  _AddCardScreenState createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'french';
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
      appBar: AppBar(
        backgroundColor: Colors.green.shade50,
        elevation: 0,
        title: Text(translate('Ajouter une carte')),
        // back button
        leading: Container(
          margin: const EdgeInsets.all(5),
          child: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop();
            },
            color: Color.fromRGBO(14, 114, 85, 1),
          ),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Numéro de carte'),
              style: TextStyle(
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
                        style: TextStyle(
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
              style: TextStyle(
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
                  Container(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: BtnStyles.primaryBtn(),
                      child: Text(
                        translate('Ajouter la carte'),
                        style: TextStyle(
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
                    style: TextStyle(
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
}*/