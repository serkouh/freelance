import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PassengersWidget extends StatefulWidget {
  const PassengersWidget({
    Key? key,
    //  required this.dropOffSheetController,
    required this.onDropOffSelected,
    required this.reservation,
  }) : super(key: key);

  final VoidCallback onDropOffSelected;
  final ReservationHandler reservation;
  // DraggableScrollableController dropOffSheetController;

  @override
  _PassengersWidgetState createState() => _PassengersWidgetState();
}

class _PassengersWidgetState extends State<PassengersWidget> {
  int _selectedSeats = 1;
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
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: DragHandle(),
          ),
          const SizedBox(height: 10),
          Text(
            translate("Combien de places ?"),
            style: TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.w900,
              color: Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 20),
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
                      widget.reservation.passengers = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
              const SizedBox(width: 10),
              Text(
                '$_selectedSeats',
                style: const TextStyle(
                  fontSize: FontSizes.large,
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
                    if (_selectedSeats < 6) {
                      _selectedSeats++;
                      widget.reservation.passengers = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                print('Confirm Seats: $_selectedSeats');
                widget.onDropOffSelected();
              },
              style: BtnStyles.primaryBtn(),
              child: Text(translate("réserver le trajet")),
            ),
          ),
        ],
      ),
    );
    /* },
    );*/
  }
}
