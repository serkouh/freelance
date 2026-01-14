import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../../prestatire_screens/Demande_pres.dart';
import '../../transition/drawer_tr.dart';

class MyDialog extends StatefulWidget {
  @override
  _MyDialogState createState() => _MyDialogState();
}

class _MyDialogState extends State<MyDialog> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  final TextEditingController _textFieldController = TextEditingController();
  String? _errorText;
  String? _selectedItem;
  List<String> _dropdownItems = ['Cash plus', 'Virement banquaire'];
  String? ville;
  String ammount = '';
  double max = 1000;

  Future<void> fetchNotifications() async {
    String url = 'https://app.aircub.ma/api/prestataire/minimum-withdrawal';

    try {
      final response = await http.get(
        Uri.parse(url),
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          max = double.parse(jsonData['minimum_withdrawal']);
        });
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    fetchNotifications();
  }

  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Container(
        height: 300,
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 10),
            Text(
              translate("Créer une demande de retrait", AllArabic, AllEnglish),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005187), // Set text color to orange
              ),
            ),
            SizedBox(height: 20),
            Container(
              height: _errorText == null ? 50 : 70,
              child: TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: translate('Montant *', AllArabic, AllEnglish),
                  errorText: _errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      topLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Color(
                            0xFF005187)), // Set border color to orange when focused
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    ammount = value;
                  });
                },
              ),
            ),
            SizedBox(height: 20),
            Container(
              height: 60,
              child: DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText:
                      translate('Méthode de paiement *', AllArabic, AllEnglish),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Color(
                            0xFF005187)), // Set border color to orange when focused
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: ville,
                items: [
                  'Cash plus',
                  'Virement bancaire',
                ].map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(value),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    ville = value!;
                  });
                },
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  style: ElevatedButton.styleFrom(
                    primary: Color(0xFF005187), // Set button color to orange
                  ),
                  child: Text(
                    translate('Annuler', AllArabic, AllEnglish),
                  ),
                ),
                ElevatedButton(
                    onPressed: () async {
                      String enteredText = ammount;

                      if (enteredText.isEmpty) {
                        setState(() {
                          _errorText =
                              "S'il vous plaît, veuillez entrer un nombre.";
                        });
                        return;
                      } else if (double.parse(enteredText) < max) {
                        setState(() {
                          _errorText = "Le prix minimum est de $max DH.";
                        });
                        return;
                      } else if (ville == null) {
                        setState(() {
                          _errorText = null;
                        });
                        ElegantNotification.error(
                          animationDuration: const Duration(milliseconds: 600),
                          width: 360,
                          notificationPosition:
                              NotificationPosition.bottomCenter,
                          animation: AnimationType.fromBottom,
                          title: const Text('Error'),
                          description: Text("choisir une Méthode de paiement "),
                          onDismiss: () {},
                        ).show(context);
                      } else {
                        setState(() {
                          _errorText = null;
                        });

                        await updatePrestataire();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      primary: Color(0xFF005187), // Set button color to orange
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            )) // Show loading indicator if isLoading is true
                        : Text(
                            translate('Comfirmer', AllArabic, AllEnglish),
                          )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> updatePrestataire() async {
    setState(() {
      _isLoading = true;
    });
    String apiUrl = 'https://app.aircub.ma/api/prestataire/demande';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? Nom = prefs.getString('firstname').toString();
    String? Prenom = prefs.getString('lastname').toString();

    Map<String, dynamic> requestBody = {
      "date": DateTime.now().toString().substring(0, 16),
      "amount": ammount,
      "payment_method": ville
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    final http.Response response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
      body: jsonEncode(requestBody),
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Demande()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mise à jour réussie'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'OK',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Demande()),
              );
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: Solde insuffisant '),
          duration: Duration(seconds: 3), // Adjust the duration as needed
          backgroundColor: Colors.red, // You can change the background color
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'OK',
            onPressed: () {
              // Add any action you want here when the user clicks on the action button.
            },
          ),
        ),
      );
    }
    setState(() {
      _isLoading = false;
    });
  }
}
