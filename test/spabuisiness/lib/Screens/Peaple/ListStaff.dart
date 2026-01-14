import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/Screens/Peaple/create_staff.dart';
import 'package:spabuisiness/Screens/Peaple/staf_card.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:http/http.dart' as http;

import '../Logins/drawer.dart';

class ListStaff extends StatefulWidget {
  @override
  _ListStaffState createState() => _ListStaffState();
}

class _ListStaffState extends State<ListStaff> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  List<StaffMember> staffMembers = [];
  Future _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  String dropdownValue = 'All';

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
    fetchalll();
  }

  /* void navigateToThreeStepForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => editThreeStepForm(stepData: demoStepData),
      ),
    );
  }*/

  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    staffMembers = await fetchSalonStaff(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');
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

  Future<List<StaffMember>> fetchSalonStaff(int userId, String role) async {
    final url = Uri.parse('$apiurl/api/getSalonByUserId');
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
      final List<dynamic> staffData = responseData['salon_staff'];

      return staffData.map((staffJson) {
        final user = staffJson['user'];
        List<dynamic> mediaList = user['media'] as List<dynamic>;
        print("-----------------------------++++++++++++++++++++++");
        print(staffJson);
        String mainImage =
            mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
        return StaffMember(
          idsalon: user['salon_user'][0]['salon_id'].toString(),
          availability:
              parseStaffAvailabilities(jsonEncode(user['staff_availability'])),
          id: user['id'].toString(),
          avatarUrl: mainImage,
          name: user['name'],
          role: user['role'],
          email: user['email'],
          phoneNumber: user['phone_number'] ?? '',
          onEditPressed: () {
            print('Edit button pressed');
          },
        );
      }).toList();
    } else {
      throw Exception('Failed to fetch salon staff');
    }
  }

  List<StaffAvailability> parseStaffAvailabilities(String jsonStr) {
    final List<dynamic> parsedList = json.decode(jsonStr);
    return parsedList.map((json) => StaffAvailability.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(translate('Liste du personnel')),
        actions: [NavBar()],
      ),
      drawer: CustomDrawer(
        currentPage: 1,
      ),
      body: Column(children: [
        GridView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          physics: ScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: calculateCrossAxisCount(context),
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
            childAspectRatio: 1.5,
            mainAxisExtent: 160,
          ),
          itemCount: staffMembers.length,
          itemBuilder: (context, index) {
            return ProfileCard(
              staff: staffMembers[index], // Sample avatar URL
            );
          },
        )
      ]),
      /*ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return 
        },
      ),*/
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Create_Staff()),
          );
        },
        label: Text(translate('Ajouter un Personnel'),
            style: TextStyle(color: Colors.white)),
        icon: Icon(Icons.add, color: Colors.white),
        backgroundColor: MainColor,
        elevation: 4.0,
      ),
    );
  }

  int calculateCrossAxisCount(BuildContext context) {
    // Calculate the number of columns based on screen width
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount =
        (screenWidth / 150).floor(); // Adjust 150 based on your item width

    return crossAxisCount > 1 ? crossAxisCount : 2; // Ensure at least 2 columns
  }
}
