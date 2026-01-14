import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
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
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:http/http.dart' as http;

import 'package:spabuisiness/src/view/screens/Salons/Salon_Card.dart';
import 'package:spabuisiness/src/view/screens/Salons/StepHome.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

import '../Logins/drawer.dart';

class ListSalons extends StatefulWidget {
  @override
  _ListSalonsState createState() => _ListSalonsState();
}

class _ListSalonsState extends State<ListSalons> {
  late SharedPreferences _prefs;
  final FocusNode searchNode = FocusNode();

  bool isLoading = true;

  // String selectedLanguage = '';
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

  List<Salon> allsallons = [];

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    fetchalll();
  }

  @override
  void dispose() {
    searchNode.dispose();
    super.dispose();
  }

  fetchalll() async {
    try {
      _prefs = await SharedPreferences.getInstance();

      allsallons = await fetchSalons(
          int.parse(_prefs.getString('id').toString()), 'spaOwner');
      _filteredSalons = allsallons;
      /*    _filteredSalons =
          allsallons.where((sallon) => sallon.accepted == 1).toList();
      staffMembers.forEach((staff) {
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
    print(userId.toString() + '----------------------');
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

  String _searchQuery = '';
  List searchResults = [];
  List<String> _filters = [
    'Accepté',
    'Activé',
    'Disponible',
  ];
  List<Salon> _filteredSalons = [];
  Set<String> _selectedFilters = {"Accepté"};
  bool _isBackPressed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(
          ('Liste des salons').tr(context),
          style: TextStyle(color: Colors.white),
        ),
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
        currentPage: 2,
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
                  Expanded(
                    child: ListView(
                      padding:
                          EdgeInsets.only(top: 25, left: 12.0, right: 12.0),
                      children: [
                        SizedBox(
                          height: 55,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: SearchBar(
                                  focusNode: searchNode,
                                  elevation: MaterialStatePropertyAll(0),
                                  hintText:
                                      "Entrez le nom du salon...".tr(context),
                                  leading: Icon(Icons.search_rounded),
                                  onChanged: (value) {
                                    if (value.isEmpty) {
                                      setState(() {
                                        _searchQuery = '';
                                        searchResults.clear();
                                      });
                                    }
                                    setState(() {
                                      _searchQuery = value.trim();
                                      searchResults = allsallons
                                          .where(
                                            (sallon) => sallon.name
                                                .toLowerCase()
                                                .startsWith(
                                                  _searchQuery.toLowerCase(),
                                                ),
                                          )
                                          .toList();
                                    });
                                  },
                                  side: MaterialStatePropertyAll(
                                    BorderSide(
                                      color: MainColor,
                                      width: 2.0,
                                    ),
                                  ),
                                  shape: MaterialStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(12.0),
                                        bottomLeft: Radius.circular(12.0),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  searchNode.unfocus();
                                  await showModalBottomSheet(
                                    context: context,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(30.0),
                                        topRight: Radius.circular(30.0),
                                      ),
                                    ),
                                    builder: (context) {
                                      return StatefulBuilder(
                                          builder: (context, onSetState) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 20.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: IconButton(
                                                  padding: EdgeInsets.zero,
                                                  onPressed: () =>
                                                      Navigator.pop(context),
                                                  icon:
                                                      Icon(Icons.close_rounded),
                                                ),
                                              ),
                                              Text(
                                                  "Sélectionnez des filtres pour affiner les résultats"
                                                      .tr(context,
                                                          listen: false)),
                                              SizedBox(height: 20.0),
                                              Wrap(
                                                spacing: 8,
                                                alignment: WrapAlignment.start,
                                                runAlignment:
                                                    WrapAlignment.start,
                                                children:
                                                    _filters.map((filter) {
                                                  return FilterChip(
                                                    label: Text(
                                                        filter.tr(context)),
                                                    selected: _selectedFilters
                                                        .contains(filter),
                                                    selectedColor: MainColor,
                                                    labelStyle: TextStyle(
                                                        color: _selectedFilters
                                                                .contains(
                                                                    filter)
                                                            ? Colors.white
                                                            : null),
                                                    checkmarkColor:
                                                        _selectedFilters
                                                                .contains(
                                                                    filter)
                                                            ? Colors.white
                                                            : null,
                                                    onSelected: (selected) {
                                                      setState(() {
                                                        if (selected) {
                                                          _selectedFilters
                                                              .add(filter);
                                                        } else {
                                                          _selectedFilters
                                                              .remove(filter);
                                                        }
                                                        if (_selectedFilters
                                                            .isNotEmpty) {
                                                          _filteredSalons =
                                                              allsallons.where(
                                                                  (salon) {
                                                            bool condition =
                                                                true;
                                                            if (_selectedFilters
                                                                .contains(
                                                                    "Activé")) {
                                                              condition =
                                                                  (condition &&
                                                                      salon.enabled ==
                                                                          1);
                                                            }
                                                            if (_selectedFilters
                                                                .contains(
                                                                    "Disponible")) {
                                                              condition =
                                                                  (condition &&
                                                                      salon.available ==
                                                                          1);
                                                            }
                                                            if (_selectedFilters
                                                                .contains(
                                                                    "Accepté")) {
                                                              condition =
                                                                  (condition &&
                                                                      salon.accepted ==
                                                                          1);
                                                            }
                                                            return condition;
                                                          }).toList();
                                                        } else {
                                                          _filteredSalons =
                                                              allsallons;
                                                        }
                                                      });
                                                      onSetState(() {});
                                                    },
                                                  );
                                                }).toList(),
                                              ),
                                              SizedBox(height: 20.0),
                                            ],
                                          ),
                                        );
                                      });
                                    },
                                  );
                                  searchNode.unfocus();
                                },
                                style: ButtonStyle(
                                  shape: MaterialStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(12.0),
                                        bottomRight: Radius.circular(12.0),
                                      ),
                                    ),
                                  ),
                                ),
                                child: Icon(
                                  Icons.filter_alt_rounded,
                                ),
                              )
                            ],
                          ),
                        ),
                        if (_selectedFilters.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Filtres sélectionnés".tr(context),
                                  style: TextStyle(fontSize: 14),
                                ),
                                Wrap(
                                  spacing: 2, // Adjust spacing between chips
                                  alignment: WrapAlignment.start,
                                  runAlignment: WrapAlignment.start,
                                  children: _filters.map(
                                    (filter) {
                                      return Visibility(
                                        visible:
                                            _selectedFilters.contains(filter),
                                        child: Chip(
                                          backgroundColor:
                                              MainColor.withOpacity(0.6),
                                          padding: EdgeInsets.all(3),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          label: Text(filter.tr(context)),
                                          labelStyle: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                          ),
                                        ),
                                      );
                                    },
                                  ).toList(),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${_searchQuery.isNotEmpty ? searchResults.length : _filteredSalons.length} Salons",
                              textAlign: TextAlign.start,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium!
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: MainColor,
                                  ),
                            ),
                          ],
                        ),
                        Builder(
                          builder: (context) {
                            _filteredSalons.sort((a, b) =>
                                DateTime.parse(a.createdAt)
                                        .isAfter(DateTime.parse(b.createdAt))
                                    ? -1
                                    : 1);
                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: _searchQuery.isNotEmpty
                                  ? searchResults.length
                                  : _filteredSalons.length,
                              padding: EdgeInsets.fromLTRB(0, 20, 0, 60),
                              itemBuilder: (context, index) {
                                final sallon = (_searchQuery.isNotEmpty
                                    ? searchResults
                                    : _filteredSalons)[index];
                                return SalonCard(salon: sallon);
                              },
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 10 / 15,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      /*    if (!context
                          .read<SubscriptionProvider>()
                          .canCreateSalon) {
                        WidsHelper.showSubExeeded(context,
                            resourceType: ResourceType.salon);
                        return;
                      }*/
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => StepHome()),
                      );
                    },
                    child: Text(('Ajouter un salon').tr(context)),
                  ),
                ],
              ),
      ),
    );
  }
}
