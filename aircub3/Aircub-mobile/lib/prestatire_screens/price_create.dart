import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aircub/prestatire_screens/sold_page.dart';
import 'package:aircub/transition/signup_tr.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:intl/intl.dart';
import '../transition/drawer_tr.dart';

class CreateDemandePage extends StatefulWidget {
  @override
  _CreateDemandePageState createState() => _CreateDemandePageState();
}

class _CreateDemandePageState extends State<CreateDemandePage> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  String? _selectedPaiement;
  File? _justificationImage;
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  final TextEditingController _commentaireController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  void _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> English) {
    if (selectedLanguage == "English") {
      return English[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          translate('Créer Une Demande De Solde', AllArabic, AllEnglish),
        ),
        backgroundColor: Color(0xFF005187),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 16,
              ),
              buildTextFieldWithHeight(_montantController,
                  label: translate('Montant', AllArabic, AllEnglish),
                  isNumeric: true),
              buildDateField(
                _dateController,
                label: translate('Date', AllArabic, AllEnglish),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  translate('Paiement', AllArabic, AllEnglish),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  height: 60,
                  child: DropdownButtonFormField<String>(
                    hint: Text(
                      translate("Méthode de paiement", AllArabic, AllEnglish),
                    ),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    value: _selectedPaiement,
                    items: ['Cash plus', 'Virement banquaire']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            value,
                            // style: TextStyle(color: Color(0xFF005187)),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPaiement = value!;
                      });
                    },
                  ),
                )
              ]),
              SizedBox(height: 16),
              buildTextFieldWithHeight(
                _commentaireController,
                label: translate('Commentaire', AllArabic, AllEnglish),
                lines: 3,
              ),
              buildImageField(_justificationImage),
              SizedBox(height: 12),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (_isLoading == false) {
                      await createPrestatire();
                    }
                  },
                  icon: Icon(
                    Icons.add,
                    color: Colors.white,
                  ), // Customize the icon
                  label: _isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          )) // Show loading indicator if isLoading is true
                      : Text(
                          translate('Créer', AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.white),
                        ),
                  style: ElevatedButton.styleFrom(
                    primary: Color(0xFF005187), // Set button color to blue
                    elevation: 8, // Add shadow
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          10.0), // Adjust border radius as needed
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextFieldWithHeight(
    TextEditingController controller, {
    String label = '',
    bool isNumeric = false,
    bool heightCondition = false,
    int lines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translate(label, AllArabic, AllEnglish),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF005187),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: lines == 1
              ? (heightCondition ? 80 : 50)
              : (heightCondition ? 130 : 100),
          child: TextFormField(
            keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
            controller: controller,
            minLines: lines == 1 ? null : 2,
            maxLines: lines,
            decoration: InputDecoration(
              labelText: translate(label, AllArabic, AllEnglish),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  topLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
            onChanged: (value) {
              // Handle onChanged if needed
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                if (!heightCondition) {
                  return '$label cannot be empty';
                }
              }
              return null;
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget buildDateField(TextEditingController controller, {String label = ''}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translate(label, AllArabic, AllEnglish),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF005187),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 50,
          child: InkWell(
            onTap: () async {
              await pickDate(context, controller);
            },
            child: IgnorePointer(
              child: TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: translate(label, AllArabic, AllEnglish),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      topLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '$label cannot be empty';
                  }
                  return null;
                },
              ),
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Future<void> pickDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? selectedDate = await showDatePicker(
      locale: selectedLanguage == "English"
          ? Locale('en', '')
          : selectedLanguage == "Arabic"
              ? Locale('ar', '')
              : Locale("fr", 'FR'),
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFF005187), // Set primary color to blue
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF005187), // Set primary color to blue
            ),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && selectedDate != DateTime.now()) {
      // Format the selected date and update the controller
      String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
      controller.text = formattedDate;
    }
  }

  Widget buildImageField(File? image) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translate('Justification', AllArabic, AllEnglish),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF005187),
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            await pickImage();
          },
          child: Container(
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12.0),
                      child: image.path.endsWith('.pdf') // Check if it's a PDF
                          ? Center(
                              child: Text(
                                '${image.path.split('/').last}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : Container(
                              height: 100,
                              width: 100,
                              child: Image.file(
                                image,
                                fit: BoxFit.cover,
                              )),
                    )
                  : Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 20,
                          color: Colors.grey[500],
                        ),
                      ),
                    )),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Future<void> pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.camera),
                title: Text(
                  translate('Prendre une photo', signup_arabic, signup_english),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.camera);
                  setState(() {
                    _justificationImage = File(pickedFile!.path);
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.image),
                title: Text(
                  translate('Sélectionner depuis la galerie', signup_arabic,
                      signup_english),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.gallery);
                  setState(() {
                    _justificationImage = File(pickedFile!.path);
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.picture_as_pdf),
                title: Text(
                  translate(
                      'Sélectionner un PDF', signup_arabic, signup_english),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  FilePickerResult? result =
                      await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf'],
                  );
                  setState(() {
                    if (result != null && result.files.isNotEmpty) {
                      _justificationImage = File(result.files.first.path!);
                    }
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> createPrestatire() async {
    setState(() {
      _isLoading = true;
    });
    if (_justificationImage == null ||
        _montantController.text.isEmpty ||
        _selectedPaiement == null ||
        _commentaireController.text.isEmpty) {
      print(_isLoading);
      String? missingField;

      if (_justificationImage == null) {
        missingField = 'Justification Image';
      } else if (_montantController.text.isEmpty) {
        missingField = 'Montant';
      } else if (_selectedPaiement == null) {
        missingField = 'Selected Paiement';
      } else if (_commentaireController.text.isEmpty) {
        missingField = 'Commentaire';
      }

      if (missingField != null) {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description:
              Text('Veuillez remplir le champ obligatoire : $missingField.'),
          onDismiss: () {},
        ).show(context);
        setState(() {
          _isLoading = false;
        });
        return;
      }
    }

    String apiUrl =
        'https://app.aircub.ma/api/prestataire/gestion-prestataire-solde';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String authToken = "Bearer " + prefs.getString('authToken').toString();
    String? id = prefs.getString('id').toString();
    String? base64Image1;

    Uint8List imageBytes = File(_justificationImage!.path).readAsBytesSync();
    base64Image1 = base64Encode(imageBytes);
    Map<String, dynamic> requestBody = {
      "amount": _montantController.text,
      "payment_method": _selectedPaiement,
      "comment": _commentaireController.text,
      "prestataire_id": id,
      "justification": base64Image1,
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

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      ElegantNotification.success(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Success'),
        description: const Text('ajout sucess'),
        onDismiss: () {},
      ).show(context);
      Future.delayed(Duration(seconds: 1), () {
        // Navigate to another page after 1 second
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => sold_page()),
        );
      });
    } else {
      print('Error: ${response.body}');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(" ${response.body}"),
        onDismiss: () {},
      ).show(context);
    }
    setState(() {
      _isLoading = false;
    });
  }
}
