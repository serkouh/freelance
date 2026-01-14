import 'package:flutter/material.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/theme/input_styles.dart';

class AddCardScreenProfile extends StatelessWidget {
  const AddCardScreenProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        title: const Text('Ajouter une carte'),
        // back button
        leading: Container(
          margin: const EdgeInsets.all(5),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop();
            },
            color: const Color.fromRGBO(14, 114, 85, 1),
          ),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Numéro de carte',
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
                      const Text(
                        'Date d\'expiration',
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
            const Text(
              'Nom du titulaire',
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: BtnStyles.primaryBtn(),
                      child: const Text(
                        'Ajouter la carte',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // text about adding a card
                  const Text(
                    'Tous les paiements sont sécurisés et cryptés',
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
}
