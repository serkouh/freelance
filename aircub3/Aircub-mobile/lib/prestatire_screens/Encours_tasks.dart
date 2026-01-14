import 'dart:convert';

import 'package:aircub/models/new_client/Seller_map.dart';
import 'package:aircub/prestatire_screens/all_cahts_prestataire.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../../../prestatire_screens/Drawer_prestatire.dart';
import '../../../screens/chat_details.dart';

class Encours_tasks extends StatefulWidget {
  const Encours_tasks({Key? key}) : super(key: key);

  @override
  _Encours_tasksState createState() => _Encours_tasksState();
}

class _Encours_tasksState extends State<Encours_tasks> {
  List<Task> acceptedTasks = [];
  bool ciiities = true;
  Future<void> getCities() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      final response = await http.get(
        Uri.parse(
          'https://app.aircub.ma/api/offres-prestataire-traite',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': '$authToken',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> cityData = json.decode(response.body);

        List<Task> cities = cityData.map((data) {
          List<dynamic> mediaList =
              data['prestation']['media'] as List<dynamic>;
          String avatarUrl =
              "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
          for (var media in mediaList) {
            if (media['collection_name'] == 'profile') {
              avatarUrl = media['original_url'];
              break;
            }
          }
          List<String> originalUrls = [];

          for (var media in mediaList) {
            print(media['original_url']);
            originalUrls.add(media['original_url'] as String);
          }

          return Task(
              titre: data['prestation']['title'],
              adress: data['prestation']['adresse'],
              duree: data['prestation']['nbr'].toString(),
              date: data['prestation']['hour'].toString().substring(0, 5),
              image: originalUrls,
              name: data['prestation']['client']['firstname'] +
                  " " +
                  data['prestation']['client']['lastname'],
              description: data['description'],
              time: data['prestation']['date'],
              price: data['price'],
              status: data['prestation']['status'],
              id: data['prestation']['client']['id'].toString());
        }).toList();
        print(cities);
        setState(() {
          acceptedTasks = cities;
          ciiities = false;
        });
        print("cities : " + cities.length.toString());
      } else {
        print('Error 6: ${response.statusCode}');
        setState(() {
          ciiities = false;
        });
      }
    } catch (error) {
      print('Error 7: $error');
      setState(() {
        ciiities = false;
      });
    }
    setState(() {
      setState(() {
        ciiities = false;
      });
    });
  }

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

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCities();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(translate("Demandes acceptées", AllArabic, AllEnglish)),
      ),
      drawer: PrestataireDrawer(currentPage: 15),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 16,
          ),
          Expanded(
            child: ciiities
                ? Container(
                    height: 400,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ))
                : acceptedTasks.length == 0
                    ? Container(
                        height: 400,
                        child: Center(
                          child: Text(
                            translate('Aucune donnée disponible', AllArabic,
                                AllEnglish),
                          ),
                        ))
                    : ListView.builder(
                        itemCount: acceptedTasks.length,
                        itemBuilder: (context, index) {
                          return TaskItem(task: acceptedTasks[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class Task {
  final List<String> image;
  final String name;
  final String description;
  final String time;
  final String price;
  final String status;
  final String date;
  final String id;
  final String adress;
  final String duree;
  final String titre;

  Task({
    required this.image,
    required this.name,
    required this.description,
    required this.time,
    required this.price,
    required this.status,
    required this.date,
    required this.id,
    required this.adress,
    required this.duree,
    required this.titre,
  });
}

class TaskItem extends StatefulWidget {
  final Task task;

  TaskItem({required this.task});

  @override
  _TaskItemState createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  String _currentImage = '';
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

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  void _swapImage(String newImage) {
    setState(() {
      _currentImage = newImage;
    });
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = widget.task.status == 'Accepted'
        ? Color(0xFF005187)
        : Color.fromARGB(255, 230, 138, 0);
    IconData icon = Icons.message;

    return Container(
        margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 1,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: EdgeInsets.all(10.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10.0),
                            topRight: Radius.circular(10.0),
                          ),
                          child: Image.network(
                            widget.task.image.isNotEmpty
                                ? widget.task.image[0]
                                : 'https://assets-global.website-files.com/6009ec8cda7f305645c9d91b/601082646d6bf4446451b0a4_6002086f72b72717ae01d954_google-doc-error-message.png',
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * 0.1,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      if (widget.task.image.length >= 2)
                        Container(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10.0),
                              topRight: Radius.circular(10.0),
                            ),
                            child: Image.network(
                              widget.task.image[1],
                              width: double.infinity,
                              height: MediaQuery.of(context).size.height * 0.1,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      if (widget.task.image.length >= 3)
                        Container(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10.0),
                              topRight: Radius.circular(10.0),
                            ),
                            child: Image.network(
                              widget.task.image[3],
                              width: double.infinity,
                              height: MediaQuery.of(context).size.height * 0.1,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      if (widget.task.image.length >= 4)
                        Container(
                          width: MediaQuery.of(context).size.width * 0.3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10.0),
                              topRight: Radius.circular(10.0),
                            ),
                            child: Image.network(
                              widget.task.image[4],
                              width: double.infinity,
                              height: MediaQuery.of(context).size.height * 0.1,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                    ],
                  ),
                )),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person,
                              size: 25,
                              color: Color(0xFF005187)), // Icon for task name
                          SizedBox(
                              width: 8), // Add some space between icon and text
                          Container(
                            width: MediaQuery.of(context).size.width - 221,
                            child: AutoSizeText(
                              widget.task.name,
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF005187),
                              ),
                              overflow: TextOverflow
                                  .ellipsis, // Prevent text overflow
                              maxLines: 2, // Limit to 1 line
                            ),
                          ),
                        ],
                      ),
                      /* SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_month,
                              size: 20,
                              color: Colors.grey[700]), // Icon for task time
                          SizedBox(width: 8),
                          Container(
                            child: Text(
                              'Date: 20/07/2024',
                              style: TextStyle(
                                  fontSize: 12.0, color: Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),*/

                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.attach_money,
                              size: 20,
                              color: Colors.grey[700]), // Icon for task price
                          SizedBox(width: 8),
                          Container(
                            child: Text(
                              '${translate('Prix ', AllArabic, AllEnglish)}: ${widget.task.price} Dh',
                              style: TextStyle(
                                  fontSize: 12.0, color: Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              size: 20,
                              color: Colors.grey[700]), // Icon for task time
                          SizedBox(width: 8),
                          Container(
                            child: Text(
                              '${translate('Time ', AllArabic, AllEnglish)}: ${widget.task.time} - ${widget.task.date}',
                              style: TextStyle(
                                  fontSize: 12.0, color: Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      /*  SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.info,
                              size: 20,
                              color: Colors.grey[700]), // Icon for task time
                          SizedBox(width: 8),
                          Container(
                            width: MediaQuery.of(context).size.width - 221,
                            child: Text(
                              'another info ',
                              style: TextStyle(
                                  fontSize: 12.0, color: Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),*/
                    ],
                  ),
                ),
                Padding(
                    padding: EdgeInsets.only(right: 12, top: 12),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          /*  Chip(
                            label: Text(
                              widget.task.status,
                              style: TextStyle(
                                  fontSize: 12.0, color: Colors.white),
                            ),
                            backgroundColor: statusColor,
                          ),*/
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.0),
                              color: Color(0xFF005187),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20.0),
                                onTap: () {
                                  _showDetailsDialog(widget.task);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 12.0, right: 12, top: 4, bottom: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        translate("Voir Details", AllArabic,
                                            AllEnglish),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Icon(
                                        Icons.info,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 8,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.0),
                              color: Color(0xFF005187),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20.0),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChatPage(
                                        id: widget.task.id,
                                        sender: widget.task.name,
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 12.0, right: 12, top: 4, bottom: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        translate("send message", AllArabic,
                                            AllEnglish),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Icon(
                                        icon,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ])),
              ],
            ),
            Container(
              width: MediaQuery.of(context).size.width * 0.9,
              padding: EdgeInsets.only(right: 16.0, left: 16),
              child: Divider(
                height: 30,
                thickness: 1,
                color: Color(0xFF005187), // Flipped color
              ),
            ),
            Padding(
                padding: EdgeInsets.only(left: 12, bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.description,
                        color: Color(0xFF005187)), // Icon for task description
                    SizedBox(width: 8),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: Text(
                        widget.task.description,
                        style: TextStyle(fontSize: 14.0, color: Colors.black),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2, // Limit to 2 lines
                      ),
                    ),
                  ],
                )),
          ],
        ));
  }

  void _showDetailsDialog(Task prestation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 20,
              ),
              Text(
                'Prestation Details',
                style: TextStyle(color: Color(0xFF005187), fontSize: 16),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(Icons.article, 'Titre', prestation.titre),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.access_time, 'Duree', prestation.duree + " h"),
              Divider(),
              _buildDetailRow(Icons.attach_money, 'Prix', prestation.price),
              Divider(), // Added line between each data
              _buildDetailRow(Icons.date_range, 'Date', prestation.date),
              Divider(),
              _buildDetailRow(Icons.access_time, 'Heure', prestation.time),
              Divider(),
              _buildDetailRow(
                Icons.location_on,
                'Description',
                prestation.description,
              ),
              Divider(), // Added line between each data
              _buildDetailRow(Icons.location_on, 'Adresse', prestation.adress),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFF005187), size: 16), // Reduced icon size
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14), // Smaller text size
                ),
                SizedBox(height: 2),
                Text(
                  value.toString(),
                  style: TextStyle(fontSize: 14), // Smaller text size
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
