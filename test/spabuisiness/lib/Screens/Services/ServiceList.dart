import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:spabuisiness/Screens/Services/CreateService.dart';
import 'package:spabuisiness/Screens/Services/ServiceCart.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:http/http.dart' as http;

import '../Logins/drawer.dart';
import 'editmainstep.dart';

class ServiceList extends StatefulWidget {
  @override
  _ServiceListState createState() => _ServiceListState();
}

class _ServiceListState extends State<ServiceList> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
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
    fetchalll();
  }

  List<Salon> allsallons = [];
  Salon? dropdownValue;
  Widget Dropdownwidget() {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.6,
      decoration: BoxDecoration(
        color: Colors.grey[200], // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Salon>(
          hint: Text(translate("Salon")),
          value: dropdownValue,
          onChanged: (Salon? newValue) {
            if (newValue != null) {
              setState(() {
                dropdownValue = newValue;
              });
              GetServiceById(newValue.id.toString(), newValue.name);
            }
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
          items: allsallons.map<DropdownMenuItem<Salon>>((Salon value) {
            return DropdownMenuItem<Salon>(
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

  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    allsallons = await fetchSalons(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');
    if (allsallons.isNotEmpty) {
      dropdownValue = allsallons[0];
      GetServiceById(allsallons[0].id.toString(), allsallons[0].name);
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

  int _currentPage = 0;
  List<ServiceModel> items = [];
  void navigateToThreeStepForm(BuildContext context, ServiceModel service) {
    // Navigate to ThreeStepForm screen with demoStepData
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => editThreeStepForm(Serivce: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(translate('Liste des services')),
        actions: [NavBar()],
      ),
      drawer: CustomDrawer(
        currentPage: _currentPage,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 25,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 15),
              _buildTitle(translate('Filtrer par salon')),
              SizedBox(width: 20),
              Dropdownwidget(),
            ],
          ),
          SizedBox(
            height: 20,
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 120.0,
                          height: 120.0,
                          child: Image.asset(
                            'lib/assets/abd.png', // Replace 'your_image_asset.png' with the path to your image asset
                            fit: BoxFit.fitWidth, // Adjust the fit as needed
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text(translate("Aucun service disponible")),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return CustomListItem(
                        itemData: items[index],
                        onDeletePressed: () {
                          // Handle delete action
                        },
                        onEditPressed: () {
                          navigateToThreeStepForm(context, items[index]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ThreeStepForm()),
          );
        },
        label: Text(translate('Ajouter un service'),
            style: TextStyle(color: Colors.white)),
        icon: Icon(Icons.add, color: Colors.white),
        backgroundColor: MainColor,
        elevation: 4.0,
      ),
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

  GetServiceById(String id, String name) async {
    print(id);
    try {
      final response = await http.get(
        Uri.parse('$apiurl/api/getServiceBySalonId/${id}'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          List<dynamic> services = data['services'];

          List<ServiceModel> latestServices = services.map((service) {
            return ServiceModel.fromJson(service, id, name);
          }).toList();

          setState(() {
            items = latestServices;
          });

          print('Latest services 1: $latestServices');
        } else {
          print('Error 1: Invalid response structure');
        }
      } else {
        print('Error 2: ${response.statusCode}');
      }
    } catch (error) {
      print('Error 3: $error');
    }
  }
}
