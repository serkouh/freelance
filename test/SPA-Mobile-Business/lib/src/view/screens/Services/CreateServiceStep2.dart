import 'dart:convert';
import 'dart:io';

import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';
import 'package:multiselect/multiselect.dart';
// import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/utils/wids_helper.dart';
import 'package:spabuisiness/src/view/screens/Peaple/create_staff.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/ServiceList.dart';
import 'package:spabuisiness/src/view/screens/Services/createStaffService.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
import 'package:http/http.dart' as http;
import '../../../../../translation/drawer_tr.dart';

// ignore: must_be_immutable
class StepTwo extends StatefulWidget {
  final ServiceModel Serivce;
  List<int> CatId;
  StepTwo({
    required this.Serivce,
    required this.CatId,
  });

  @override
  _StepTwoState createState() => _StepTwoState();
}

class _StepTwoState extends State<StepTwo> {
  List<String> selectedOptions = [];
  List<String> selected = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList;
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

  // list of images converted to base64
  List<String> listimage = [];

  void selectImages() async {
    final ImagePicker imagePicker = ImagePicker();
    imageFileList = await imagePicker.pickMultiImage();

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
      print('Permission not granted');
    }
    print(resultList);
    if (!mounted) return;
    /* setState(() {
      _images = resultList;
    });*/
  }

  Future<bool> _requestPermission() async {
    PermissionStatus status = await Permission.photos.request();
    print('Permission status: $status');
    return status == PermissionStatus.granted;
  }

  String SelectedCity = '';
  List<SelectedListItem> _listOfCities = [];
  bool _isMaleSelected = false;
  bool _isFemaleSelected = false;
  bool _isWorkingAtSalon = false;
  bool _isWorkingAtClientLocation = false;
  String labelText = "00 h 00 min";
  List<String> options = [];
  List<String> Chosenstaff = [];
  bool _isSavingService = false;

  List<int> staffids = [];
  @override
  void initState() {
    print(widget.CatId);
    super.initState();
    // _loadLanguage();
    fetchalll();
    _isMaleSelected = widget.Serivce.gender.contains("Homme");
    _isFemaleSelected = widget.Serivce.gender.contains("Femme");
    _isWorkingAtSalon = widget.Serivce.reservationInSalon;
    _isWorkingAtClientLocation = widget.Serivce.reservationAuClient;
    Set<String> uniqueNames = Set();
    widget.Serivce.StaffMember2s.forEach((staff) {
      if (!uniqueNames.contains(staff.name)) {
        uniqueNames.add(staff.name); // Add the name to the set if it's unique
        Chosenstaff.add(staff.name); // Add the name to Chosenstaff
      }
    });
  }

  List<Salon> allsallons = [];
  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    allsallons = await fetchSalons(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');

    for (Salon salon in allsallons) {
      _listOfCities.addAll(convertToSelectedList(salon.StaffMember2s));
    }
    /*  staffMembers.forEach((staff) {
      print('Name: ${staff.name}');
      print('Role: ${staff.role}');
      print('Email: ${staff.email}');
      print('Phone Number: ${staff.phoneNumber}');
      print('Avatar URL: ${staff.avatarUrl}');
      staff.onEditPressed();
      print('---------------------');
    });*/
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
      }).toList();
    } else {
      throw Exception('Failed to fetch salons');
    }
  }

  List<SelectedListItem> convertToSelectedList(
      List<StaffMember2> staffMembers) {
    return staffMembers.map((staffMember) {
      bool isSelected = widget.Serivce.StaffMember2s
          .any((staff) => staff.id == staffMember.id);
      staffids.add(int.parse(staffMember.id));
      return SelectedListItem(
        name: staffMember.name,
        value: staffMember.id,
        isSelected: isSelected,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(('Choisir le genre').tr(context)),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ActionChip(
                avatar: Icon(Icons.male,
                    color: _isMaleSelected ? Colors.white : Colors.black),
                label: Text(
                  'Homme'.tr(context),
                  style: TextStyle(
                    color: _isMaleSelected ? Colors.white : Colors.black,
                  ),
                ),
                backgroundColor: _isMaleSelected ? MainColor : Colors.grey[200],
                shape: _isMaleSelected
                    ? StadiumBorder()
                    : RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.circular(20),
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
                    color: _isFemaleSelected ? Colors.white : Colors.black),
                label: Text(
                  'Femme',
                  style: TextStyle(
                    color: _isFemaleSelected ? Colors.white : Colors.black,
                  ),
                ),
                backgroundColor:
                    _isFemaleSelected ? Color(0xFFD91A5B) : Colors.grey[200],
                shape: _isFemaleSelected
                    ? StadiumBorder()
                    : RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.circular(20),
                      ),
                onPressed: () {
                  setState(() {
                    _isFemaleSelected = !_isFemaleSelected;
                  });
                },
              ),
            ],
          ),

          /* Row(
            children: [
              Expanded(
                  child: _buildTextFormField('heure ', TextInputType.number)),
              SizedBox(width: 10),
              Expanded(
                  child: _buildTextFormField('minute', TextInputType.number)),
            ],
          ),*/
          SizedBox(height: 20),
          _buildTitle(("Choisir l'adresse").tr(context)),
          SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              setState(() {
                _isWorkingAtSalon = !_isWorkingAtSalon;
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: _isWorkingAtSalon ? MainColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isWorkingAtSalon ? MainColor : Colors.grey,
                  width: 1.5,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isWorkingAtSalon ? Icons.check_circle : Icons.close,
                    color: _isWorkingAtSalon ? Colors.white : Colors.black,
                    size: 20,
                  ),
                  SizedBox(width: 6),
                  Text(
                    ('Travailler au salon').tr(context),
                    style: TextStyle(
                      color: _isWorkingAtSalon ? Colors.white : Colors.black,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              setState(() {
                _isWorkingAtClientLocation = !_isWorkingAtClientLocation;
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color:
                    _isWorkingAtClientLocation ? MainColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isWorkingAtClientLocation ? MainColor : Colors.grey,
                  width: 1.5,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isWorkingAtClientLocation
                        ? Icons.check_circle
                        : Icons.close,
                    color: _isWorkingAtClientLocation
                        ? Colors.white
                        : Colors.black,
                    size: 20,
                  ),
                  SizedBox(width: 6),
                  Text(
                    ('Travailler chez le client').tr(context),
                    style: TextStyle(
                      color: _isWorkingAtClientLocation
                          ? Colors.white
                          : Colors.black,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          _buildTitle(('Choisir les employés').tr(context)),
          SizedBox(height: 10),
          buildOptionsColumn(Chosenstaff),
          SizedBox(height: 20),
          _buildTitle(('Choisir les images').tr(context)),
          SizedBox(height: 10),
          _buildImagePicker(),
          SizedBox(height: 40),
          SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSavingService
                  ? null
                  : () async {
                      Updatesatff();
                    },
              child: Text(
                (_isSavingService ? "Chargement..." : 'Enregistrer')
                    .tr(context),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
                    ('Modification enregister').tr(context),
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
          ('Terminé').tr(context, listen: false),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        clearButtonChild: GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      createStaffService(onStaffCreated: fetchalll),
                ),
              );
              print("i m clicked");
            },
            child: Text(
              ('Ajouter un nouvel employé').tr(context, listen: false),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            )),
        data: _listOfCities,
        selectedItems: (List<dynamic> selectedList) {
          List<String> list = [];
          for (var item in selectedList) {
            if (item is SelectedListItem) {
              list.add(item.name);
              staffids.add(int.parse(item.value.toString()));
            }
          }
          setState(() {
            Chosenstaff = list;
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
            width: MediaQuery.of(context).size.width * 0.9,
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey[200],
            ),
            child: Center(
              child: Text(
                'Taper pour choisir'.tr(context, listen: false),
                style: TextStyle(
                  fontSize: 14.0,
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

  String convertToHourMinuteFormat(String input) {
    // Split the input string by space to separate hours and minutes
    List<String> parts = input.split(' ');

    // Initialize hours and minutes to zero
    int hours = 0;
    int minutes = 0;

    // Extract hours and minutes from the parts
    if (parts.length == 2) {
      // If parts length is 2, assume format like "01 h 03 min"
      hours = int.parse(parts[0]); // Parse hours
      minutes = int.parse(parts[2]); // Parse minutes
    } else if (parts.length == 4) {
      // If parts length is 4, assume format like "01:03"
      hours = int.parse(parts[0]); // Parse hours
      minutes = int.parse(parts[2]); // Parse minutes
    } else {
      // Invalid format
      return "Invalid input format";
    }

    // Return the result in hour:minute format
    return '$hours:$minutes';
  }

  Future<void> Updatesatff() async {
    if (!context.read<SubscriptionProvider>().canCreateService) {
      WidsHelper.showSubExeeded(context, resourceType: ResourceType.service);
      return;
    }
    setState(() => _isSavingService = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(staffids);
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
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

    var requestBody = jsonEncode({
      "salon_id": widget.Serivce.salonID,
      "name": widget.Serivce.title,
      "price": widget.Serivce.price.toString(),
      "discount_price": widget.Serivce.discount_price,
      "duration": convertToHourMinuteFormat(widget.Serivce.duration),
      "description": widget.Serivce.description,
      "enable_booking_at_salon": _isWorkingAtSalon,
      "enable_at_customer_address": _isWorkingAtClientLocation,
      "genre": gender,
      "category_id": widget.CatId,
      "staff_id": staffids,
      'image': jsonEncode(convertListStringToApiFormat(listimage)),
    });

    DevLogger.log("DATA: ${requestBody.toString()}");

    try {
      // Make the API call
      final response = await http.post(
        Uri.parse('$apiurl/api/storeService'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': authToken,
        },
        body: requestBody,
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        context.read<SubscriptionProvider>().incrementServiceCreationsCount();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ServiceList()),
        );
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

        print(response.body);
      }
    } catch (error) {}
    setState(() => _isSavingService = false);
  }

  Map<String, String> convertListStringToApiFormat(List<String> images) {
    Map<String, String> payload = {};

    for (int i = 0; i < images.length; i++) {
      payload['image${i + 1}'] = images[i];
    }

    return payload;
  }
}

class SelectableChips extends StatefulWidget {
  final List<String> options;
  final List<String> selectedOptions;
  final Function(List<String>) onChanged;

  SelectableChips({
    Key? key,
    required this.options,
    required this.selectedOptions,
    required this.onChanged,
  }) : super(key: key);

  @override
  _SelectableChipsState createState() => _SelectableChipsState();
}

class _SelectableChipsState extends State<SelectableChips> {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: widget.options.map((option) {
        bool isSelected = widget.selectedOptions.contains(option);
        return ChoiceChip(
          label: Text(
            option,
            style: TextStyle(
              color: isSelected ? Colors.white : MainColor,
              fontSize: 14,
            ),
          ),
          backgroundColor: isSelected ? MainColor : Colors.grey[200],
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                widget.selectedOptions.add(option);
              } else {
                widget.selectedOptions.remove(option);
              }
              widget.onChanged(widget.selectedOptions);
            });
          },
          selectedColor: MainColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: BorderSide(
              color: MainColor,
              width: 1.0,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class SelectableTags extends StatelessWidget {
  final List<String> options;
  final List<String> selectedOptions;
  final Function(List<String>) onChanged;

  const SelectableTags({
    Key? key,
    required this.options,
    required this.selectedOptions,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropDownMultiSelect(
      onChanged: onChanged,
      options: options,
      selectedValues: selectedOptions,
      whenEmpty: 'Select Something',
    );
  }
}
