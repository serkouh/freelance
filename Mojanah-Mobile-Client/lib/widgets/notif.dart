import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/screens/home_screen.dart';
import 'package:mojanah/theme/app_colors.dart';

class CustomDialog extends StatefulWidget {
  final DialogItem dialogItem;
  ReservationHandler reservation;
  final VoidCallback onDropOffSelected;
  final Function(bool value) stopandcontinue;

  CustomDialog({
    Key? key,
    required this.dialogItem,
    required this.onDropOffSelected,
    required this.reservation,
    required this.stopandcontinue,
  }) : super(key: key);

  @override
  _CustomDialogState createState() => _CustomDialogState();
}

class _CustomDialogState extends State<CustomDialog> {
  bool showDetails = true;
  int countdown = 30;
  double progress = 1.0;
  late Timer timer;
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
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    super.initState();
    startTimer();
    _loadLanguage();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown > 0) {
        setState(() {
          countdown--;
          progress = countdown / 30;
        });
      } else {
        timer.cancel();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image(
              image: AssetImage(widget.dialogItem.type == "EnterZone"
                  ? 'assets/images/icons/dwads.png'
                  : 'assets/images/icons/wwwwwwwww.png'),
              width: 100,
              height: 100,
            ),
            const SizedBox(height: 16),
            Text(
              translate(widget.dialogItem.title),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.primaryGreenDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              translate(widget.dialogItem.message),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
