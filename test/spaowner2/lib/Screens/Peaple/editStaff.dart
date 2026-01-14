import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spaowner2/Screens/Peaple/ListStaff.dart';
import 'package:spaowner2/Screens/Peaple/staff_class.dart';
import 'package:spaowner2/src/constants/constants.dart';
import '../../translation/drawer_tr.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

// ignore: must_be_immutable
class EditStaff extends StatefulWidget {
  StaffMember staff;

  EditStaff({
    required this.staff,
  });
  @override
  _EditStaffState createState() => _EditStaffState();
}

class _EditStaffState extends State<EditStaff> {
  List<XFile>? imageFileList = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    phone_number = widget.staff.phoneNumber;
    nameController.text = widget.staff.name;
    phoneController.text = widget.staff.phoneNumber;
    name = widget.staff.name;
    image_f = widget.staff.avatarUrl;
  }

  String name = '';
  String phone_number = '';
  String password = 'null';
  String email = '';
  String logo = '';
  String SelectedCity = '';
  final List<SelectedListItem> _listOfCities = [
    SelectedListItem(
      name: "kTokyo",
      value: "TYO",
      isSelected: false,
    ),
    SelectedListItem(
      name: "kNewYork",
      value: "NY",
      isSelected: false,
    ),
    SelectedListItem(
      name: "kLondon",
      value: "LDN",
      isSelected: false,
    ),
    SelectedListItem(name: "kParis"),
    SelectedListItem(name: "kDubai"),
    SelectedListItem(name: "kRome"),
    SelectedListItem(name: "kBarcelona"),
    SelectedListItem(name: "kCologne"),
    SelectedListItem(name: "kMonteCarlo"),
    SelectedListItem(name: "kPuebla"),
    SelectedListItem(name: "kFlorence"),
  ];
  List<String> options = ["kFlorence"];
  XFile? image;
  String image_f = '';

  Future<void> pickAndEncodeImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      Uint8List _imageBytes = await pickedFile.readAsBytes();
      String _base64Image = base64Encode(_imageBytes);
      setState(() {
        logo = _base64Image;
        image = pickedFile;
      });
    }
  }

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(translate("Modifier le personnel")),
        leading: IconButton(
          icon: Icon(Icons.arrow_back), // Icon for back action
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ListStaff()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            _buildTitle(translate('Informations personnelles')),
            SizedBox(height: 10),
            _buildTextFormField(
                translate('Nom'), TextInputType.text, nameController, 1),
            SizedBox(height: 15),
            _buildTextFormField(translate('Numéro de téléphone'),
                TextInputType.number, phoneController, 2),
            SizedBox(height: 20),
            _buildTitle(translate('Mot de passe')),
            SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildpasswordFormField(
                    translate('Mot de passe'),
                    TextInputType.text,
                    passwordController,
                    (String? value) {
                      if (value != null &&
                          value.length < 8 &&
                          value.isNotEmpty) {
                        return 'Le mot de passe doit contenir au moins 8 caractères';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  _buildpasswordFormField(
                    translate('Confirmez le mot de passe'),
                    TextInputType.text,
                    confirmPasswordController,
                    (String? value) {
                      if (value != null &&
                          value != passwordController.text &&
                          passwordController.text.isNotEmpty) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            /*  SizedBox(height: 20),
            _buildTitle('Choisir les salon'),
            SizedBox(height: 10),
            buildOptionsColumn(options),*/
            SizedBox(height: 20),
            _buildTitle(translate('Changer la photo de profile')),
            SizedBox(height: 10),
            _buildImagePicker(),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    StoreStaff();
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                ),
                icon: Icon(Icons.edit, color: Colors.white),
                label: Text(translate('Modifier')),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    print(image_f);
    return GestureDetector(
        onTap: () async {
          pickAndEncodeImage();
        },
        child: CircleAvatar(
          radius: 40,
          backgroundColor: Colors.white, // Adjust the avatar background color
          child: ClipOval(
            child: image == null
                ? Image.network(
                    image_f != ''
                        ? image_f
                        : "https://static-00.iconduck.com/assets.00/profile-circle-icon-2048x2048-cqe5466q.png",
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    File(image!.path),
                    width: 80, // Set the width to control the size of the image
                    height:
                        80, // Set the height to control the size of the image
                    fit: BoxFit.cover, // Adjust the BoxFit property as needed
                  ),
          ),
        ));
  }

  Widget _buildTextFormField(
      String labelText, TextInputType t, TextEditingController C, int index) {
    return Container(
      height: 45,
      child: TextFormField(
        controller: C,
        style: TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: Colors.grey,
              width: 2.0,
            ),
          ),
          filled: true,
          fillColor: Colors.grey[200],
          labelStyle: TextStyle(color: Colors.grey),
        ),
        keyboardType: t,
        onChanged: (value) {
          if (index == 1) {
            setState(() {
              name = value;
            });
          }

          if (index == 2) {
            setState(() {
              phone_number = value;
            });
          }
        },
      ),
    );
  }

  Widget _buildpasswordFormField(String labelText, TextInputType t,
      TextEditingController C, String? Function(String?)? validator) {
    return Container(
      child: TextFormField(
        controller: C,
        style: TextStyle(fontSize: 14),
        obscureText: true,
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: Colors.grey,
              width: 2.0,
            ),
          ),
          filled: true,
          fillColor: Colors.grey[200],
          labelStyle: TextStyle(color: Colors.grey),
        ),
        keyboardType: t,
        validator: validator,
      ),
    );
  }

  Widget _buildSelectedImagesPreview() {
    if (imageFileList == null || imageFileList!.isEmpty) {
      return Container(); // No images selected yet
    }

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      physics: NeverScrollableScrollPhysics(),
      children: List.generate(imageFileList!.length, (index) {
        XFile imageFile = imageFileList![index];
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10), // Rounded corners
              child: Image.file(
                File(imageFile.path),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    imageFileList!.removeAt(index);
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: MainColor,
      ),
    );
  }

  void selectImages() async {
    final List<XFile>? selectedImages = await ImagePicker().pickMultiImage();
    if (selectedImages != null && selectedImages.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {});
  }

  void showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Material(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.white,
            elevation: 5.0,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(
                  color: Color(0xFF005187),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Color(0xFF005187),
                    size: 50,
                  ),
                  SizedBox(height: 20),
                  Text(
                    translate('Félicitations !'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    translate('Service bien cree'),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => ListStaff()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        primary: Color(0xFF005187),
                      ),
                      child: Text(
                        translate('OK'),
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildOptionsColumn(List<String> options) {
    if (options.isEmpty) {
      return GestureDetector(
          onTap: () {
            onTextFieldTap();
          },
          child: Container(
            height: 40,
            width:
                MediaQuery.of(context).size.width * 0.9, // 90% of screen width
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey[200],
            ),
            child: Center(
              child: Text(
                'Taper pour chasir ',
                style: TextStyle(
                  fontSize: 14.0, // Smaller font size
                  color: Colors.black,
                ),
              ),
            ),
          ));
    } else {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 4,
        runSpacing: 0,
        children: options.map((option) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: GestureDetector(
              onTap: () {
                onTextFieldTap();
                print('Option tapped: $option');
              },
              child: Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: MainColor,
                    ),
                    SizedBox(width: 8),
                    Text(
                      option,
                      style: TextStyle(
                        fontSize: 14.0, // Smaller font size
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    }
  }

  void onTextFieldTap() {
    DropDownState(
      DropDown(
        isSearchVisible: true,
        isDismissible: true,
        bottomSheetTitle: Text(
          SelectedCity,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20.0,
          ),
        ),
        submitButtonChild: Text(
          translate('Terminé'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        clearButtonChild: Text(
          translate('Supprimer tout'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        data: _listOfCities,
        selectedItems: (List<dynamic> selectedList) {
          List<String> list = [];
          for (var item in selectedList) {
            if (item is SelectedListItem) {
              list.add(item.name);
            }
          }
          setState(() {
            options = list;
          });
          showSnackBar(list.toString());
        },
        enableMultipleSelection: true,
      ),
    ).showModal(context);
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> StoreStaff() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    // Check if any field is null or empty
    if (name.isEmpty) {
      // Afficher un message d'erreur pour le champ 'nom'
      showError('Le champ du nom est requis.');
      return;
    }
    if (phone_number.isEmpty) {
      // Afficher un message d'erreur pour le champ 'numéro de téléphone'
      showError('Le champ du numéro de téléphone est requis.');
      return;
    }

    // All fields are filled, proceed with API call
    var requestBody = jsonEncode({
      "name": name,
      "phone_number": phone_number,
      "password": password,
      // "email": email,
      "staff_id": widget.staff.id.toString(),
      "image": logo,
    });
    print(requestBody);
    print('Request Body: $requestBody');

    try {
      // Make the API call
      final response = await http.post(
        Uri.parse('$apiurl/api/updateStaff'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': authToken,
        },
        body: requestBody,
      );

      print(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        showSuccessDialog(context);
      } else {
        print(response.body);
      }
    } catch (error) {
      // Handle API call error
      showError('An error occurred while processing your request.');
    }
  }

  void showError(String message) {
    // Display error message to the user using ElegantNotification
    ElegantNotification.error(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: const Text('Error'),
      description: Text(message),
      onDismiss: () {},
    ).show(context);
  }
}
