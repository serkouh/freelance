import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:http/http.dart' as http;

import 'package:spabuisiness/Screens/Salons/Salon_Card.dart';
import 'package:spabuisiness/Screens/Salons/StepHome.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

import '../Logins/drawer.dart';

class ListSalons extends StatefulWidget {
  @override
  _ListSalonsState createState() => _ListSalonsState();
}

class _ListSalonsState extends State<ListSalons> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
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

  List<Salon> allsallons = [];

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchalll();
  }

  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    allsallons = await fetchSalons(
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

  Future<List<Salon>> fetchSalons(int userId, String role) async {
    final url = Uri.parse('$apiurl/api/getSalonBySpaowner');
    print("----------------------------------------------------");
    print(userId);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(
          translate('Liste des salons'),
          style: TextStyle(color: Colors.white),
        ),
        actions: [NavBar()],
      ),
      drawer: CustomDrawer(
        currentPage: 2,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: allsallons.length,
              itemBuilder: (context, index) {
                return SalonCard(
                  salon: allsallons[index],
                );
              },
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => StepHome()),
              );
            },
            child: Text(translate('Ajouter un salon')),
          ),
        ],
      ),
    );
  }
}
