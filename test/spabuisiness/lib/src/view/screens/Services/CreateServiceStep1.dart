import 'dart:convert';

import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_user_guildance/flutter_user_guildance.dart';
import 'package:multiselect/multiselect.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';

import '../../../../../translation/drawer_tr.dart';
import 'package:progressive_time_picker/progressive_time_picker.dart';
import 'package:duration_picker/duration_picker.dart';
import 'package:drop_down_list/drop_down_list.dart';
import 'package:http/http.dart' as http;

// ignore: must_be_immutable
class StepOne extends StatefulWidget {
  final VoidCallback onNext;
  ServiceModel Serivce;
  final Function(
    ServiceModel service,
  ) update;
  final Function(
    List<int> service,
  ) updatecatid;
  StepOne({
    Key? key,
    required this.update,
    required this.onNext,
    required this.Serivce,
    required this.updatecatid,
  }) : super(key: key);

  @override
  _StepOneState createState() => _StepOneState();
}

class _StepOneState extends State<StepOne> {
  List<int> CatId = [];
  TextEditingController Price1 = TextEditingController();
  TextEditingController Price2 = TextEditingController();
  TextEditingController desc = TextEditingController();
  TextEditingController title = TextEditingController();
  List<String> selectedOptions = ["Option3"];
  List<String> selected = [];
  List<SelectedListItem> allCategories = [];
  /* void _onDurationChanged(Duration newDuration) {
    setState(() {
      _selectedDuration = newDuration;
    });
  }*/

  String SelectedCity = '';
  // ignore: unused_field
  List<SelectedListItem> _listOfCities = [];
  Widget _buildDurationPicker() {
    return TimePicker(
      initTime: PickedTime(h: 0, m: 0),
      endTime: PickedTime(h: 8, m: 0),
      onSelectionChange: (start, end, isDisableRange) => print(
          'onSelectionChange => init : ${start.h}:${start.m}, end : ${end.h}:${end.m}, isDisableRangeRange: $isDisableRange'),
      onSelectionEnd: (start, end, isDisableRange) => print(
          'onSelectionEnd => init : ${start.h}:${start.m}, end : ${end.h}:${end.m},, isDisableRangeRange: $isDisableRange'),
    );
  }

  String labelText = "00 h 00 min";
  List<SelectedListItem> options = [];
  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    print(widget.Serivce.description);
    fetchalll();
  }

  Duration parseDuration(String durationString) {
    List<String> durationParts = durationString.split(':');
    int hours = int.parse(durationParts[0]);
    int minutes = int.parse(durationParts[1]);

    return Duration(hours: hours, minutes: minutes);
  }

  String selectedLanguage = '';
  late SharedPreferences _prefs;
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
  final UserGuidanceController userGuidanceController =
      UserGuidanceController();
  List<Salon> allsallons = [];
  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    allsallons = await fetchSalons(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');

    options = widget.Serivce.categories
        .map((category) => convertToSelectedListItem(category))
        .toList();
    allCategories = await fetchCategories();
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
    _checkAndShowGuidance();
    // userGuidanceController.show(group: 1);

    // Return an empty list if there is an error
  }

  Future<void> _checkAndShowGuidance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownGuidance = prefs.getBool('hasShownGuidance4') ?? false;

    if (!hasShownGuidance) {
      // Show the guidance
      userGuidanceController.show(group: 1);

      // Set the flag to true so it won't show again
      await prefs.setBool('hasShownGuidance4', true);
    }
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

  List<SelectedListItem> convertToSelectedList(
      List<StaffMember2> staffMembers) {
    return staffMembers.map((staffMember) {
      return SelectedListItem(
        name: staffMember.name,
        value: staffMember.id,
        isSelected:
            false, // You can set isSelected based on some condition if needed
      );
    }).toList();
  }

  SelectedListItem convertToSelectedListItem(Categories category) {
    CatId.add(category.id);
    widget.updatecatid(CatId);
    return SelectedListItem(
      name: category.name,
      value: category.id.toString(),
      isSelected:
          false, // You can set isSelected based on some condition if needed
    );
  }

  Future<List<SelectedListItem>> fetchCategories() async {
    List<SelectedListItem> selectedListItems = [];

    try {
      final response = await http.get(Uri.parse('$apiurl/api/getCategories'));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['categories'] != null) {
          List<dynamic> categoryList = data['categories'];

          selectedListItems = categoryList.map((categoryJson) {
            bool isSelected = options.any(
                (option) => option.name == categoryJson['name'].toString());

            return SelectedListItem(
              name: categoryJson['name'],
              value: categoryJson['id'].toString(),
              isSelected: isSelected,
            );
          }).toList();
        } else {
          print('Error 1 : Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error fetching categories: $error');
    }

    return selectedListItems;
  }

  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return UserGuidance(
        controller: userGuidanceController,
        opacity: 0.5,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                _buildTextFormField(
                    ('Title').tr(context), TextInputType.text, title, 1),
                SizedBox(height: 20),
                _buildTextFormField(
                    ('Description').tr(context), TextInputType.text, desc, 2),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                        child: _buildTextFormField(
                            ('Prix standard').tr(context),
                            TextInputType.number,
                            Price1,
                            3)),
                    SizedBox(width: 10),
                    Expanded(
                        child: _buildTextFormField(
                            ('Prix de promotion').tr(context),
                            TextInputType.number,
                            Price2,
                            4)),
                  ],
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
                    widget.Serivce.salonID = options!.id.toString();
                    widget.update(widget.Serivce);
                  },
                ),
                SizedBox(height: 20),
                _buildTitle(('Choisir la durée').tr(context)),
                SizedBox(height: 10),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Material(
                    borderRadius: BorderRadius.circular(10.0),
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10.0),
                      onTap: () async {
                        var resultingDuration = await showDurationPicker(
                          context: context,
                          initialTime: Duration(minutes: 30),
                        );
                        if (resultingDuration != null) {
                          setState(() {
                            labelText =
                                '${resultingDuration.inHours.toString().padLeft(1, '0')} h ${resultingDuration.inMinutes.remainder(60).toString().padLeft(2, '0').substring(0, 2)} min';
                          });
                          widget.Serivce.duration = labelText;
                        }
                      },
                      child: Center(
                        child: Text(
                          labelText,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                _buildTitle(('Choisir les Categories').tr(context)),
                SizedBox(height: 10),
                buildOptionsColumn(options),
                SizedBox(height: 20),
                Center(
                  child: UserGuildanceAnchor(
                      step: 1,
                      group: 1,
                      tag:
                          "Choisissez le personnel et sélectionnez ses horaires de travail",
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            if (validateData()) {
                              widget.onNext();
                            }
                          }
                        },
                        child: Text(('Suivant').tr(context)),
                      )),
                ),
              ],
            ),
          ),
        ));
  }

  bool validateData() {
    if (title.text.isEmpty) {
      showError('Le champ du titre est requis.');
      return false;
    }
    if (desc.text.isEmpty) {
      showError('Le champ de la description est requis.');
      return false;
    }
    if (Price1.text.isEmpty) {
      showError('Le champ du prix standard est requis.');
      return false;
    }
    if (Price2.text.isEmpty) {
      showError('Le champ du prix promotionnel est requis.');
      return false;
    }
    if (selectedSalon == null) {
      showError('Veuillez sélectionner au moins un salon.');
      return false;
    }
    if (labelText.isEmpty) {
      showError('Le champ de la durée est requis.');
      return false;
    }
    if (options.isEmpty) {
      showError('Veuillez sélectionner au moins une catégorie.');
      return false;
    }
    return true;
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

  Widget _buildTextFormField(
      String labelText, TextInputType t, TextEditingController CONT, int index,
      {String? Function(String?)? validatorCallback}) {
    return Container(
        // height: labelText == 'Description' ? null : 40,
        child: TextFormField(
      controller: CONT,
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
          widget.Serivce.title = value;
        }
        if (index == 2) {
          widget.Serivce.description = value;
        }
        if (index == 3) {
          widget.Serivce.price = double.parse(value);
        }
        if (index == 4) {
          widget.Serivce.discount_price = value;
        }
        widget.update(widget.Serivce);
      },
    ));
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
        clearButtonChild: Text(
          ('Supprimer tout').tr(context, listen: false),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        data: allCategories,
        selectedItems: (List<SelectedListItem> selectedList) {
          List<String> list = [];
          CatId = [];
          for (var item in selectedList) {
            //   print("ssssss" + item.value.toString());

            CatId.add(int.parse(item.value.toString()));
            widget.updatecatid(CatId);
            list.add(item.name);
            // }
          }
          setState(() {
            options = selectedList;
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

  Widget buildOptionsColumn(List<SelectedListItem> options) {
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
                'Taper pour choisir'.tr(context),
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
                      option.name,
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
      whenEmpty: 'Sélectionnez quelque chose'.tr(context),
    );
  }
}

class CustomizableSelectableChips extends StatefulWidget {
  final List<Salon> options;
  final List<String> initialSelectedOptions;
  final ValueChanged<Salon?> onChanged;
  final Color selectedColor;
  final Color unselectedColor;
  final TextStyle selectedTextStyle;
  final TextStyle unselectedTextStyle;

  CustomizableSelectableChips({
    required this.options,
    this.initialSelectedOptions = const [],
    required this.onChanged,
    this.selectedColor = const Color(0xFF005187),
    this.unselectedColor = Colors.grey,
    this.selectedTextStyle = const TextStyle(color: Colors.white),
    this.unselectedTextStyle = const TextStyle(color: Color(0xFF005187)),
  });

  @override
  _CustomizableSelectableChipsState createState() =>
      _CustomizableSelectableChipsState();
}

class _CustomizableSelectableChipsState
    extends State<CustomizableSelectableChips> {
  Salon? selectedOption;

  @override
  void initState() {
    super.initState();
    if (widget.initialSelectedOptions.isNotEmpty) {
      selectedOption = widget.options.firstWhere(
        (option) => widget.initialSelectedOptions.contains(option.name),
        orElse: () => widget.options
            .first, // Return a default option if no matching option found
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: widget.options.map((option) {
        final isSelected = selectedOption == option;
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedOption = null;
              } else {
                selectedOption = option;
              }
              widget.onChanged(selectedOption);
            });
          },
          child: Chip(
            label: Text(
              option.name,
              style: isSelected
                  ? widget.selectedTextStyle
                  : widget.unselectedTextStyle,
            ),
            backgroundColor:
                isSelected ? widget.selectedColor : Colors.grey[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: BorderSide(
                color: widget.selectedColor,
                width: 1,
              ),
            ),
            elevation: isSelected ? 2.0 : 0.0,
          ),
        );
      }).toList(),
    );
  }
}
