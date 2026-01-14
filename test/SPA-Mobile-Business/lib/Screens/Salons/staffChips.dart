import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Peaple/create_staff_salon.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

// ignore: must_be_immutable
class CustomizChips extends StatefulWidget {
  Function() reload;
  String salonID;
  final List<StaffMember> staffMembers;
  final String? initialSelectedId;
  final ValueChanged<StaffMember?> onChanged;
  final Color selectedColor;
  final Color unselectedColor;
  final TextStyle selectedTextStyle;
  final TextStyle unselectedTextStyle;

  CustomizChips({
    required this.reload,
    required this.salonID,
    required this.staffMembers,
    this.initialSelectedId,
    required this.onChanged,
    this.selectedColor = const Color(0xFF005187),
    this.unselectedColor = Colors.grey,
    this.selectedTextStyle = const TextStyle(color: Colors.white),
    this.unselectedTextStyle = const TextStyle(color: Color(0xFF005187)),
  });

  @override
  _CustomizChipsState createState() => _CustomizChipsState();
}

class _CustomizChipsState extends State<CustomizChips> {
  String? selectedId;
  String selectedLanguage = '';
  late SharedPreferences _prefs;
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
    selectedId = widget.initialSelectedId;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: [
        ...widget.staffMembers.map((staff) {
          final isSelected = selectedId == staff.id;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedId = isSelected ? null : staff.id;
                widget.onChanged(staff);
              });
            },
            child: Chip(
              label: Text(
                staff.name,
                style: isSelected
                    ? widget.selectedTextStyle
                    : widget.unselectedTextStyle,
              ),
              backgroundColor: isSelected
                  ? widget.selectedColor
                  : Colors.grey[300], // Light grey background
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0), // Increased radius
                side: BorderSide(
                  color: isSelected
                      ? widget.selectedColor
                      : widget.unselectedColor, // Border color
                  width: 1, // Border width
                ),
              ),
              elevation: isSelected ? 2.0 : 0.0, // Add elevation when selected
            ),
          );
        }),
        Padding(
          padding: EdgeInsets.only(right: 8.0),
          child: ElevatedButton(
            onPressed: () {
              // Navigate to another page here
              // For example:
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => Create_StaffSalon(
                          reload: widget.reload,
                          IDsalon: widget.salonID,
                        )),
              );
            },
            style: ElevatedButton.styleFrom(
              primary: MainColor, // Background color
              onPrimary: Colors.white, // Text color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0), // Border radius
              ),
              elevation: 4, // Elevation
              shadowColor: Colors.black, // Shadow color
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add), // Icon
                SizedBox(width: 4), // Spacer
                Text(translate("Ajouter un personnel")), // Button text
              ],
            ),
          ),
        ),
      ],
    );
  }
}
