import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Logins/login_view.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

import '../Logins/drawer.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String email = '';
  String Nom = '';
  String phone = '';
  final TextEditingController _controller = TextEditingController();
  final TextEditingController new_password = TextEditingController();
  final TextEditingController comfirmed_password = TextEditingController();
  bool _isEditing = true;
  bool visible = false;
  bool newpass = false;
  bool oldpass = false;
  bool _isEditingName = true;
  bool _isEditingpreName = true;
  bool _isEditingEmail = true;
  bool _isEditingPhone = true;
  bool _isEditingCity = true;
  bool _isEditingAdress = true;
  bool _isEditingZip = true;
  bool submit1 = false;
  bool submit2 = false;
  String image =
      "https://static-00.iconduck.com/assets.00/profile-circle-icon-2048x2048-cqe5466q.png";
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreBookingDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _emailController.text = prefs.getString('email') ?? '';
    _nameController.text = prefs.getString('name') ?? '';
    _prenameController.text = prefs.getString('lastname') ?? '';
    _phoneController.text = prefs.getString('phone') ?? '';
    _CityController.text = prefs.getString('city') ?? '';
    _AdressController.text = prefs.getString('adresse') ?? '';
    _ZipController.text = prefs.getString('zip') ?? '';
    image = Prefs.getUserImage();

    setState(() {});
  }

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
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      Nom = Prefs.getUserName() ?? 'introuvable';
      email = _prefs.getString('email') ?? 'introuvable';
      phone = _prefs.getString('phone') ?? 'introuvable';
    });
  }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key, Map<String, String> Arabic, Map<String, String> Eglish) {
  //   if (selectedLanguage == "English") {
  //     return Eglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     return Arabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  Future<void> pickAndEncodeImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      Uint8List _imageBytes = await pickedFile.readAsBytes();
      String _base64Image = base64Encode(_imageBytes);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        final payload = jsonEncode({
          "user_id": Prefs.getUserId(),
          "name": Prefs.getUserName(),
          "phone": _prefs.getString('phone'),
          "image": _base64Image,
        });
        final response = await http.post(
          Uri.parse('$apiurl/api/auth/editProfil'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken
          },
          body: payload,
        );

        DevLogger.log(payload);
        DevLogger.log(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          setState(() {
            // image = jsonDecode(response.body)["imageUrl"];
            image = pickedFile.path;
          });
          DevLogger.log(image);
          prefs.setString('image', image);
        } else {
          print('Error 9: ${response.statusCode}');
        }
      } catch (error) {
        print('Error 8: $error');
      }
    }
  }

  void _handleAccountDeletion() async {
    final isAccountDeleted = await showDialog<bool>(
      barrierDismissible: true,
      context: context,
      builder: (context) {
        return Container(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 8,
                right: 8,
              ),
              child: Card(
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Center(
                              child: Text(
                                "Supprimer mon compte".tr(context),
                                style: TextStyle(
                                    color: Color.fromARGB(255, 112, 111, 111),
                                    fontSize: 14.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 10,
                            right: 5,
                            left: 5,
                          ),
                          child: Text(
                            "Veuillez noter que cette action est irréversible."
                                .tr(context),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black, fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              child: Text('Annuler'.tr(context)),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(width: 15.0),
                          Expanded(
                            child: ElevatedButton(
                              child: Text('Supprimer'.tr(context)),
                              style: ButtonStyle(
                                  backgroundColor:
                                      MaterialStatePropertyAll(Colors.red)),
                              onPressed: () async {
                                try {
                                  var headers = {
                                    'Authorization':
                                        'Bearer ${Prefs.getAuthToken()}'
                                  };
                                  var request = http.Request(
                                      'POST',
                                      Uri.parse(
                                          '$apiurl/api/deleteAccountUser'));
                                  request.headers.addAll(headers);

                                  http.StreamedResponse response =
                                      await request.send();

                                  if (response.statusCode == 200) {
                                    print(
                                        await response.stream.bytesToString());

                                    Prefs.clearAllData();

                                    // Set the selected language back
                                    Prefs.saveLanguage(selectedLanguage);
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              LoginView(comes: false)),
                                    );
                                  } else {
                                    print(response.reasonPhrase);
                                  }
                                } catch (e) {
                                  Navigator.pop(context, false);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // if (isAccountDeleted == true) {
    //   const snackBar = SnackBar(
    //     backgroundColor: Colors.green,
    //     content: Text("---"),
    //   );

    //   ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    //   Get.offAllNamed(Routes.AUTH);
    // } else if (isAccountDeleted == false) {
    //   const snackBar = SnackBar(
    //     backgroundColor: Colors.red,
    //     content: Text("La suppression a échoué. Veuillez réessayer."),
    //   );

    //   ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(('Profil').tr(context)),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => dashboard()),
              );
            },
            icon: Icon(
              Icons.home,
            ),
          ),
          // NavBar()
        ],
      ),
      drawer: CustomDrawer(
        currentPage: 6,
      ),
      body: WillPopScope(
        onWillPop: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => dashboard()),
          );
          return Future.value(false);
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Form(
                    key: _formKey1,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            pickAndEncodeImage();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: MainColor, width: 3.0),
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors
                                  .white, // Adjust the avatar background color
                              child: ClipOval(
                                child: image.startsWith('http')
                                    ? Image.network(
                                        image,
                                        width:
                                            80, // Set the width to control the size of the image
                                        height:
                                            80, // Set the height to control the size of the image
                                        fit: BoxFit
                                            .cover, // Adjust the BoxFit property as needed
                                        errorBuilder: (context, _, __) {
                                          return Image.network(
                                            defaultProfileImage,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      )
                                    : Image.file(
                                        File(image),
                                        width:
                                            80, // Set the width to control the size of the image
                                        height:
                                            80, // Set the height to control the size of the image
                                        fit: BoxFit
                                            .cover, // Adjust the BoxFit property as needed
                                        errorBuilder: (context, _, __) {
                                          return Image.network(
                                            defaultProfileImage,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    FuncHelpers.getDeviceWidth(context, 80),
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 4.0),
                                decoration: BoxDecoration(
                                  color: MainColor,
                                  border: Border.all(
                                      color: Colors.grey, width: 0.5),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(99999),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.email,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        email,
                                        maxLines: 1,
                                        style: TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          color: Colors.white,
                                          fontSize: 13.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    FuncHelpers.getDeviceWidth(context, 80),
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 4.0),
                                decoration: BoxDecoration(
                                  color: MainColor,
                                  border: Border.all(
                                      color: Colors.grey, width: 0.5),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(99999),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        phone,
                                        maxLines: 1,
                                        style: TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Text(
                              ("Informations personnelles").tr(context),
                              textAlign: TextAlign.start,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  // color: _isEditingName ? Colors.green.withOpacity(0.5) : Colors.red.withOpacity(0.5),
                                  color: Colors.black54,
                                  spreadRadius: 2,
                                  blurRadius: 3,
                                  offset: Offset(
                                      0, 2), // changes position of shadow
                                ),
                              ],
                            ),
                            margin: EdgeInsets.all(8),
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildEditableTextField(
                                  "Nom",
                                  ('Nom').tr(context),
                                  _nameController,
                                  initialValue: Nom,
                                  isEditing: _isEditingName,
                                ),
                                // const SizedBox(height: 16),
                                // _buildEditableTextField(
                                //   "Nom",
                                //   translate('Nom', AllArabic, AllEnglish),
                                //   _prenameController,
                                //   initialValue: Nom,
                                //   isEditing: _isEditingpreName,
                                // )
                                // const SizedBox(height: 16),
                                // _buildEditableTextField(
                                //   "Ville",
                                //   translate('Ville', AllArabic, AllEnglish),
                                //   _CityController,
                                //   initialValue: email,
                                //   isEditing: _isEditingCity,
                                // ),
                                const SizedBox(height: 16),
                                _buildEditableTextField(
                                  "Phone",
                                  ('Phone').tr(context),
                                  _phoneController,
                                  phoneKeyboard: true,
                                  initialValue: phone,
                                  isEditing: _isEditingAdress,
                                ),
                                // const SizedBox(height: 16),
                                // _buildEditableTextField(
                                //   "Code postal",
                                //   translate('Code postal', AllArabic, AllEnglish),
                                //   _ZipController,
                                //   initialValue: phone,
                                //   isEditing: _isEditingZip,
                                // ),
                                SizedBox(height: 24),

                                _buildStyledButton(
                                  ('Enregistrer les modifications').tr(context),
                                  Icons.settings,
                                  onPressed: () {
                                    print(_formKey1.currentState!.validate());
                                    setState(() {
                                      submit1 = true;
                                    });
                                    if (_formKey1.currentState!.validate() &&
                                        _nameController.text.length > 2 &&
                                        // _prenameController.text.length > 2 &&
                                        // _CityController.text.length > 2 &&
                                        // _ZipController.text.length > 2 &&
                                        _phoneController.text.length >= 10) {
                                      makeUpdateProfile();
                                    }
                                  },
                                ),
                                // GestureDetector(
                                //   onTap: () {
                                //     setState(() {
                                //       _isEditingpreName = !_isEditingpreName;
                                //       _isEditingName = !_isEditingName;
                                //       _isEditingEmail = !_isEditingEmail;
                                //       _isEditingPhone = !_isEditingPhone;
                                //       _isEditingCity = !_isEditingCity;
                                //       _isEditingAdress = !_isEditingAdress;
                                //       _isEditingZip = !_isEditingZip;
                                //     });
                                //   },
                                //   child: Row(
                                //     mainAxisSize: MainAxisSize.min,
                                //     children: [
                                //       Icon(
                                //         _isEditingName ? Icons.edit : Icons.lock,
                                //         color: _isEditingName ? Colors.green : Colors.red,
                                //       ),
                                //       SizedBox(width: 8),
                                //       Text(
                                //         _isEditingName ? translate("Modifiable", AllArabic, AllEnglish) : translate("Verrouillé", AllArabic, AllEnglish),
                                //         style: TextStyle(
                                //           color: _isEditingName ? Colors.green : Colors.red,
                                //           fontWeight: FontWeight.bold,
                                //         ),
                                //       ),
                                //       SizedBox(width: 40),
                                //       Text(
                                //         !_isEditingName ? translate("Modifier", AllArabic, AllEnglish) : translate("Verrouiller", AllArabic, AllEnglish),
                                //         style: TextStyle(
                                //           color: !_isEditingName ? Colors.green : Colors.red,
                                //           fontWeight: FontWeight.bold,
                                //         ),
                                //       ),
                                //     ],
                                //   ),
                                // ),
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
                      ],
                    )),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      ("Mettre à jour le mot de passe").tr(context),
                      textAlign: TextAlign.start,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 6),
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
                                        // color: _isEditing ? Colors.green.withOpacity(0.5) : Colors.red.withOpacity(0.5),
                                        color: Colors.black54,
                                        spreadRadius: 2,
                                        blurRadius: 3,
                                        offset: Offset(
                                            0, 2), // changes position of shadow
                                      ),
                                    ],
                                  ),
                                  margin: EdgeInsets.all(8),
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      // TextFormField(
                                      //   controller: _controller,
                                      //   obscureText: !visible,
                                      //   readOnly: !_isEditing,
                                      //   decoration: InputDecoration(
                                      //     suffixIcon: IconButton(
                                      //       icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
                                      //       onPressed: () {
                                      //         setState(() {
                                      //           visible = !visible;
                                      //         });
                                      //       },
                                      //     ),
                                      //     border: OutlineInputBorder(
                                      //       borderRadius: BorderRadius.circular(10),
                                      //     ),
                                      //     contentPadding: const EdgeInsets.all(16),
                                      //     labelText: ("mot de passe actuel").tr(context),
                                      //     errorText: ((_controller.text.length < 6) && submit2) ? ('Le mot de passe doit comporter au moins 6 caractères.').tr(context) : null,
                                      //   ),
                                      // ),
                                      SizedBox(height: 16),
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
                                          labelText: ("nouveau mot de passe")
                                              .tr(context),
                                          errorText: ((new_password
                                                          .text.length <
                                                      6) &&
                                                  submit2)
                                              ? ('Le mot de passe doit comporter au moins 6 caractères.')
                                                  .tr(context)
                                              : null,
                                        ),
                                        validator: (value) {
                                          if (value?.isEmpty ?? true) {
                                            return 'Le champ de mot de passe ne peut pas être vide'
                                                .tr(context, listen: false);
                                          }

                                          if (value!.length < 8) {
                                            return 'Le champ doit contenir au moins 8 caractères'
                                                .tr(context, listen: false);
                                          }

                                          if (value !=
                                              comfirmed_password.text) {
                                            return 'Les mots de passe ne correspondent pas'
                                                .tr(context, listen: false);
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: 16),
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
                                          labelText:
                                              ("confirmation du mot de passe")
                                                  .tr(context),
                                          errorText: ((comfirmed_password
                                                          .text.length <
                                                      6) &&
                                                  submit2)
                                              ? ('Le mot de passe doit comporter au moins 6 caractères.')
                                                  .tr(context)
                                              : null,
                                        ),
                                        validator: (value) {
                                          if (value?.isEmpty ?? true) {
                                            return 'Le champ de confirmation du mot de passe ne peut pas être vide'
                                                .tr(context, listen: false);
                                          }

                                          if (value!.length < 8) {
                                            return 'Le champ doit contenir au moins 8 caractères'
                                                .tr(context, listen: false);
                                          }

                                          if (value != new_password.text) {
                                            return 'Les mots de passe ne correspondent pas'
                                                .tr(context, listen: false);
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: 24),
                                      _buildStyledButton(
                                        "Changer le mot de passe"
                                            .tr(context, listen: false),
                                        Icons.vpn_key,
                                        onPressed: () {
                                          setState(() {
                                            submit2 = true;
                                          });
                                          if (_formKey2.currentState!
                                              .validate()) {
                                            save_changes();
                                          }
                                        },
                                      ),
                                      // GestureDetector(
                                      //   onTap: () {
                                      //     setState(() {
                                      //       _isEditing = !_isEditing;
                                      //     });
                                      //   },
                                      //   child: Row(
                                      //     mainAxisSize: MainAxisSize.min,
                                      //     children: [
                                      //       Icon(
                                      //         _isEditing ? Icons.edit : Icons.lock,
                                      //         color: _isEditing ? Colors.green : Colors.red,
                                      //       ),
                                      //       SizedBox(width: 8),
                                      //       Text(
                                      //         _isEditing ? translate("Modifiable", AllArabic, AllEnglish) : translate("Verrouillé", AllArabic, AllEnglish),
                                      //         style: TextStyle(
                                      //           color: _isEditing ? Colors.green : Colors.red,
                                      //           fontWeight: FontWeight.bold,
                                      //         ),
                                      //       ),
                                      //       SizedBox(width: 40),
                                      //       Text(
                                      //         !_isEditing ? translate("Modifier", AllArabic, AllEnglish) : translate("Verrouillé", AllArabic, AllEnglish),
                                      //         style: TextStyle(
                                      //           color: !_isEditing ? Colors.green : Colors.red,
                                      //           fontWeight: FontWeight.bold,
                                      //         ),
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                    ],
                                  )),
                            ),
                          ],
                        ),
                      ],
                    )),
                const SizedBox(height: 16),
                SizedBox(height: 24),
                if (!Platform.isIOS)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleAccountDeletion,
                      style: ElevatedButton.styleFrom(
                        side: const BorderSide(
                            color: Colors.red, width: 2), // Add a red border
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 32.0), // Set padding
                      ),
                      child: Text(
                        "Supprimer mon compte".tr(context),
                        style: const TextStyle(
                            fontSize: 16.0, color: Colors.white),
                      ),
                    ),
                  ),
              ],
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
      required bool isEditing,
      bool phoneKeyboard = false}) {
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
        case 'Phone':
          if (controller.text.length < 10) {
            errorText = 'Phone should be at least 10 digits';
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
            keyboardType: phoneKeyboard ? TextInputType.phone : null,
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
                    child: const Text('Confirmer'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false); // User canceled
                    },
                    child: const Text('Annuler'),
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

    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    // String? old = _controller.text;
    String? newpass = new_password.text;
    String? congpass = comfirmed_password.text;

    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': authToken,
    };

    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/auth/editProfil'),
        headers: headers,
        body: jsonEncode({
          "user_id": Prefs.getUserId(),
          "name": Prefs.getUserName(),
          "phone": _prefs.getString('phone'),
          "password": newpass.trim(),
        }),
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Mot de passe bien change'),
          onDismiss: () {},
        ).show(context);
        prefs.setString('password', newpass);

        print("POST request successful");
        print("Response: ${json.decode(response.body)}");

        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: Text('Succès'.tr(context, listen: false)),
          description: Text("Mot de passe mis à jour avec succès !"
              .tr(context, listen: false)),
          onDismiss: () {},
        ).show(context);
        // new_password.clear();
        // comfirmed_password.clear();
        if (FocusScope.of(context).hasFocus) FocusScope.of(context).unfocus();
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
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
        position: Alignment.bottomCenter,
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
    String? localId = prefs.getString('id').toString();
    Map<String, String> headers = {
      'Authorization': authToken,
      "Content-Type": "application/json",
    };

    try {
      // final response = await http.put(
      //   Uri.parse('https://app.aircub.ma/api/auth/editProfil'),
      //   headers: headers,
      //   body: {
      //     "adresse": _AdressController.text,
      //     "city": _CityController.text,
      //     "firstname": _prenameController.text,
      //     "lastname": _nameController.text,
      //     "zip": _ZipController.text,
      //     "user_id": localId,
      //     "name": _nameController.text,
      //     //"phone": "0494949491",
      //     //"password": "iliass123"
      //   },
      // );

      final response = await http.post(
        Uri.parse('$apiurl/api/auth/editProfil'),
        headers: headers,
        body: jsonEncode({
          "user_id": int.parse(localId),
          "name": _nameController.text.trim(),
          "phone": _phoneController.text,
          // "password": "iliass123",
        }),
      );
      DevLogger.log(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);

        prefs.setString('firstname', _prenameController.text);
        prefs.setString('lastname', _nameController.text);
        prefs.setString('name', _nameController.text.trim());
        //   prefs.setString('email', emailFromResponse);
        //   prefs.setString('phone', phoneFromResponse);
        prefs.setString('adresse', _AdressController.text.trim());
        prefs.setString('phone', _phoneController.text.trim());
        prefs.setString('zip', _ZipController.text);
        prefs.setString('city', _CityController.text);
        print("POST request successful");
        print("Response: ${json.decode(response.body)}");

        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: Text('Succès'.tr(context, listen: false)),
          description: Text(
              "Profil mis à jour avec succès !".tr(context, listen: false)),
          onDismiss: () {},
        ).show(context);
        setState(() {
          Nom = _nameController.text;
          phone = _phoneController.text;
        });
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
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
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      DevLogger.log('Error: ${error.toString()}');
    }
  }
}
