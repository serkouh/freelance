import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';
// import 'package:multi_image_picker/multi_image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaowner2/src/constants/constants.dart';
import 'package:spaowner2/src/constants/enums.dart';
import 'package:spaowner2/src/state/providers/subscription/subscription_provider.dart';
import 'package:spaowner2/src/utils/extensions/str_translation.dart';
import 'package:spaowner2/src/utils/func_helper.dart';
import 'package:spaowner2/src/utils/logger.dart';
import 'package:spaowner2/src/utils/wids_helper.dart';
import 'package:spaowner2/src/view/screens/Peaple/ListStaff.dart';
import 'package:spaowner2/src/view/screens/Salons/SalonClass.dart';
import 'package:spaowner2/src/view/screens/Services/CreateServiceStep1.dart';
import 'package:http/http.dart' as http;

import '../../../../translation/drawer_tr.dart';

class Create_Staff extends StatefulWidget {
  @override
  _Create_StaffState createState() => _Create_StaffState();
}

class _Create_StaffState extends State<Create_Staff> {
  List<String> selectedOptions = [];
  List<String> selected = [];
  final ImagePicker imagePicker = ImagePicker();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  List<XFile>? imageFileList = [];
  String name = '';
  String phone_number = '';
  String password = '';
  String email = '';
  String logo = '';
  late SharedPreferences _prefs;
  String selectedLanguage = '';

  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

  //     ;
  //   });
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     print("i m selected");
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  void selectImages() async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages != null && selectedImages.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {});
  }

  List<Salon> allsallons = [];
  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();
    allsallons = await fetchSalons(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');
    setState(() {});
  }

  Salon? selectedSalon;
  Future<List<Salon>> fetchSalons(int userId, String role) async {
    final url = Uri.parse('$apiurl/api/getSalonBySpaowner');
    final response = await http.post(
      url,
      body: jsonEncode({
        'user_id': userId,
        'role': role,
      }),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final List<dynamic> salonData = responseData['salon'];

      return salonData.map((salonJson) {
        return Salon.fromJson(salonJson);
      })
          // .where((sallon) => sallon.enabled == 1)
          .toList();
    } else {
      throw Exception('Failed to fetch salons');
    }
  }

  Future<void> _loadAssets() async {
    List<Asset> resultList = <Asset>[];
    bool permissionGranted = await _requestPermission();
    if (permissionGranted) {
      try {
        resultList = await MultiImagePicker.pickImages(
            materialOptions: MaterialOptions(maxImages: 5, enableCamera: true)
            // maxImages: 5, // Maximum images user can select
            // enableCamera: true, // Enable camera option
            );
      } on Exception catch (e) {
        // Handle error
        print(e.toString());
      }
    } else {
      // Handle case when permission is not granted
      print('Permission not granted');
    }
    print(resultList);
    if (!mounted) return;
    /* setState(() {
      _images = resultList;
    });*/
  }

  final _formKey = GlobalKey<FormState>();

  Future<bool> _requestPermission() async {
    PermissionStatus status = await Permission.photos.request();
    print('Permission status: $status');
    return status == PermissionStatus.granted;
  }

  String SelectedCity = '';
  final List<SelectedListItem> _listOfSalons = [];
  bool pass = true;
  bool confpass = true;

  String labelText = "00 h 00 min";
  List<String> options = [];
  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    fetchalll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(("Créer un personnel").tr(context)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTitle(('Informations personnelles').tr(context)),
                  SizedBox(height: 10),
                  _buildTextFormField(
                      ('Nom').tr(context), TextInputType.text, 1),
                  SizedBox(height: 15),
                  _buildTextFormField(
                      ('Email').tr(context), TextInputType.text, 2),
                  SizedBox(height: 15),
                  _buildTextFormField(('Numéro de téléphone').tr(context),
                      TextInputType.number, 3),
                  SizedBox(height: 20),
                  _buildTitle(('Mot de passe').tr(context)),
                  SizedBox(height: 10),
                  _buildpasswordFormField(
                    ('Mot de passe').tr(context),
                    TextInputType.text,
                    passwordController,
                    index: 4,
                    (String? value) {
                      if (value != null &&
                          value.length < 8 &&
                          value.isNotEmpty) {
                        return 'Le mot de passe doit contenir au moins 8 caractères'
                            .tr(context, listen: false);
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  _buildpasswordFormField(
                    ('Confirmez le mot de passe').tr(context),
                    TextInputType.text,
                    confirmPasswordController,
                    index: 5,
                    (String? value) {
                      if (value != null &&
                          value != passwordController.text &&
                          passwordController.text.isNotEmpty) {
                        return 'Les mots de passe ne correspondent pas'
                            .tr(context, listen: false);
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            _buildTitle(('Choisir les salons').tr(context)),
            SizedBox(height: 10),
            // if (allsallons.isEmpty)
            //   Container(
            //     padding: EdgeInsets.all(12.0),
            //     decoration: BoxDecoration(
            //       color: MainColor.withOpacity(0.1),
            //       border: Border.all(color: MainColor),
            //       borderRadius: BorderRadius.all(
            //         Radius.circular(8.0),
            //       ),
            //     ),
            //     child: Text(
            //       "Il n'y a pas de salons disponibles pour le moment".tr(context),
            //     ),
            //   )
            // else
            CustomizableSelectableChips(
              options: allsallons,
              //initialSelectedOptions: ['Option 1'],
              onChanged: (options) {
                selectedSalon = options;
                /*  widget.Serivce.salonID = options!.id.toString();
                  widget.update(widget.Serivce);*/
              },
            ),
            SizedBox(height: 20),
            _buildTitle(('Choisir la photo de profile').tr(context)),
            SizedBox(height: 10),
            _buildImagePicker2(),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: logginIn
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          StoreStaff();
                        } else {
                          DevLogger.log("ERROROR");
                        }
                      },
                style: ButtonStyle(
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(20.0), // Set border radius here
                    ),
                  ),
                ),
                icon: logginIn
                    ? SizedBox(
                        height: 20.0,
                        width: 20.0,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : Icon(Icons.add, color: Colors.white), // Add icon here
                label: Text(
                  (logginIn ? "Chargement..." : 'Créer').tr(context),
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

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

  XFile? image;

  Widget _buildImagePicker2() {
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
                    "https://static-00.iconduck.com/assets.00/profile-circle-icon-2048x2048-cqe5466q.png",
                    width: 80, // Set the width to control the size of the image
                    height:
                        80, // Set the height to control the size of the image
                    fit: BoxFit.cover, // Adjust the BoxFit property as needed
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
                    ('Félicitations !').tr(context),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    ('Staff bien cree').tr(context),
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
                      // style: ElevatedButton.styleFrom(
                      //   primary:
                      //       Color(0xFF005187), // Change to your desired color
                      // ),
                      child: Text(
                        ('OK').tr(context),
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

  Widget _buildImagePicker() {
    return Column(
      children: [
        GestureDetector(
          onTap: selectImages,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey[200],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library, color: MainColor),
                SizedBox(width: 10),
                Text(
                  ('Sélectionner des images').tr(context),
                  style: TextStyle(color: MainColor),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),
        _buildSelectedImagesPreview(),
      ],
    );
  }

  Widget _buildTextFormField(String labelText, TextInputType t, int index,
      {String? Function(String?)? validatorCallback}) {
    return Container(
      // height: 45,
      child: TextFormField(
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
              email = value;
            });
          }
          if (index == 3) {
            setState(() {
              phone_number = value;
            });
          }
        },
        validator: validatorCallback ??
            (val) {
              if (val == null || val.isEmpty) {
                return "Ce champ est obligatoire".tr(context, listen: false);
              }
              return null;
            },
      ),
    );
  }

  Widget _buildpasswordFormField(String labelText, TextInputType t,
      TextEditingController C, String? Function(String?)? validator,
      {required int index}) {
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
        onChanged: (value) {
          if (index == 4) {
            setState(() {
              password = value;
            });
          }
          if (index == 5) {
            setState(() {
              password = value;
            });
          }
        },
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
        color: MainColor, // Change the color to match your theme
      ),
    );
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
          ('Terminé').tr(context),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        clearButtonChild: Text(
          ('Supprimer tout').tr(context),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        data: _listOfSalons,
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
                ('Taper pour choisir').tr(context),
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

  bool logginIn = false;
  Future<void> StoreStaff() async {
    if (!context.read<SubscriptionProvider>().canCreateStaff) {
      WidsHelper.showSubExeeded(context, resourceType: ResourceType.staff);
      return;
    }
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
    if (password.isEmpty) {
      // Afficher un message d'erreur pour le champ 'mot de passe'
      showError('Le champ du mot de passe est requis.');
      return;
    }
    if (email.isEmpty) {
      // Afficher un message d'erreur pour le champ 'email'
      showError('Le champ de l\'email est requis.');
      return;
    }
    if (selectedSalon == null) {
      // Afficher un message d'erreur pour le champ 'selectedSalon'
      showError('Veuillez sélectionner un salon.');
      return;
    }

    // All fields are filled, proceed with API call
    var requestBody = jsonEncode({
      "spaowner_id": prefs.getString('id'),
      "name": name,
      "phone_number": phone_number,
      "password": password,
      "email": email,
      "salon_id": selectedSalon!.id.toString(),
      "image": logo,
    });
    print(requestBody);
    print('Request Body: $requestBody');

    try {
      // Make the API call
      setState(() {
        logginIn = true;
      });
      final response = await http.post(
        Uri.parse('$apiurl/api/storeStaff'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': authToken,
        },
        body: requestBody,
      );

      print(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        context.read<SubscriptionProvider>().incrementStaffCreationsCount();
        showSuccessDialog(context);
      } else {
        DevLogger.log(response.body);
        final errorMessage = await FuncHelpers.googleTranslate(
          jsonDecode(response.body)['errors']
              .values
              .map((e) => e[0])
              .toList()
              .join(' and '),
          ignoreFr: false,
        );
        showError(errorMessage);
      }
    } catch (error) {
      // Handle API call error
      showError(
          "Une erreur s'est produite lors de la création d'un nouveau membre du personnel."
              .tr(context, listen: false));
    }

    setState(() {
      logginIn = false;
    });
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
