import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfirmLocationBox extends StatefulWidget {
  const ConfirmLocationBox({
    Key? key,
    required this.onDropOffSelected,
    required this.openSearchBox,
    required this.reservation,
  }) : super(key: key);

  final VoidCallback onDropOffSelected;
  final VoidCallback openSearchBox;
  final ReservationHandler reservation;

  @override
  _ConfirmLocationBoxState createState() => _ConfirmLocationBoxState();
}

class _ConfirmLocationBoxState extends State<ConfirmLocationBox> {
  String selectedLanguage = 'arabic';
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
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Lieu de prise en charge'),
            style: TextStyle(
              fontSize: FontSizes.x3Large,
              fontWeight: FontWeight.w900,
              color: Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 10),
          // this is the search bar
          GestureDetector(
            onTap: () {
              widget.openSearchBox();
            },
            child: Row(
              children: [
                // this is the search icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    size: 28,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
                const SizedBox(width: 10),
                // this is the selected location text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate('Emplacement sélectionné'),
                        style: TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.reservation.getAddressDepartText(),
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // this is the button of confirm location
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                print('Confirm Location');
                widget.onDropOffSelected();
              },
              style: BtnStyles.primaryBtn(),
              child: Text(translate('Confirmer Lieu de prise en charge')),
            ),
          ),
        ],
      ),
    );
  }
}
