import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
// import 'package:geolocator_web/geolocator_web.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/utils/wids_helper.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/CreateService.dart';
import 'package:spabuisiness/src/view/screens/Services/ServiceCart.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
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

  bool isLoading = true;
  // String selectedLanguage = '';
  // Future _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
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

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    fetchalll();
  }

  List<Salon> allsallons = [];
  Salon? dropdownValue;
  Widget Dropdownwidget() {
    return Container(
      height: 45,
      // width: MediaQuery.of(context).size.width * 0.4,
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
          hint: Text(("Salon").tr(context)),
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
    try {
      _prefs = await SharedPreferences.getInstance();

      allsallons = await fetchSalons(
          int.parse(_prefs.getString('id').toString()), 'spaOwner');
      // allsallons = allsallons.where((sallon) => sallon.enabled == 1).toList();
      if (allsallons.isNotEmpty) {
        dropdownValue = allsallons[0];
        Salon selectedSalon = allsallons[0]; // Start with the first salon

        for (var salon in allsallons) {
          // Check if the current salon has more staff members
          if (salon.StaffMember2s.length > selectedSalon.StaffMember2s.length) {
            selectedSalon = salon;
            dropdownValue = salon;
          }
        }

        await GetServiceById(selectedSalon.id.toString(), selectedSalon.name);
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
    } catch (e) {
      DevLogger.log(e.toString());
    }

    setState(() {
      isLoading = false;
    });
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
        title: Text(('Liste des services'.tr(context))),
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
        currentPage: _currentPage,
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
            : Column(
                children: [
                  SizedBox(
                    height: 25,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _buildTitle(
                            ('Filtrer par salon'.tr(context)),
                          ),
                        ),
                        Dropdownwidget(),
                      ],
                    ),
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
                                    fit: BoxFit
                                        .fitWidth, // Adjust the fit as needed
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(("Aucun service disponible".tr(context))),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: items.length,
                            padding: EdgeInsets.only(top: 10, bottom: 80),
                            itemBuilder: (context, index) {
                              if (items.first.createdAt != null) {
                                items.sort((a, b) =>
                                    DateTime.parse(a.createdAt!).isAfter(
                                            DateTime.parse(b.createdAt!))
                                        ? -1
                                        : 1);
                              }
                              final service = items[index];
                              return Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: MainColor,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(30),
                                    ),
                                  ),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Row(
                                        children: [
                                          Spacer(flex: 4),
                                          Expanded(
                                            flex: 6,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      15, 20, 15, 20),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            EdgeInsets.all(2),
                                                        decoration:
                                                            BoxDecoration(
                                                          border: Border.all(
                                                            color: service
                                                                    .active
                                                                ? Colors.green
                                                                : Colors.red,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.all(
                                                            Radius.circular(
                                                                999999),
                                                          ),
                                                        ),
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons.circle,
                                                              color: service
                                                                      .active
                                                                  ? Colors.green
                                                                  : Colors.red,
                                                              size: 12,
                                                            ),
                                                            SizedBox(width: 2),
                                                            Text(
                                                              (service.active
                                                                      ? 'active'
                                                                      : 'non active')
                                                                  .tr(context),
                                                              style: TextStyle(
                                                                fontSize: 11,
                                                                color: service
                                                                        .active
                                                                    ? Colors
                                                                        .green
                                                                    : Colors
                                                                        .red,
                                                                height: 1,
                                                              ),
                                                            ),
                                                            SizedBox(width: 1),
                                                          ],
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          Container(
                                                            padding:
                                                                EdgeInsets.only(
                                                                    right: 5.0,
                                                                    left: 5.0),
                                                            decoration:
                                                                BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                              border: Border.all(
                                                                  color: Colors
                                                                      .grey),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .all(
                                                                Radius.circular(
                                                                    10),
                                                              ),
                                                            ),
                                                            child: Text(
                                                              "${service.price.toStringAsFixed(0)}" +
                                                                  " Dh"
                                                                      .tr(
                                                                          context)
                                                                      .trim()
                                                                      .padLeft(
                                                                          3,
                                                                          ' ')
                                                                      .toUpperCase(),
                                                              style: TextStyle(
                                                                color:
                                                                    MainColor,
                                                              ),
                                                            ),
                                                          ),
                                                          PopupMenuButton<
                                                              String>(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            child: Icon(
                                                              Icons.more_vert,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            itemBuilder: (BuildContext
                                                                    context) =>
                                                                <PopupMenuEntry<
                                                                    String>>[
                                                              PopupMenuItem<
                                                                  String>(
                                                                value: 'edit',
                                                                child: ListTile(
                                                                  leading: Icon(
                                                                      Icons
                                                                          .edit),
                                                                  title: Text(
                                                                      'Mise à jour'.tr(
                                                                          context,
                                                                          listen:
                                                                              false)),
                                                                ),
                                                              ),
                                                            ],
                                                            onSelected:
                                                                (String value) {
                                                              if (value ==
                                                                  'edit') {
                                                                navigateToThreeStepForm(
                                                                    context,
                                                                    service);
                                                              }
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 20),
                                                  Text(
                                                    FuncHelpers
                                                        .capitalizeString(
                                                            service.title),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleMedium!
                                                        .copyWith(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          height: 1.2,
                                                          fontSize: 15,
                                                        ),
                                                  ),
                                                  SizedBox(height: 10),
                                                  _buildRow(
                                                    Icons.location_on,
                                                    '${('Status').tr(context)}:',
                                                    '${FuncHelpers.capitalizeString(service.state).tr(context)}',
                                                    Colors.grey[700]!,
                                                  ),
                                                  const SizedBox(height: 5),
                                                  _buildRow(
                                                    Icons.event,
                                                    '${('Chez client').tr(context)}:',
                                                    '${(service.reservationAuClient ? 'Oui' : 'Non').tr(context)}',
                                                    Colors.grey[700]!,
                                                  ),
                                                  const SizedBox(height: 5),
                                                  _buildRow(
                                                    Icons.location_city,
                                                    '${('Salon').tr(context)}:',
                                                    '${service.salon}',
                                                    Colors.grey[700]!,
                                                  ),
                                                  const SizedBox(height: 5),
                                                  _buildRow(
                                                    Icons.person,
                                                    '${('Genre').tr(context)}:',
                                                    '${service.gender.endsWith(',') ? service.gender.substring(0, service.gender.length - 1) : service.gender}'
                                                        .split(',')
                                                        .map((e) =>
                                                            e.tr(context))
                                                        .toList()
                                                        .join(' ,'),
                                                    Colors.grey[700]!,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Positioned(
                                        top: 16,
                                        left: 10,
                                        bottom: 16,
                                        child: Container(
                                          width: (MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.4) -
                                              20,
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                                255, 255, 255, 255),
                                            border: Border.all(
                                                color: const Color.fromARGB(
                                                    255, 233, 231, 231)),
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(20)),
                                            boxShadow: [
                                              BoxShadow(
                                                offset: Offset(2, 2),
                                                blurRadius: 3,
                                                color: Colors.black54,
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(20),
                                            ),
                                            child: AspectRatio(
                                              aspectRatio: 8 / 10,
                                              child: CachedNetworkImage(
                                                fit: service.image.isNotEmpty
                                                    ? BoxFit.cover
                                                    : BoxFit.contain,
                                                color: service.image.isNotEmpty
                                                    ? null
                                                    : MainColor,
                                                imageUrl: service
                                                        .image.isNotEmpty
                                                    ? service.image
                                                    : 'https://cdn-icons-png.flaticon.com/512/8023/8023931.png',
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );

                              // CustomListItem(
                              //   itemData: items[index],
                              //   onDeletePressed: () {
                              //     // Handle delete action
                              //   },
                              //   onEditPressed: () {
                              //     navigateToThreeStepForm(context, items[index]);
                              //   },
                              // );
                            },
                          ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (!context.read<SubscriptionProvider>().canCreateService) {
            WidsHelper.showSubExeeded(context,
                resourceType: ResourceType.service);
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ThreeStepForm()),
          );
        },
        label: Text(('Ajouter un service').tr(context),
            style: TextStyle(color: Colors.white)),
        icon: Icon(Icons.add, color: Colors.white),
        backgroundColor: MainColor,
        elevation: 4.0,
      ),
    );
  }

  Widget _buildRow(IconData icon, String text1, String text2, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white60,
          size: 15,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: text1),
              TextSpan(text: ' '),
              TextSpan(
                text: text2,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]),
            style: TextStyle(
              fontSize: 12,
              color: Colors.white60,
            ),
          ),
        ),
      ],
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

          print('Latest services 4: $latestServices');
        } else {
          print('Error1: Invalid response structure');
        }
      } else {
        print('Error2: ${response.statusCode}');
      }
    } catch (error) {
      print('Error3: $error');
    }
  }
}
