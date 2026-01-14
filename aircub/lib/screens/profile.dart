import 'dart:convert';
import 'dart:typed_data';

import 'package:aircub/screens/login_view.dart';
import 'package:aircub/view/global-widgets/double_click_exit.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

import '../models/Client/city.dart';
import '../transition/drawer_tr.dart';
import '../transition/signup_tr.dart';
import 'drawer.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String email = '';
  String Nom = '';
  String cityid = '';
  String phone = '';
  final TextEditingController _controller = TextEditingController();
  final TextEditingController new_password = TextEditingController();
  final TextEditingController comfirmed_password = TextEditingController();
  bool _isEditing = false;
  bool visible = false;
  bool newpass = false;
  bool oldpass = false;
  bool _isEditingName = false;
  bool _isEditingpreName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;
  bool _isEditingCity = false;
  bool _isEditingAdress = false;
  bool _isEditingZip = false;
  bool submit1 = false;
  bool submit2 = false;
  String image =
      "https://static-00.iconduck.com/assets.00/profile-circle-icon-2048x2048-cqe5466q.png";
  final bool _isEditingPassword = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreBookingDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _emailController.text = prefs.getString('email') ?? '';
    _nameController.text = prefs.getString('firstname') ?? '';
    _prenameController.text = prefs.getString('lastname') ?? '';
    _phoneController.text = prefs.getString('phone') ?? '';
    _CityController.text = prefs.getString('city') ?? '';
    _AdressController.text = prefs.getString('adresse') ?? '';
    _ZipController.text = prefs.getString('zip') ?? '';
    image = prefs.getString('image') ?? '';
    setState(() {});
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _prenameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _CityController = TextEditingController();
  final TextEditingController _AdressController = TextEditingController();
  final TextEditingController _ZipController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String name = "Name";
  @override
  void initState() {
    super.initState();

    _fetchAndStoreBookingDetails();
    _loadLanguage();
    getCities();
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      email = _prefs.getString('email') ?? 'introuvable';
      phone = _prefs.getString('phone') ?? 'introuvable';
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

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  List<City> moroccanCities = [];
  City? selectedcity;
  Future<void> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('https://app.aircub.ma/api/cities'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> cityData = json.decode(response.body);

        List<City> cities = cityData.map((data) {
          return City(
            id: data['id'],
            name: data['label_fr'].toString(),
            nameAR: data['label_ar'].toString(),
            nameEN: data['label_en'].toString(),
            imageUrl:
                "https://a.travel-assets.com/findyours-php/viewfinder/images/res70/469000/469964-Hassan-Ii-Mosque.jpg",
          );
        }).toList();
        _prefs = await SharedPreferences.getInstance();

        cityid = _prefs.getString('cityid') ?? '';

        print(cities);
        print(cityid);
        setState(() {
          moroccanCities = cities;
          selectedcity =
              cities.firstWhere((city) => city.id.toString() == cityid,
                  orElse: () => City(
                        id: -1,
                        name: 'Default City',
                        imageUrl: '',
                        nameAR: '',
                        nameEN: '',
                      ));
          if (selectedcity != null && selectedcity!.id == -1) {
            selectedcity = null;
          }
        });
      } else {
        print('Error 1 : ${response.statusCode}');
      }
    } catch (error) {
      print('Error 2 : $error');
    }
  }

  Future<void> pickAndEncodeImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      Uint8List _imageBytes = await pickedFile.readAsBytes();
      String _base64Image = base64Encode(_imageBytes);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      print(_base64Image);
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? localId = prefs.getString('id').toString();

        final response = await http.post(
            Uri.parse('https://app.aircub.ma/api/client/client/photo'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': authToken
            },
            body: jsonEncode({"profile": _base64Image}));
        print(response.body);
        if (response.statusCode == 200 || response.statusCode == 201) {
          setState(() {
            image = jsonDecode(response.body)["imageUrl"];
          });
          prefs.setString('image', image);
        } else {
          print('Error 9: ${response.statusCode}');
        }
      } catch (error) {
        print('Error 8: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DoubleClickExit(
      message:
          translate('Appuyez à nouveau pour quitter', AllArabic, AllEnglish),
      screen: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Center(
            child: Image.asset(
              "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
              height: 20,
              color: Color(0xFF005187),
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF005187)),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.transparent),
              onPressed: () {
                // _scaffoldKey.currentState?.openDrawer();
              },
            ),
          ],
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawer: CustomDrawer(currentPage: 9),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Form(
                      key: _formKey1,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                  onTap: () async {
                                    pickAndEncodeImage();
                                  },
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundColor: Colors
                                        .white, // Adjust the avatar background color
                                    child: ClipOval(
                                      child: Image.network(
                                        image,
                                        width:
                                            80, // Set the width to control the size of the image
                                        height:
                                            80, // Set the height to control the size of the image
                                        fit: BoxFit
                                            .cover, // Adjust the BoxFit property as needed
                                      ),
                                    ),
                                  )),
                              SizedBox(width: 25),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.email,
                                        color: Color(0xFF005187),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        email,
                                        style: TextStyle(
                                          color: Color(0xFF005187),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 15),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.phone,
                                        color: Color(0xFF005187),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        phone,
                                        style: TextStyle(
                                          color: Color(0xFF005187),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isEditingName
                                        ? Colors.green.withOpacity(0.5)
                                        : Colors.red.withOpacity(0.5),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                    offset: Offset(
                                        0, 3), // changes position of shadow
                                  ),
                                ],
                              ),
                              margin: EdgeInsets.all(8),
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildEditableTextField(
                                    "Prénom",
                                    translate('Prénom', AllArabic, AllEnglish),
                                    _nameController,
                                    initialValue: Nom,
                                    isEditing: _isEditingName,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildEditableTextField(
                                    "Nom",
                                    translate('Nom', AllArabic, AllEnglish),
                                    _prenameController,
                                    initialValue: Nom,
                                    isEditing: _isEditingpreName,
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    height: 60,
                                    child: DropdownButtonFormField<City>(
                                      decoration: InputDecoration(
                                        labelText: translate(
                                            'Ville', AllArabic, AllEnglish),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      value: selectedcity,
                                      items: moroccanCities
                                          .map<DropdownMenuItem<City>>(
                                              (City value) {
                                        return DropdownMenuItem<City>(
                                          value: value,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0),
                                            child: Text(selectedLanguage ==
                                                    "English"
                                                ? value.nameEN
                                                : selectedLanguage == "Arabic"
                                                    ? value.nameAR
                                                    : value.name),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedcity = value!;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildEditableTextField(
                                    "Adresse",
                                    translate('Adresse', AllArabic, AllEnglish),
                                    _AdressController,
                                    initialValue: phone,
                                    isEditing: _isEditingAdress,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildEditableTextField(
                                    "Phone Number",
                                    translate(
                                        'Téléphone', AllArabic, AllEnglish),
                                    _phoneController,
                                    initialValue: phone,
                                    isEditing: _isEditingPhone,
                                  ),
                                  SizedBox(
                                    height: 8,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isEditingpreName = !_isEditingpreName;
                                        _isEditingName = !_isEditingName;
                                        _isEditingEmail = !_isEditingEmail;
                                        _isEditingPhone = !_isEditingPhone;
                                        _isEditingCity = !_isEditingCity;
                                        _isEditingAdress = !_isEditingAdress;
                                        _isEditingZip = !_isEditingZip;
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _isEditingName
                                              ? Icons.edit
                                              : Icons.lock,
                                          color: _isEditingName
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          _isEditingName
                                              ? translate("Deverrouillé",
                                                  AllArabic, AllEnglish)
                                              : translate("Verrouillé",
                                                  AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: _isEditingName
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        /*  SizedBox(width: 40),
                                        Text(
                                          !_isEditingName
                                              ? translate("Modifier", AllArabic,
                                                  AllEnglish)
                                              : translate("Verrouiller",
                                                  AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: !_isEditingName
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),*/
                                      ],
                                    ),
                                  ),
                                ],
                              )),
                          //  const SizedBox(height: 16),
                          /*   Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isEditingPhone
                                        ? Colors.green.withOpacity(0.5)
                                        : Colors.red.withOpacity(0.5),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                    offset: Offset(
                                        0, 3), // changes position of shadow
                                  ),
                                ],
                              ),
                              margin: EdgeInsets.all(8),
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildEditableTextField(
                                    "Email",
                                    translate('Email', AllArabic, AllEnglish),
                                    _emailController,
                                    initialValue: email,
                                    isEditing: _isEditingEmail,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildEditableTextField(
                                    "Phone Number",
                                    translate('Téléphone', AllArabic, AllEnglish),
                                    _phoneController,
                                    initialValue: phone,
                                    isEditing: _isEditingPhone,
                                  ),
                                  SizedBox(
                                    height: 8,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isEditingEmail = !_isEditingEmail;
                                        _isEditingPhone = !_isEditingPhone;
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _isEditingPhone
                                              ? Icons.edit
                                              : Icons.lock,
                                          color: _isEditingPhone
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          _isEditingPhone ? "Editable" : "Locked",
                                          style: TextStyle(
                                            color: _isEditingPhone
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(width: 40),
                                        Text(
                                          !_isEditingPhone ? "Edit" : "Lock",
                                          style: TextStyle(
                                            color: !_isEditingPhone
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )),*/
                          const SizedBox(height: 16),
                          _buildStyledButton(
                            translate('Enregistrer les modifications',
                                AllArabic, AllEnglish),
                            Icons.settings,
                            onPressed: () {
                              print(_formKey1.currentState!.validate());
                              setState(() {
                                submit1 = true;
                              });
                              if (_formKey1.currentState!.validate()) {
                                makeUpdateProfile();
                              }
                            },
                          ),
                        ],
                      )),
                  const SizedBox(height: 20),
                  Form(
                      key: _formKey2,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _isEditing
                                              ? Colors.green.withOpacity(0.5)
                                              : Colors.red.withOpacity(0.5),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: Offset(0,
                                              3), // changes position of shadow
                                        ),
                                      ],
                                    ),
                                    margin: EdgeInsets.all(8),
                                    padding: EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        TextFormField(
                                          controller: _controller,
                                          obscureText: !visible,
                                          readOnly: !_isEditing,
                                          decoration: InputDecoration(
                                            suffixIcon: IconButton(
                                              icon: Icon(visible
                                                  ? Icons.visibility
                                                  : Icons.visibility_off),
                                              onPressed: () {
                                                setState(() {
                                                  visible = !visible;
                                                });
                                              },
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.all(16),
                                            labelText: translate(
                                                "mot de passe actuel",
                                                AllArabic,
                                                AllEnglish),
                                            errorText: ((_controller
                                                            .text.length <
                                                        6) &&
                                                    submit2)
                                                ? translate(
                                                    'Le mot de passe doit comporter au moins 6 caractères.',
                                                    AllArabic,
                                                    AllEnglish)
                                                : null,
                                          ),
                                        ),
                                        SizedBox(
                                          height: 8,
                                        ),
                                        TextFormField(
                                          controller: new_password,
                                          obscureText: !newpass,
                                          readOnly: !_isEditing,
                                          decoration: InputDecoration(
                                            suffixIcon: IconButton(
                                              icon: Icon(newpass
                                                  ? Icons.visibility
                                                  : Icons.visibility_off),
                                              onPressed: () {
                                                setState(() {
                                                  newpass = !newpass;
                                                });
                                              },
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.all(16),
                                            labelText: translate(
                                                "nouveau mot de passe",
                                                AllArabic,
                                                AllEnglish),
                                            errorText: ((new_password
                                                            .text.length <
                                                        6) &&
                                                    submit2)
                                                ? translate(
                                                    'Le mot de passe doit comporter au moins 6 caractères.',
                                                    AllArabic,
                                                    AllEnglish)
                                                : null,
                                          ),
                                          validator: (value) {
                                            if (value !=
                                                comfirmed_password.text) {
                                              return 'Passwords do not match';
                                            }
                                            return null;
                                          },
                                        ),
                                        SizedBox(
                                          height: 8,
                                        ),
                                        TextFormField(
                                          controller: comfirmed_password,
                                          obscureText: !oldpass,
                                          readOnly: !_isEditing,
                                          decoration: InputDecoration(
                                            suffixIcon: IconButton(
                                              icon: Icon(oldpass
                                                  ? Icons.visibility
                                                  : Icons.visibility_off),
                                              onPressed: () {
                                                setState(() {
                                                  oldpass = !oldpass;
                                                });
                                              },
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.all(16),
                                            labelText: translate(
                                                "confirmation du mot de passe",
                                                AllArabic,
                                                AllEnglish),
                                            errorText: ((comfirmed_password
                                                            .text.length <
                                                        6) &&
                                                    submit2)
                                                ? translate(
                                                    'Le mot de passe doit comporter au moins 6 caractères.',
                                                    AllArabic,
                                                    AllEnglish)
                                                : null,
                                          ),
                                          validator: (value) {
                                            if (value != new_password.text) {
                                              return 'Passwords do not match';
                                            }
                                            return null;
                                          },
                                        ),
                                        SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _isEditing = !_isEditing;
                                            });
                                          },
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _isEditing
                                                    ? Icons.edit
                                                    : Icons.lock,
                                                color: _isEditing
                                                    ? Colors.green
                                                    : Colors.red,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                _isEditing
                                                    ? translate("Deverrouillé",
                                                        AllArabic, AllEnglish)
                                                    : translate("Verrouillé",
                                                        AllArabic, AllEnglish),
                                                style: TextStyle(
                                                  color: _isEditing
                                                      ? Colors.green
                                                      : Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              /*   SizedBox(width: 40),
                                              Text(
                                                !_isEditing
                                                    ? translate("Modifier",
                                                        AllArabic, AllEnglish)
                                                    : translate("Verrouillé",
                                                        AllArabic, AllEnglish),
                                                style: TextStyle(
                                                  color: !_isEditing
                                                      ? Colors.green
                                                      : Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),*/
                                            ],
                                          ),
                                        ),
                                      ],
                                    )),
                              ),
                            ],
                          ),
                        ],
                      )),
                  const SizedBox(height: 16),
                  _buildStyledButton(
                    translate("Changer le mot de passe", AllArabic, AllEnglish),
                    Icons.vpn_key,
                    onPressed: () {
                      setState(() {
                        submit2 = true;
                      });
                      if (_formKey2.currentState!.validate() &&
                          new_password.text == comfirmed_password.text &&
                          new_password.text.length > 7) {
                        save_changes();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _builddeletedButton(
                    translate("Supprimer le compte", AllArabic, AllEnglish),
                    Icons.delete,
                    onPressed: () {
                      DeleteUser();
                    },
                  ),
                  SizedBox(
                    height: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditableTextField(
      String label, String labelText, TextEditingController controller,
      {String? initialValue,
      bool obscureText = false,
      required bool isEditing}) {
    String? errorText;
    if (submit1) {
      switch (label) {
        case 'Prénom':
          if (controller.text.length < 3) {
            errorText = 'Lastname should be at least 3 characters';
          }
          break;
        case 'Nom':
          if (controller.text.length < 3) {
            errorText = 'First name should be at least 3 characters';
          }
          break;
        case 'City':
          if (controller.text.length < 3) {
            errorText = 'City should be at least 3 characters';
          }
          break;
        case 'Adress':
          if (controller.text.length < 6) {
            errorText = 'Adress should be at least 6 characters';
          }
          break;
        case 'Zip':
          if (controller.text.length < 3) {
            errorText = 'Zip should be at least 3 characters';
          }
          break;
      }
    }

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            readOnly: !isEditing,
            obscureText: obscureText,
            decoration: InputDecoration(
              errorText: errorText,
              labelText: labelText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNonEditableText(
      String label, String labelText, String value, IconData icon) {
    return Row(
      children: [
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 16),
          ),
        ),
        SizedBox(width: 8), // Add some spacing between the text and the icon
        IconButton(
          icon: Icon(
            icon,
            color: Colors.green,
          ),
          onPressed: () {
            // Handle the edit action if needed
            // setState(() {
            //   // Update the state or perform other actions when the icon is pressed
            // });
          },
        ),
      ],
    );
  }

  Widget _buildStyledButton(String label, IconData icon,
      {VoidCallback? onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF005187),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        minimumSize: const Size(double.infinity, 50),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24, // Adjust the size as needed
          ),
          SizedBox(width: 8), // Adjust spacing between icon and text
          Text(
            label,
            style: TextStyle(fontSize: 16), // Adjust the font size as needed
          ),
        ],
      ),
    );
  }

  Widget _builddeletedButton(String label, IconData icon,
      {VoidCallback? onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.fromARGB(255, 200, 40, 28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        minimumSize: const Size(double.infinity, 50),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24, // Adjust the size as needed
          ),
          SizedBox(width: 8), // Adjust spacing between icon and text
          Text(
            label,
            style: TextStyle(fontSize: 16), // Adjust the font size as needed
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmationDialog() async {
    bool confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Password Change'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Are you sure you want to change the password?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        visible = true;
                      });
                      Navigator.of(context).pop(true); // User confirmed
                    },
                    child: const Text('Confirm'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false); // User canceled
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );

    if (confirm) {
      // User confirmed, now toggle the editing state
      setState(() {
        _isEditing = !_isEditing;
      });
    }
  }

  Future<void> save_changes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
    /* String? oldName = prefs.getString('name').toString();
      String? oldPhone = prefs.getString('phone').toString();
      String? oldPassword = prefs.getString('password').toString();*/
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? old = _controller.text;
    String? newpass = new_password.text;
    String? congpass = comfirmed_password.text;

    Map<String, String> headers = {
      //'Content-Type': 'application/json',
      'Authorization': authToken,
    };

    try {
      final response = await http.post(
        Uri.parse('https://app.aircub.ma/api/change-password'),
        headers: headers,
        body: {
          "current_password": old,
          "new_password": newpass,
          "confirm_password": congpass,
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Mot de passe bien changé'),
          onDismiss: () {},
        ).show(context);
        prefs.setString('password', newpass);

        print("POST request successful");
        print("Response: ${json.decode(response.body)['message']}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
  }

  makeUpdateProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      //"Content-Type": "application/json",
      'Authorization': authToken,
    };

    try {
      final response = await http.put(
        Uri.parse('https://app.aircub.ma/api/profile/update'),
        headers: headers,
        body: {
          "adresse": _AdressController.text,
          "city": selectedcity!.id.toString(),
          "firstname": _prenameController.text,
          "lastname": _nameController.text,
          "zip": _ZipController.text
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Modification bien enregistrée.'),
          onDismiss: () {},
        ).show(context);

        prefs.setString('firstname', _prenameController.text);
        prefs.setString('lastname', _nameController.text);
        //   prefs.setString('email', emailFromResponse);
        prefs.setString('cityid', selectedcity?.id.toString() ?? "");
        prefs.setString('adresse', _AdressController.text);
        prefs.setString('zip', _ZipController.text);
        prefs.setString('city', _CityController.text);
        print("POST request successful");
        print("Response: ${json.decode(response.body)['message']}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
  }

  Future<void> DeleteUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? old = _controller.text;
    String? newpass = new_password.text;
    String? congpass = comfirmed_password.text;

    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': authToken,
    };

    try {
      final response = await http.delete(
        Uri.parse('https://app.aircub.ma/api/user/delete'),
        headers: headers,
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Votre compt est ien supprimer'),
          onDismiss: () {},
        ).show(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => LoginView(
                    comes: false,
                  )),
        );
        print("POST request successful");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
  }
}
