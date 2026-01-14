import 'dart:io';

import 'package:chauffeur/backend/handlers/carModel.dart';
import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateCars extends StatefulWidget {
  final String title;

  UpdateCars(this.title);

  @override
  _UpdateCarsState createState() => _UpdateCarsState();
}

class _UpdateCarsState extends State<UpdateCars> {
  Marque? selectedMarque;
  Marque? selectedModel;
  TextEditingController ColorsController = TextEditingController();
  TextEditingController MatriculeContoller = TextEditingController();
  TextEditingController NombreDePlaceContoller = TextEditingController();
  List<Marque> marques = [];
  Map<String, List<Marque>> models = {};
  String certificatDeCapaciteImage = '';
  String permisDeTaxiImage = '';
  String certificatDimmatriculationImage = '';
  String certificatDassuranceImage = '';
  String controleTechniqueImage = '';
  String defaultImage = '';
  String valid = '-1';
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchMarques();
  }

  BigCar? cardata;
  String? default_car;

  Future<void> GetAllCars() async {
    print(widget.title);
    final prefs = await SharedPreferences.getInstance();

    default_car = prefs.getString('default_car');

    try {
      final response = await http.get(
        Uri.parse("$apiurl/getVehiculeById/${widget.title}"),
        headers: {'Content-Type': 'application/json'},
      );

      print('Response Body:');
      print(response.body);

      if (response.statusCode == 200) {
        List cars = jsonDecode(response.body)['Vehicule'];
        cardata = BigCar.fromJson(cars[0]);

        if (allColors.contains(cardata?.color)) {
          color = cardata?.color;
          ColorsController.text = cardata?.color ?? '';
        }
        MatriculeContoller.text = cardata?.matricule ?? '';
        registrationNumber = cardata?.matricule ?? '';
        print(
            "-------------------------------------------------------------------");
        print(cardata?.assurancedata.toString());
        if (cardata?.assurancedata != null) {
          try {
            selectedDate = DateTime.parse(cardata!.assurancedata!);
          } catch (e) {
            // Handle the error, for example, by setting selectedDate to null
            selectedDate = null;
            print('Error parsing date: $e');
          }
        }

        NombreDePlaceContoller.text = cardata?.numberOfSeats.toString() ?? '';
        seatingCapacity = cardata?.numberOfSeats.toString() ?? '';
        selectedYear = cardata?.year;
        valid = cardata?.valid.toString() ?? '';
        int categoryId = cardata?.categoryId ?? 0;
        Marque? foundMarque = findMarqueById(categoryId);
        if (foundMarque != null) {
          String? key = models.keys.firstWhere(
              (key) => models[key]!.contains(foundMarque),
              orElse: () => "null");

          if (key != "null") {
            marques.forEach((element) {
              if (element.name == key) {
                selectedMarque = (element);
                selectedModel = foundMarque;
              }
            });
            print('Key: $key, Marque: ${foundMarque.name}');
          } else {
            print('Marque found but key not found!');
          }
        } else {
          print('Marque not found!');
        }
        setState(() {});
        print('Data sent to backend successfully');
      } else {
        throw Exception('Failed to send data to backend');
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

  Marque? findMarqueById(int id) {
    Marque? foundMarque;
    models.forEach((key, marques) {
      var marque = marques.firstWhere((marque) => marque.id == id,
          orElse: () => Marque("name", id));
      if (marque.name != "name") {
        foundMarque = marque;
        return;
      }
    });
    return foundMarque;
  }

  Future<void> fetchMarques() async {
    // Call the API to get the list of marques and models

    http.Response response = await http.get(Uri.parse(apiurl + '/marques'));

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
          modelNames.add(Marque(modelData['name'].toString(), modelData['id']));
        }
        marques.add(Marque(marqueName, marqueId));
        models[marqueName] = modelNames;
      }

      await GetAllCars();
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
  List<String> allColors = [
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
  ];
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

  bool _isLoading = false;

  void sendDataToVehiculeStore() async {
    List<String> missingData = [];
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    if (selectedMarque == null) missingData.add("Constructeur");
    if (selectedModel == null) missingData.add("Modèle");
    if (selectedYear == null) missingData.add("Année");
    if (color == null) missingData.add("Couleur");
    if (registrationNumber.isEmpty) missingData.add("Numéro d'immatriculation");
    if (seatingCapacity.isEmpty) missingData.add("Capacité d'assise");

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
    var url = Uri.parse('$apiurl/vehiculeUpdate');
    print(selectedMarque?.name);
    Map<String, Object> body = {
      "constractor_name": selectedMarque?.name ?? "",
      "model": selectedModel?.name ?? "",
      "year": selectedYear ?? "",
      "color": color ?? ' ',
      "matricule": registrationNumber,
      "number_of_seats": seatingCapacity,
      "user_id": userId ?? "2",
      "category_id": selectedMarque?.id.toString() ?? '0',
      "vehicule_id": cardata!.id.toString(),
      "date_expiration_assurance":
          selectedDate?.toString().substring(0, 10) ?? '',
      /*  "capacity_certificate": getImageBase64('Certificat de capacité') ?? "",
      // "taxi_license": getImageBase64('Permis de taxi') ?? "",
      "certificat_immatriculation":
          getImageBase64("Certificat d'immatriculation") ?? "",
      "insurance_certificate": getImageBase64("Certificat d'assurance") ?? "",
      "control_technique": getImageBase64("Contrôle technique") ?? "",
      "image": getImageBase64('Image') ?? "",*/
    };
    if (getImageBase64('Certificat de capacité') != "") {
      await uploadimages({
        "vehicule_id": cardata!.id.toString(),
        "capacity_certificate": getImageBase64('Certificat de capacité') ?? "",
      });
    }
    if (getImageBase64("Certificat d'immatriculation") != "") {
      await uploadimages({
        "vehicule_id": cardata!.id.toString(),
        "certificat_immatriculation":
            getImageBase64("Certificat d'immatriculation") ?? "",
      });
    }
    if (getImageBase64("Certificat d'assurance") != "") {
      await uploadimages({
        "vehicule_id": cardata!.id.toString(),
        "insurance_certificate": getImageBase64("Certificat d'assurance") ?? "",
      });
    }
    if (getImageBase64("Contrôle technique") != "") {
      await uploadimages({
        "vehicule_id": cardata!.id.toString(),
        "control_technique": getImageBase64("Contrôle technique") ?? "",
      });
    }
    if (getImageBase64("Image") != "") {
      await uploadimages({
        "vehicule_id": cardata!.id.toString(),
        "image": getImageBase64('Image') ?? "",
      });
    }

    print('Request Body:');
    body.forEach((key, value) {
      print('$key: $value');
    });
    try {
      http.Response response = await http.post(
        url,
        body: body,
      );
      print(response.body);
      if (response.statusCode == 200) {
        print('Data sent successfully');
        _showCongratulatoryDialog(context);
      } else {
        print('Failed to send data. Status code: ${response.statusCode}');
      }
      setState(() {
        _isLoading =
            false; // Set loading state to false after the operation is completed
      });
    } catch (error) {
      print('Error sending data: $error');
      setState(() {
        _isLoading =
            false; // Set loading state to false after the operation is completed
      });
    }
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
      print(body);
      print("---------------------------------------------------");
      print(response.body);
      if (response.statusCode == 200) {
        print('Data sent successfully');
      } else {
        print('Failed to send data. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error sending data: $error');
    }
  }

  String? getImageBase64(String title) {
    if (imageMap.containsKey(title)) {
      return base64Encode(imageMap[title]!.readAsBytesSync());
    }
    return '';
  }

  Future<void> connectAndDisconnectChauffeur() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "vehicule_id": widget.title,
      "connect": 0,
      "chauffeur_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/connectAndDisconnectChauffeur"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        prefs.setString('default_car', widget.title);
        Navigator.pop(context);
        Navigator.pop(context);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RideListPage(),
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UpdateCars(widget.title),
          ),
        );
      } else {
        print(response.body);
      }
    } catch (error) {
      print('Failed to make the API call: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: Text("Mettre à jour la voiture"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (valid == '0')
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 205, 188, 37),
                      borderRadius: BorderRadius.circular(10.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                          top: 8, bottom: 8, left: 20, right: 20),
                      child: Text(
                        'Voiture non valide',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              if (valid == '1')
                GestureDetector(
                    onTap: () {
                      connectAndDisconnectChauffeur();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Center(
                          child: Container(
                            width: 200,
                            child: Padding(
                              padding: EdgeInsets.only(
                                  top: 8, bottom: 8, left: 10, right: 10),
                              child: Text(
                                default_car == widget.title
                                    ? 'Voiture utilisée'
                                    : "Utiliser cette voiture \n par defaut",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.primaryGreenDark,
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 15,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryGreenDark,
                          ),
                          padding: EdgeInsets.all(4),
                          child: CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: Icon(
                              default_car == widget.title
                                  ? Icons.star
                                  : Icons.upgrade,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    )),
              SizedBox(height: 24),
              _buildDropdownField2(
                value: selectedMarque,
                labelText: 'Marque de voiture',
                items: marques,
                prefixIcon: Icons.directions_car,
                onChanged: (value) {
                  setState(() {
                    selectedMarque = value;
                    selectedModel = null;
                  });
                },
              ),
              if (selectedMarque != null) SizedBox(height: 16),
              if (selectedMarque != null)
                _buildDropdownField2(
                  value: selectedModel,
                  labelText: 'Modèle de voiture',
                  items: models[selectedMarque!.name] ?? [],
                  prefixIcon: Icons.car_rental,
                  onChanged: (value) {
                    setState(() {
                      selectedModel = value;
                    });
                  },
                ),
              SizedBox(height: 16),
              _buildDropdownField(
                labelText: 'Année',
                value: selectedYear,
                items: generateYearsList(),
                prefixIcon: Icons.date_range,
                onChanged: (value) {
                  setState(() {
                    selectedYear = value;
                  });
                },
              ),
              SizedBox(height: 16),
              _buildDropdownFieldcolors(
                  labelText: 'Couleur',
                  prefixIcon: Icons.color_lens,
                  onChanged: (value) {
                    setState(() {
                      color = value;
                    });
                  }),
              SizedBox(height: 16),
              _buildTextField(
                  T: MatriculeContoller,
                  labelText: 'Matricule',
                  prefixIcon: Icons.confirmation_number,
                  onChanged: (value) {
                    setState(() {
                      registrationNumber = value;
                    });
                  }),
              SizedBox(height: 16),
              _buildTextField(
                  T: NombreDePlaceContoller,
                  labelText: 'Nombre de places',
                  prefixIcon: Icons.event_seat,
                  onChanged: (value) {
                    setState(() {
                      seatingCapacity = value;
                    });
                  }),
              SizedBox(height: 32),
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
                    imageUrl: cardata != null ? (getUrl(item, cardata!)) : '',
                    onImagePicked: (title, pickedImage) {
                      imageMap[title] =
                          pickedImage; // Saving the picked image according to the title
                    }),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading =
                        true; // Set loading state to true when button is clicked
                  });
                  sendDataToVehiculeStore();
                },
                style: ElevatedButton.styleFrom(
                  primary: AppColors.primaryGreenDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? Row(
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
                            Icon(
                              Icons.save,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8.0),
                            Text(
                              'Save',
                              style: TextStyle(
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
    required String? value,
    required List<String> items,
    required IconData prefixIcon,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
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
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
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

  List<String> generateYearsList() {
    int currentYear = DateTime.now().year;
    List<String> yearsList = [];
    for (int i = 0; i <= 500; i++) {
      yearsList.add((currentYear - i).toString());
    }
    return yearsList;
  }

  Widget _buildTextField({
    required String labelText,
    required IconData prefixIcon,
    void Function(String)? onChanged,
    required TextEditingController T, // Added onChanged parameter
  }) {
    return TextField(
      controller: T,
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
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(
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
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryGreenDark,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(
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
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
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

  String getUrl(String key, BigCar car) {
    if (key == 'Certificat de capacité') {
      print('Capacity Certificate URL: ${car.capacityCertificateUrl}');
      return car.capacityCertificateUrl;
    } /*else if (key == 'Permis de taxi') {
      print('Taxi License URL: ${car.taxiLicenseUrl}');
      return car.taxiLicenseUrl;
    } */
    else if (key == 'Certificat d\'immatriculation') {
      print('Registration Certificate URL: ${car.registrationCertificateUrl}');
      return car.registrationCertificateUrl;
    } else if (key == 'Certificat d\'assurance') {
      print('Insurance Certificate URL: ${car.insuranceCertificateUrl}');
      return car.insuranceCertificateUrl;
    } else if (key == 'Contrôle technique') {
      print('Technical Control URL: ${car.technicalControlUrl}');
      return car.technicalControlUrl;
    } else if (key == 'Image') {
      print('Image URL: ${car.image}');
      return car.image;
    } else {
      return '';
    }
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
                SizedBox(
                  height: 20,
                ),
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  child: Image.asset(
                    'assets/images/logos/NewLogo.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Car Updated',
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Your car is well updated',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RideListPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    primary: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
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
                SizedBox(height: 16.0),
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
  final String imageUrl; // New field to hold the image URL
  final Function(String, File)? onImagePicked;
  DateTime? selectedDate;
  final Function(DateTime) ondatepicked;
  ImagePickerWidget({
    Key? key,
    required this.title,
    required this.selectedDate,
    required this.ondatepicked,
    this.imageUrl = '',
    this.onImagePicked,
  }) : super(key: key);

  @override
  _ImagePickerWidgetState createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  File? _imageFile;

  Future<void> _getImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      if (widget.onImagePicked != null) {
        widget.onImagePicked!(widget.title, _imageFile!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: _getImage,
          child: AnimatedContainer(
            width: 200,
            height: 200,
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primaryGreenDark),
              borderRadius: BorderRadius.circular(8.0),
              color: Colors.grey.shade100,
            ),
            child: widget.imageUrl.isNotEmpty &&
                    _imageFile == null // Check if imageUrl is not empty
                ? Image.network(
                    widget.imageUrl, // Display image from URL
                    fit: BoxFit.cover,
                  )
                : _imageFile == null
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 28,
                            color: AppColors.primaryGreenDark,
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Tap to Choose Image',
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
                  'Date d\'expiration de certificat d\'assurance',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.primaryGreenDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  widget.selectedDate?.toString().substring(0, 10) ??
                      'Date non choisi',
                  style: TextStyle(
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ],
            ),
          )),
        SizedBox(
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
            colorScheme: ColorScheme.light(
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

  Marque(this.name, this.id);
}
