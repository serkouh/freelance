import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThreeStepDialog extends StatefulWidget {
  final String parameter;

  const ThreeStepDialog(this.parameter, {super.key});

  @override
  _ThreeStepDialogState createState() => _ThreeStepDialogState();
}

class _ThreeStepDialogState extends State<ThreeStepDialog> {
  int _currentStep = 0;
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  String _errorText = '';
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
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      content: SingleChildScrollView(
        child: _buildStepContent(),
      ),
      actions: <Widget>[
        if (_currentStep != 0)
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _currentStep--;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[200],
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreenDark),
              label: Text(
                translate('Back'),
                style: const TextStyle(color: AppColors.primaryGreenDark),
              ),
            ),
          ),
        ElevatedButton.icon(
          onPressed: () async {
            if (_validateStep()) {
              if (_currentStep == 1) {
                String result = await ProfileHandler().SendReclamation(
                    _descriptionController.text,
                    _subjectController.text,
                    widget.parameter);
                if (result == '') {
                  showerror(context);
                } else {
                  showsucess(context);
                }
              } else {
                setState(() {
                  _currentStep++;
                });
              }
            } else {
              setState(() {
                _errorText = 'Ce champ est obligatoire';
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreenDark,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: Icon(_currentStep == 1 ? Icons.send : Icons.arrow_forward),
          label: Text(translate(_currentStep == 1 ? 'Submit' : 'Next')),
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(translate("Étape 1 : Saisissez le sujet"),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _subjectController,
              decoration: InputStyles.primaryInputDecoration(
                hintText: translate('Suject'),
                prefixIcon: Icons.category,
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(translate('Étape 2 : Saisissez la Description'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descriptionController,
              decoration: InputStyles.primaryInputDecoration(
                hintText: translate('Description'),
                prefixIcon: Icons.description,
              ),
            ),
          ],
        );

      default:
        return Container();
    }
  }

  bool _validateStep() {
    String errorText = '';
    print(_subjectController.text);
    errorText = '';
    if (_subjectController.text.isEmpty && _currentStep == 0) {
      errorText = 'Suject est obligatoire';
    } else if (_descriptionController.text.isEmpty && _currentStep == 1) {
      errorText = 'Description est obligatoire';
    } else if (_referenceController.text.isEmpty && _currentStep == 2) {
      errorText = 'Reference est obligatoire';
    }

    if (errorText.isNotEmpty) {
      Fluttertoast.showToast(
        msg: errorText,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return false;
    } else {
      // Proceed with form submission
      // For example:
      // _submitForm();
      return true;
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  showsucess(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0), // Set border radius here
          ),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primaryGreenDark,
                  size: 100,
                ),
                const SizedBox(height: 20.0),
                Text(
                  translate('Reclamalation bien envoye'),
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20.0),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  showerror(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0), // Set border radius here
          ),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red.shade900,
                  size: 100,
                ),
                const SizedBox(height: 20.0),
                Text(
                  translate('Échec d\'envoi de réclamation'),
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5.0),
                Text(
                  translate('Vérifiez la référence de réclamation'),
                  style: const TextStyle(
                    fontSize: 14.0,
                  ),
                ),
                const SizedBox(height: 20.0),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
