import 'dart:io';

import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateCar extends StatefulWidget {
  final bool parameter;

  const CreateCar({super.key, required this.parameter});

  @override
  _CreateCarState createState() => _CreateCarState();
}

class _CreateCarState extends State<CreateCar> {
  Marque? selectedMarque;
  Marque? selectedModel;
  DateTime? selectedDate;

  List<Marque> marques = [];
  Map<String, List<Marque>> models = {};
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
    super.initState();
    fetchMarques();
    _loadLanguage();
  }

  String error = '';
  bool _isLoading = false;

  Future<void> fetchMarques() async {
    // Call the API to get the list of marques and models

    http.Response response = await http.get(Uri.parse('$apiurl/marques'));

    if (response.statusCode == 200) {
      // Decode the JSON response
      Map<String, dynamic> data = jsonDecode(response.body);

      // Extract marques and models from the response
      List<dynamic> marqueList = data['Marque'];
      for (var marqueData in marqueList) {
        String marqueName = marqueData['name'];
        int marqueId = marqueData[
            'id']; // Assuming 'id' is the key for marque ID in your API response
        List<dynamic> modelList = marqueData['model_of_marques'];
        List<Marque> modelNames = [];

        for (var modelData in modelList) {
          modelNames.add(Marque(modelData['name'].toString(), modelData['id'],
              modelData['category_id']));
        }
        marques.add(Marque(marqueName, marqueId, 0));
        models[marqueName] = modelNames;
      }

      selectedMarque = marques.first;

      // Update UI
      setState(() {});
    } else {
      throw Exception('Failed to load marques and models');
    }
  }

  String? selectedYear;
  String? color;
  String registrationNumber = '';
  String seatingCapacity = '';
  final Map<String, File> imageMap = {};

  void printFieldValues() {
    print('Car marque: $selectedMarque');
    print('Car Model: $selectedModel');
    print('Année: $selectedYear');
    print('Couleur: $color');
    print('Matricule: $registrationNumber');
    print('Nombre de places: $seatingCapacity');

    imageMap.forEach((title, file) {
      print('$title: $file');
    });
  }

  void sendDataToVehiculeStore() async {
    try {
      setState(() {
        error = 'start';
      });
      List<String> missingData = [];
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id2');
      if (selectedMarque == null) missingData.add("Constructeur");
      if (selectedModel == null) missingData.add("Modèle");
      if (selectedYear == null) missingData.add("Année");
      if (color == null) missingData.add("Couleur");
      if (selectedDate.toString().length < 9) {
        missingData.add("date exriration");
      }
      if (registrationNumber.isEmpty) {
        missingData.add("Numéro d'immatriculation");
      }
      if (seatingCapacity.isEmpty) missingData.add("Capacité d'assise");

      // Vérifier les images manquantes
      if (getImageBase64('Certificat de capacité') == null) {
        missingData.add("Certificat de capacité");
      }
      /*if (getImageBase64('Permis de taxi') == null)
      missingData.add("Permis de taxi");*/
      if (getImageBase64("Certificat d'immatriculation") == null) {
        missingData.add("Certificat d'immatriculation");
      }
      if (getImageBase64("Certificat d'assurance") == null) {
        missingData.add("Certificat d'assurance");
      }
      if (getImageBase64("Contrôle technique") == null) {
        missingData.add("Contrôle technique");
      }
      if (getImageBase64('Image') == null) missingData.add("Image");
      setState(() {
        error = 'verifiyed';
      });
      if (missingData.isNotEmpty) {
        // Afficher une notification toast pour les données manquantes
        Fluttertoast.showToast(
            msg: 'Données manquantes: ${missingData.join(", ")}',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red);
        setState(() {
          _isLoading =
              false; // Set loading state to false after the operation is completed
        });
        return;
      }

      String url = '$apiurl/vehiculeStore';
      print(selectedMarque?.name);
      Map<String, Object> body = {
        "constractor_name": selectedMarque?.name ?? "",
        "model": selectedModel?.name ?? "",
        "year": selectedYear ?? "",
        "color": color ?? ' ',
        "matricule": registrationNumber,
        "number_of_seats": seatingCapacity,
        "user_id": userId ?? "2",
        "category_id": selectedModel?.catID.toString() ?? '0',
        "date_expiration_assurance": selectedDate.toString().substring(0, 10),
        /* "capacity_certificate": getImageBase64('Certificat de capacité') ?? "",
        // "taxi_license": getImageBase64('Permis de taxi') ?? "",
        "certificat_immatriculation":
            getImageBase64("Certificat d'immatriculation") ?? "",
        "insurance_certificate": getImageBase64("Certificat d'assurance") ?? "",
        "control_technique": getImageBase64("Contrôle technique") ?? "",
        "image": getImageBase64('Image') ?? "",*/
      };

      print('Request Body:');
      body.forEach((key, value) {
        print('$key: $value');
      });
      setState(() {
        error = 'body';
      });
      final response = await http.post(
        Uri.parse(url),
        body: json.encode(body),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
      );
      setState(() {
        error = 'sent';
      });
      print(response.body);
      if (response.statusCode == 200) {
        print('Data sent successfully');
        String id = jsonDecode(response.body)['Vehicule']['id'].toString();
        await uploadimages({
          "vehicule_id": id,
          "capacity_certificate":
              getImageBase64('Certificat de capacité') ?? "",
        });
        await uploadimages({
          "vehicule_id": id,
          "certificat_immatriculation":
              getImageBase64("Certificat d'immatriculation") ?? "",
        });
        await uploadimages({
          "vehicule_id": id,
          "insurance_certificate":
              getImageBase64("Certificat d'assurance") ?? "",
        });
        await uploadimages({
          "vehicule_id": id,
          "control_technique": getImageBase64("Contrôle technique") ?? "",
        });
        await uploadimages({
          "vehicule_id": id,
          "image": getImageBase64('Image') ?? "",
        });
        _showCongratulatoryDialog(context);
      } else {
        print('Failed to send data. Status code: ${response.statusCode}');
        setState(() {
          error = response.body;
        });
        Fluttertoast.showToast(
          msg: 'Failed to send data. Status code: ${response.statusCode}',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
        );
      }
      setState(() {
        _isLoading =
            false; // Set loading state to false after the operation is completed
      });
    } catch (errr, stackTrace) {
      print('Error sending data: $errr');
      print(stackTrace);
      setState(() {
        error = errr.toString();
      });
      Fluttertoast.showToast(
        msg: 'Error sending data: $errr',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
      );
      setState(() {
        _isLoading =
            false; // Set loading state to false after the operation is completed
      });
    }
  }

  String? getImageBase64(String title) {
    if (imageMap.containsKey(title)) {
      return base64Encode(imageMap[title]!.readAsBytesSync());
    }
    return null;
  }

  Future uploadimages(Map<String, Object> body) async {
    var url = Uri.parse('$apiurl/uplodeDocsVehicule');
    print(selectedMarque?.name);

    print('Request Body:');
    body.forEach((key, value) {
      print('$key: $value');
    });
    try {
      http.Response response = await http.post(
        url,
        body: body,
      );

      if (response.statusCode == 200) {
        print('Data sent successfully');
      } else {
        print('Failed to send data. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error sending data: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: Text(translate("Créer une voiture")),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildDropdownField2(
                value: selectedMarque,
                labelText: translate('Marque de voiture'),
                items: marques,
                prefixIcon: Icons.directions_car,
                onChanged: (value) {
                  setState(() {
                    selectedMarque = value;
                    selectedModel = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (selectedMarque != null)
                _buildDropdownField2(
                  value: selectedModel,
                  labelText: translate('Modèle de voiture'),
                  items: models[selectedMarque!.name] ?? [],
                  prefixIcon: Icons.car_rental,
                  onChanged: (value) {
                    setState(() {
                      selectedModel = value;
                    });
                  },
                ),
              const SizedBox(height: 16),
              _buildDropdownField(
                labelText: translate('Année'),
                items: generateYearsList(),
                prefixIcon: Icons.date_range,
                onChanged: (value) {
                  setState(() {
                    selectedYear = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildDropdownFieldcolors(
                  labelText: translate('Couleur'),
                  prefixIcon: Icons.color_lens,
                  onChanged: (value) {
                    setState(() {
                      color = value;
                    });
                  }),
              const SizedBox(height: 16),
              _buildTextField(
                  labelText: translate('Matricule'),
                  prefixIcon: Icons.confirmation_number,
                  onChanged: (value) {
                    setState(() {
                      registrationNumber = value;
                    });
                  }),
              const SizedBox(height: 16),
              _buildTextField(
                  labelText: translate('Nombre de places'),
                  prefixIcon: Icons.event_seat,
                  type: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      seatingCapacity = value;
                    });
                  }),
              const SizedBox(height: 32),
              // Images with descriptions
              for (var item in [
                'Certificat de capacité',
                // 'Permis de taxi',
                'Certificat d\'immatriculation',
                'Certificat d\'assurance',
                'Contrôle technique',
                'Image'
              ])
                ImagePickerWidget(
                    ondatepicked: (DateTime) {
                      setState(() {
                        selectedDate = DateTime;
                      });
                    },
                    selectedDate: selectedDate,
                    title: item,
                    onImagePicked: (title, pickedImage) {
                      imageMap[title] =
                          pickedImage; // Saving the picked image according to the title
                    }),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });

                  sendDataToVehiculeStore();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreenDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            CircularProgressIndicator(
                              // Show loading indicator when isLoading is true
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            )
                          ])
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12.0, horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.save,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              translate('Enregistrer'),
                              style: const TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String labelText,
    required List<String> items,
    required IconData prefixIcon,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: labelText,
        hintText: 'Select $labelText',
        hintStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.grey.shade600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 20,
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: const OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        prefixIcon: Icon(
          prefixIcon,
          size: 28,
          color: AppColors.primaryGreenDark,
        ),
      ),
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

// Generate a list of years from 20 years ago until the current year
  List<String> generateYearsList() {
    int currentYear = DateTime.now().year;
    List<String> yearsList = [];
    for (int i = 0; i <= 20; i++) {
      yearsList.add((currentYear - i).toString());
    }
    return yearsList;
  }

  Widget _buildTextField(
      {required String labelText,
      required IconData prefixIcon,
      void Function(String)? onChanged,
      TextInputType? type}) {
    return TextField(
      keyboardType: type,
      cursorColor: AppColors.primaryGreenDark,
      onChanged:
          onChanged, // Pass the onChanged callback to the TextField widget
      decoration: InputDecoration(
        labelText: labelText,
        hintText: labelText,
        prefixIcon: Icon(prefixIcon, color: AppColors.primaryGreenDark),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: const OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(
          color: AppColors.primaryGreenDark,
        ),
      ),
    );
  }

  Widget _buildDropdownFieldcolors({
    required String labelText,
    required IconData prefixIcon,
    void Function(String?)? onChanged, // Added onChanged parameter
  }) {
    List<String> carColors = [
      'Blanc',
      'Noir',
      'Gris',
      'Bleu',
      'Rouge',
      'Vert',
      'Jaune',
      'Orange',
      'Marron',
      'Beige'
    ]; // List of famous car colors in French

    return DropdownButtonFormField<String>(
      value: color,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: labelText,
        prefixIcon: Icon(
          prefixIcon,
          color: AppColors.primaryGreenDark,
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: const OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(
          color: AppColors.primaryGreenDark,
        ),
      ),
      items: carColors.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
    );
  }

  Widget _buildDropdownField2({
    required String labelText,
    required Marque? value,
    required List<Marque> items, // Change type to List<Marque>
    required IconData prefixIcon,
    required Function(Marque?) onChanged,
  }) {
    return DropdownButtonFormField<Marque>(
      // Change DropdownButtonFormField type
      value: value,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: 'Select $labelText',
        hintStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.grey.shade600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 20,
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: const OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        prefixIcon: Icon(
          prefixIcon,
          size: 28,
          color: AppColors.primaryGreenDark,
        ),
      ),
      items: items.map((Marque marque) {
        // Map over Marque objects
        return DropdownMenuItem<Marque>(
          // Change DropdownMenuItem type
          value: marque,
          child: Text(marque.name), // Access name property
        );
      }).toList(),
      onChanged: (Marque? value) {
        // Change onChanged parameter type
        onChanged(value); // Call onChanged with name property
      },
    );
  }

  _showCongratulatoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  child: Image.asset(
                    'assets/images/logos/NewLogo.png',
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate('Car Created'),
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    translate('Your car is under review'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () {
                    if (widget.parameter) {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RideListPage(),
                        ),
                      );
                    } else {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RideListPage()),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ImagePickerWidget extends StatefulWidget {
  final String title;
  DateTime? selectedDate;

  final Function(String, File)? onImagePicked;
  final Function(DateTime) ondatepicked; // Updated function parameter

  ImagePickerWidget({
    Key? key,
    required this.title,
    required this.selectedDate,
    required this.ondatepicked,
    this.onImagePicked,
  }) : super(key: key);

  @override
  _ImagePickerWidgetState createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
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

  File? _imageFile;
  Future<void> _getImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      if (widget.onImagePicked != null) {
        widget.onImagePicked!(
            widget.title, _imageFile!); // Pass title along with the image file
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translate(widget.title),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _getImage,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primaryGreenDark),
              borderRadius: BorderRadius.circular(8.0),
              color: Colors.grey.shade100,
            ),
            child: _imageFile == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.camera_alt,
                        size: 28,
                        color: AppColors.primaryGreenDark,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        translate('Tap to Choose Image'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )
                : Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryGreenDark),
                      borderRadius: BorderRadius.circular(8.0),
                      color: Colors.grey.shade200,
                    ),
                    child: Image.file(
                      _imageFile!,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        if (widget.title == 'Certificat d\'assurance')
          Center(
              child: GestureDetector(
            onTap: () => _selectDate(context),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  translate('Date d\'expiration de certificat d\'assurance'),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.primaryGreenDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.selectedDate?.toString().substring(0, 10) ??
                      translate('Date non choisi'),
                  style: const TextStyle(
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ],
            ),
          )),
        const SizedBox(
          height: 24,
        )
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreenDark, // Use your green color here
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != widget.selectedDate) {
      setState(() {
        widget.selectedDate = picked;
        widget.ondatepicked(picked);
      });
    }
  }
}

class Marque {
  final String name;
  final int id;
  final int catID;
  Marque(this.name, this.id, this.catID);
}
