import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RadiationZoneDialog extends StatefulWidget {
  final Function(int) onSelect;
  ReservationHandler reservation;

  RadiationZoneDialog({super.key, 
    required this.onSelect,
    required this.reservation,
  });

  @override
  _RadiationZoneDialogState createState() => _RadiationZoneDialogState();
}

class _RadiationZoneDialogState extends State<RadiationZoneDialog> {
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

  int _selectedSeats = 5;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return /*Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child:*/
        contentBox(context);
    //);
  }

  contentBox(context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(height: 10),
          Text(
            translate('Choisissez la zone de radiation'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.remove,
                  size: 30,
                ),
                onPressed: () {
                  setState(() {
                    if (_selectedSeats > 1) {
                      _selectedSeats--;
                      widget.reservation.radiat = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
              const SizedBox(width: 10),
              Text(
                '$_selectedSeats Km',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: const Icon(
                  Icons.add,
                  size: 30,
                ),
                onPressed: () {
                  setState(() {
                    if (_selectedSeats < 20) {
                      _selectedSeats++;
                      widget.reservation.radiat = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
