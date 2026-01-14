import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/utils/wids_helper.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Peaple/create_staff.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staf_card.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:http/http.dart' as http;

import '../Logins/drawer.dart';

class ListStaff extends StatefulWidget {
  @override
  _ListStaffState createState() => _ListStaffState();
}

class _ListStaffState extends State<ListStaff> {
  late SharedPreferences _prefs;

  bool isLoading = true;
  String selectedLanguage = '';
  List<StaffMember> staffMembers = [];
  // Future _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //   });
  // }

  String dropdownValue = 'All';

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

  @override
  void initState() {
    super.initState();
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
    setState(() {
      isLoading = false;
    });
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
        String mainImage =
            mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
        DevLogger.log('[[[[[[[[[[user]]]]]]]]]]');
        DevLogger.log(user);
        DevLogger.log('[[[[[[[[[[user]]]]]]]]]]');
        return StaffMember(
          idsalon: user['salon_user'][0]['salon_id'].toString(),
          availability:
              parseStaffAvailabilities(jsonEncode(user['staff_availability'])),
          id: user['id'].toString(),
          avatarUrl: mainImage,
          name: user['name'],
          role: user['role'],
          email: user['matricule'],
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
        title: Text(('Liste du personnel').tr(context)),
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
        currentPage: 1,
      ),
      body: WillPopScope(
        onWillPop: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => dashboard()),
          );
          return Future.value(false);
        },
        child: isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  JumpingDots(
                    color: MainColor,
                    radius: 10,
                    numberOfDots: 3,
                    animationDuration: Duration(milliseconds: 200),
                  ),
                ],
              )
            : ListView(
                children: [
                  SizedBox(height: 25),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12.0),
                      child: Text(
                        "${staffMembers.length} " + "Employés".tr(context),
                        textAlign: TextAlign.start,
                        style:
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: MainColor,
                                ),
                      ),
                    ),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(
                        top: 20, bottom: 100, left: 12, right: 12),
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: calculateCrossAxisCount(context),
                      crossAxisSpacing: 15.0,
                      mainAxisSpacing: 15.0,
                      childAspectRatio: 1.5,
                      // mainAxisExtent: 160,
                      mainAxisExtent: 220,
                    ),
                    itemCount: staffMembers.length,
                    itemBuilder: (context, index) {
                      return ProfileCard(
                        staff: staffMembers[index], // Sample avatar URL
                      );
                    },
                  ),
                ],
              ),
      ),
      /*ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return 
        },
      ),*/
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (!context.read<SubscriptionProvider>().canCreateStaff) {
            WidsHelper.showSubExeeded(context,
                resourceType: ResourceType.staff);
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Create_Staff()),
          );
        },
        label: Text(('Ajouter un Personnel').tr(context),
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
