import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';
// import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/wids_helper.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/cities.dart';
import '../../../../../translation/drawer_tr.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:drop_down_list/drop_down_list.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:flutter_user_guildance/flutter_user_guildance.dart';

class CreateSalon extends StatefulWidget {
  final VoidCallback onNext;
  final Function(String id, String name) saveID;

  const CreateSalon({Key? key, required this.onNext, required this.saveID})
      : super(key: key);
  @override
  _CreateSalonState createState() => _CreateSalonState();
}

class _CreateSalonState extends State<CreateSalon> {
  final UserGuidanceController userGuidanceController =
      UserGuidanceController();
  List<String> listimage = [];
  XFile? image;
  TextEditingController addressController = TextEditingController();
  late GoogleMapController mapController;
  LatLng currentMapPosition = LatLng(35.7596, -5.8330);
  TextEditingController ControllerName = TextEditingController();
  TextEditingController ControllerDescription = TextEditingController();
  TextEditingController ControllerTel = TextEditingController();
  TextEditingController Controllerportable = TextEditingController();
  TextEditingController Controllerdispo = TextEditingController();

  String storedCountry = '';
  String storedLocation = '';
  String storedPostalCode = '';

  bool disponible = true;
  List<String> selectedOptions = [];
  List<String> selected = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList;
  // late SharedPreferences _prefs;
  String selectedLanguage = '';
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

  //     ;
  //   });
  // }

  City? dropdownValue;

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
    final ImagePicker imagePicker = ImagePicker();
    imageFileList = await imagePicker.pickMultiImage() ?? [];

    if (imageFileList != null) {
      listimage.clear();
      for (var imageFile in imageFileList!) {
        List<int> imageBytes = await imageFile.readAsBytes();
        String base64Image = base64Encode(imageBytes);
        listimage.add(base64Image);
      }
    }

    print("Image List Length: ${listimage.length}");
    setState(() {
      listimage;
      imageFileList;
    });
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
      print(resultList);
    }
    if (!mounted) return;
    /* setState(() {
      _images = resultList;
    });*/
  }

  bool isLoading = false;

  Future<bool> _requestPermission() async {
    PermissionStatus status = await Permission.photos.request();
    print('Permission status: $status');
    return status == PermissionStatus.granted;
  }

  GlobalKey<FormState> createSallonFormKey = GlobalKey<FormState>();

  String SelectedCity = '';
  final List<SelectedListItem> _listOfSalons = [
    SelectedListItem(
      name: "Tokyo Salon",
      value: "Tokyo",
      isSelected: true,
    ),
    SelectedListItem(
      name: "New York Salon",
      value: "New York",
      isSelected: false,
    ),
    SelectedListItem(
      name: "London Salon",
      value: "London",
      isSelected: false,
    ),
    SelectedListItem(name: "Paris Salon"),
    SelectedListItem(name: "Dubai Salon"),
    SelectedListItem(name: "Rome Salon"),
    SelectedListItem(name: "Barcelona Salon"),
    SelectedListItem(name: "Cologne Salon"),
    SelectedListItem(name: "Monte Carlo Salon"),
    SelectedListItem(name: "Puebla Salon"),
    SelectedListItem(name: "Florence Salon"),
  ];
  bool pass = true;
  bool confpass = true;
  bool _isMaleSelected = true;
  bool _isFemaleSelected = false;

  String currentAddress = '';

  String labelText = "00 h 00 min";
  List<String> options = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _loadLanguage();
    getcities();
  }

  List<City> Allcities = [];
  Future<void> getcities() async {
    try {
      final response = await http.get(
        Uri.parse('$apiurl/api/getAllCities'),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['city'] != null) {
          List<dynamic> citiesData = data['city'];

          List<City> cities = citiesData.map((cityData) {
            return City(
              id: cityData['id'],
              name: cityData['name'],
              image: cityData['image'] != null
                  ? ("$apiurl/storage/" + (cityData['image'].toString()))
                  : "https://demofree.sirv.com/nope-not-here.jpg",
            );
          }).toList();
          setState(() {
            Allcities = cities;
          });
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    _checkAndShowGuidance();
    setState(() {});
    // Return an empty list if there is an error
  }

  Future<void> _checkAndShowGuidance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownGuidance = prefs.getBool('hasShownGuidance') ?? false;

    if (!hasShownGuidance) {
      // Show the guidance
      userGuidanceController.show(group: 1);

      // Set the flag to true so it won't show again
      await prefs.setBool('hasShownGuidance', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return /*  Scaffold(
        appBar: AppBar( backgroundColor: MainColor,
          title: Text("Créez un salon"),
        ),
        body:*/
        UserGuidance(
            controller: userGuidanceController,
            opacity: 0.5,
            child: Scaffold(
                body: SingleChildScrollView(
                    padding: EdgeInsets.all(20.0),
                    child: UserGuildanceAnchor(
                      step: 1,
                      group: 1,
                      tag:
                          "Remplissez les informations du salon, puis cliquez sur Suivant",
                      child: Form(
                        key: createSallonFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 20),
                            _buildTitle(('Nom').tr(context)),
                            SizedBox(height: 5),
                            _buildTextFormField(
                                ('Nom').tr(context), TextInputType.text, 1),
                            SizedBox(height: 15),
                            UserGuildanceAnchor(
                              step: 2,
                              group: 1,
                              tag: "Start press the button",
                              child: _buildTitle(('Description').tr(context)),
                            ),
                            SizedBox(height: 5),
                            _buildTextFormField(('Description').tr(context),
                                TextInputType.text, 2),
                            SizedBox(height: 15),
                            _buildTitle(('Numéro de téléphone').tr(context)),
                            SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.42,
                                    child: _buildTextFormField(
                                        ('Téléphone').tr(context),
                                        TextInputType.number,
                                        3)),
                                Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.42,
                                    child: _buildTextFormField(
                                        ('Portable').tr(context),
                                        TextInputType.number,
                                        4)),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.42,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 15),
                                      _buildTitle(('Plage de disponibilité')
                                          .tr(context)),
                                      SizedBox(height: 5),
                                      _buildTextFormField(
                                          ('Plage de disponibilité')
                                              .tr(context),
                                          TextInputType.number,
                                          5),
                                    ],
                                  ),
                                ),
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.42,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 15),
                                      _buildTitle(('Ville').tr(context)),
                                      SizedBox(height: 5),
                                      Dropdownwidget(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 15),
                            _buildTitle(('Choisir votre adresse').tr(context)),
                            SizedBox(height: 5),
                            GooglePlaceAutoCompleteTextField(
                              boxDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.grey[200],
                              ),
                              textEditingController: addressController,
                              googleAPIKey:
                                  "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
                              inputDecoration: InputDecoration(),
                              debounceTime: 800,
                              countries: ["ma"],
                              isLatLngRequired: true,
                              getPlaceDetailWithLatLng:
                                  (Prediction prediction) {
                                print(
                                    "placeDetails" + prediction.lng.toString());
                              },
                              itemClick: (Prediction prediction) {
                                addressController.text =
                                    prediction.description ?? '';
                                addressController.selection =
                                    TextSelection.fromPosition(TextPosition(
                                        offset:
                                            prediction.description!.length));
                              },
                              itemBuilder:
                                  (context, index, Prediction prediction) {
                                return Container(
                                  padding: EdgeInsets.all(10),
                                  child: Row(
                                    children: [
                                      Icon(Icons.location_on),
                                      SizedBox(
                                        width: 7,
                                      ),
                                      Expanded(
                                          child: Text(
                                              "${prediction.description ?? ""}"))
                                    ],
                                  ),
                                );
                              },
                              seperatedBuilder: Divider(),
                              isCrossBtnShown: true,
                              containerHorizontalPadding: 0,
                            ),
                            SizedBox(height: 30),
                            buildMapSelection(),
                            SizedBox(height: 15),
                            _buildTitle(('Choisir le genre').tr(context)),
                            SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ActionChip(
                                  avatar: Icon(Icons.male,
                                      color: _isMaleSelected
                                          ? Colors.white
                                          : Colors.black),
                                  label: Text(
                                    'Femmes'.tr(context),
                                    style: TextStyle(
                                      color: _isMaleSelected
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  backgroundColor: _isMaleSelected
                                      ? MainColor
                                      : Colors.grey[200],
                                  shape: _isMaleSelected
                                      ? StadiumBorder()
                                      : RoundedRectangleBorder(
                                          side: BorderSide(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                  onPressed: () {
                                    setState(() {
                                      _isMaleSelected = !_isMaleSelected;
                                    });
                                  },
                                ),
                                SizedBox(width: 20),
                                ActionChip(
                                  avatar: Icon(Icons.female,
                                      color: _isFemaleSelected
                                          ? Colors.white
                                          : Colors.black),
                                  label: Text(
                                    'Homme'.tr(context),
                                    style: TextStyle(
                                      color: _isFemaleSelected
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  backgroundColor: _isFemaleSelected
                                      ? Color(0xFFD91A5B)
                                      : Colors.grey[200],
                                  shape: _isFemaleSelected
                                      ? StadiumBorder()
                                      : RoundedRectangleBorder(
                                          side: BorderSide(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                  onPressed: () {
                                    setState(() {
                                      _isFemaleSelected = !_isFemaleSelected;
                                    });
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 15),
                            _buildTitle(
                                ('Disponibilité pour réservation en ligne')
                                    .tr(context)),
                            SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ActionChip(
                                  label: Row(
                                    children: [
                                      disponible
                                          ? Icon(Icons.check_circle,
                                              color: disponible
                                                  ? Colors.white
                                                  : Colors.black)
                                          : Icon(
                                              Icons.clear,
                                              color: disponible
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Oui'.tr(context),
                                        style: TextStyle(
                                            color: disponible
                                                ? Colors.white
                                                : Colors.black),
                                      ),
                                    ],
                                  ),
                                  backgroundColor:
                                      disponible ? MainColor : Colors.grey[200],
                                  shape: disponible
                                      ? StadiumBorder()
                                      : RoundedRectangleBorder(
                                          side: BorderSide(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                  onPressed: () {
                                    setState(() {
                                      disponible = !disponible;
                                    });
                                  },
                                ),
                                SizedBox(width: 20),
                                ActionChip(
                                  label: Row(
                                    children: [
                                      !disponible
                                          ? Icon(Icons.clear,
                                              color: !disponible
                                                  ? Colors.white
                                                  : Colors.black)
                                          : Icon(Icons.clear,
                                              color: !disponible
                                                  ? Colors.white
                                                  : Colors.black),
                                      SizedBox(width: 5),
                                      Text(
                                        'Non'.tr(context),
                                        style: TextStyle(
                                            color: !disponible
                                                ? Colors.white
                                                : Colors.black),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: !disponible
                                      ? Colors.red
                                      : Colors.grey[200],
                                  shape: !disponible
                                      ? StadiumBorder()
                                      : RoundedRectangleBorder(
                                          side: BorderSide(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                  onPressed: () {
                                    setState(() {
                                      disponible = !disponible;
                                    });
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 15),
                            /*_buildTitle('Choisir les staff'),
            SizedBox(height: 10),
            buildOptionsColumn(options),*/
                            SizedBox(height: 15),
                            _buildTitle(('Logo').tr(context)),
                            SizedBox(height: 10),
                            _buildImagePicker2(),
                            SizedBox(height: 20),
                            _buildTitle(
                                ('Choisir les images du salon').tr(context)),
                            SizedBox(height: 10),
                            _buildImagePicker(),
                            SizedBox(height: 20),
                            if (isLoading == false)
                              Center(
                                child: /*UserGuildanceAnchor(
                                step: 2,
                                group: 1,
                                tag: "Start press the button",
                                child:*/
                                    ElevatedButton.icon(
                                  onPressed: () async {
                                    if (createSallonFormKey.currentState!
                                        .validate()) {
                                      SaveSalon();
                                    }
                                  },
                                  style: ButtonStyle(
                                    shape: MaterialStateProperty.all<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            20.0), // Set border radius here
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                      Icons.arrow_forward), // Add icon here
                                  label: Text(('Suivant').tr(context)),
                                ),
                              ),
                            if (isLoading)
                              Center(
                                  child: SizedBox(
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(MainColor),
                                  strokeWidth: 2,
                                ),
                              ))
                          ],
                        ),
                      ),
                    ))));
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
                    ('Service bien cree').tr(context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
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
      validator: validatorCallback ??
          (val) {
            if (val == null || val.isEmpty) {
              return "Ce champ est obligatoire".tr(context, listen: false);
            }
            return null;
          },
      onChanged: (value) {
        if (index == 1) {
          setState(() {
            ControllerName.text = value;
          });
        } else if (index == 2) {
          setState(() {
            ControllerDescription.text = value;
          });
        } else if (index == 3) {
          setState(() {
            ControllerTel.text = value;
          });
        } else if (index == 4) {
          setState(() {
            Controllerportable.text = value;
          });
        } else if (index == 5) {
          setState(() {
            Controllerdispo.text = value;
          });
        }
      },
    ));
  }

  Widget _buildpasswordFormField(
      String labelText, TextInputType t, bool _isObscured) {
    return Container(
      height: 45,
      child: TextFormField(
        style: TextStyle(fontSize: 14),
        obscureText: _isObscured,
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
          suffixIcon: IconButton(
            icon: Icon(
              _isObscured ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () {
              if (labelText == "Mot de passe") {
                setState(() {
                  pass = !pass;
                });
              } else {
                setState(() {
                  confpass = !confpass;
                });
              }
            },
          ),
        ),
        keyboardType: t,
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
                    if (listimage.isNotEmpty) {
                      listimage.removeAt(index);
                    }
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
                'Taper pour choisir ',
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

  Widget Dropdownwidget() {
    return Container(
      height: 55,
      width: MediaQuery.of(context).size.width * 0.42,
      decoration: BoxDecoration(
        color: Colors.grey[200], // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<City>(
          hint: Text("  Ville"),
          value: dropdownValue,
          onChanged: (City? newValue) {
            setState(() {
              dropdownValue = newValue!;
            });
          },
          style: TextStyle(
            color: Colors.white, // Text color
            fontSize: 14.0, // Text size
          ),
          icon: Icon(
            Icons.arrow_drop_down, // Change icon to dropdown arrow
            color: Colors.black,
          ),
          iconSize: 20,
          isDense: true,
          elevation: 8,
          dropdownColor: Colors.grey[100],
          borderRadius: BorderRadius.circular(15),
          items: Allcities.map<DropdownMenuItem<City>>((City value) {
            return DropdownMenuItem<City>(
              value: value,
              child: Container(
                /* decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.white, // Divider color
                                width: 1.0, // Divider width
                              ),
                            ),
                          ),*/
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  value.name,
                  style: TextStyle(
                    color: Colors.black, // Dropdown item text color
                    fontSize: 14.0, // Dropdown item text size
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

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

  String logo = '';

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

  Widget buildMapSelection() {
    return Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(15), // Adjust the radius as needed
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5.0)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15), // Same radius as decoration
          child: GoogleMap(
            onMapCreated: (controller) {
              mapController = controller;
            },
            onTap: _onMapTap,
            initialCameraPosition: CameraPosition(
              target: currentMapPosition,
              zoom: 13,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: {
              Marker(
                markerId: MarkerId('current_position'),
                position: currentMapPosition,
                onDragEnd: (newPosition) {
                  setState(() {
                    currentMapPosition = newPosition;
                  });
                },
                infoWindow: InfoWindow(
                  title: 'Current Location',
                  snippet: currentAddress,
                ),
              ),
            },
          ),
        ));
  }

  Future<void> getAddressFromCoordinates(
      double latitude, double longitude) async {
    print("i m getting executed");
    try {
      final apiKey = 'AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc';
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey';

      final response = await http.get(Uri.parse(url));
      final decoded = json.decode(response.body);
      print(decoded);
      if (response.statusCode == 200) {
        final results = decoded['results'] as List<dynamic>;
        if (results.isNotEmpty) {
          print(results);
          final address = results[0]['formatted_address'] as String;
          final addressComponents =
              results[0]['address_components'] as List<dynamic>;

          String country = '';
          String location = '';
          String postalCode = '';

          for (var component in addressComponents) {
            final types = component['types'] as List<dynamic>;
            final longName = component['long_name'] as String;

            if (types.contains('country')) {
              country = longName;
            }
            if (types.contains('postal_code')) {
              postalCode = longName;
            }
          }

          final locationSplit = address.split(',');
          if (locationSplit.length > 1) {
            location = locationSplit[0];
          }

          setState(() {
            addressController.text = address;

            storedCountry = country;
            storedLocation = location;
            storedPostalCode = postalCode;
          });

          print('Address: $address');
          print('Country: $country');
          print('Location: $location');
          print('Postal Code: $postalCode');
        } else {
          print('No address found for these coordinates.');
        }
      } else {
        print(
            'Failed to retrieve address. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      currentMapPosition = location;
    });
    getAddressFromCoordinates(location.latitude, location.longitude);
  }

  Future<void> SaveSalon() async {
    /*if (!context.read<SubscriptionProvider>().canCreateSalon) {
      WidsHelper.showSubExeeded(context, resourceType: ResourceType.salon);
      return;
    }*/
    setState(() {
      isLoading = true;
    });
    try {
      if (ControllerDescription.text.length > 0 &&
          ControllerName.text.length > 0 &&
          Controllerdispo.text.length > 0 &&
          Controllerportable.text.length > 0 &&
          ControllerTel.text.length > 0) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? authToken = "Bearer " + prefs.getString('authToken').toString();

        String? localId = prefs.getString('id');
        List<String> selectedGenders = [];
        String gender = '';
        if (_isMaleSelected) {
          selectedGenders.add('Homme');
          gender = '${gender}Homme,';
        }

        if (_isFemaleSelected) {
          selectedGenders.add('Femme');
          gender = '${gender}Femme,';
        }
        print(jsonEncode(listimage));
        print("/////////////////////");
        try {
          final response = await http.post(
            Uri.parse('$apiurl/api/storeSalons'),
            headers: {
              //'Content-Type': 'application/json',
              'Authorization': authToken,
            },
            body: {
              "name": ControllerName.text,
              "address": addressController.text,
              "description": ControllerDescription.text,
              "phone_number": ControllerTel.text,
              "mobile_number": Controllerportable.text,
              "availability_range": Controllerdispo.text,
              "available": disponible ? '1' : '0',
              "accepted": '0',
              "enable": '0',
              "deleted": '0',
              "city": dropdownValue != null ? dropdownValue!.name : '',
              "spa_owner_id": localId,
              "genre": gender,
              "location": storedLocation,
              "postal_code": storedPostalCode,
              "country": storedCountry,
              "lat": currentMapPosition.latitude.toString(),
              "lon": currentMapPosition.longitude.toString(),
              "logo": logo,
              'image': jsonEncode(convertListStringToApiFormat(listimage)),
            },
          );
          print(response.body);
          var decodedResponse = jsonDecode(response.body);

          decodedResponse.forEach((key, value) {
            print('$key: $value');
          });
          if (response.statusCode == 200 || response.statusCode == 201) {
            widget.saveID(
                jsonDecode(response.body)['salon']['salon']['id'].toString(),
                jsonDecode(response.body)['salon']['salon']['name'].toString());
            context.read<SubscriptionProvider>().incrementSalonCreationsCount();
            widget.onNext();
          } else {
            final errorMessage = await FuncHelpers.googleTranslate(
              jsonDecode(response.body)['errors']
                  .values
                  .map((e) => e[0])
                  .toList()
                  .join(' and '),
              ignoreFr: false,
            );
            showError(errorMessage);
            print(
                "API call failed with status code  ${response.statusCode} : ${response.body}");
          }
        } catch (e, st) {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text("Error during API call: $e\n$st"),
            onDismiss: () {},
          ).show(context);
          print("Error during API call: $e\n$st");
        }
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text("Entrez toutes les données s'il vous plaît"
              .tr(context, listen: false)),
          onDismiss: () {},
        ).show(context);
      }
    } catch (e) {
      showError(
          "Une erreur s'est produite lors de la création d'un nouveau membre du personnel."
              .tr(context, listen: false));
    }
    setState(() {
      isLoading = false;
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

  Map<String, String> convertListStringToApiFormat(List<String> images) {
    Map<String, String> payload = {};

    for (int i = 0; i < images.length; i++) {
      payload['image${i + 1}'] = images[i];
    }

    return payload;
  }
}
