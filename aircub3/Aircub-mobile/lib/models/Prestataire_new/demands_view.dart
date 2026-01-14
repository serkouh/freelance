import 'dart:convert';

import 'package:aircub/models/Prestataire_new/list_accepted.dart';
import 'package:aircub/screens/chat_details.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../Client/prestation.dart';

class ServiceView extends StatefulWidget {
  final Prestation prestation;
  Function update;
  ServiceView({
    required this.prestation,
    required this.update,
  });

  @override
  _ServiceViewState createState() => _ServiceViewState();
}

class _ServiceViewState extends State<ServiceView> {
  late SharedPreferences _prefs;
  TextEditingController commentController = TextEditingController();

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

  late final PageController _pageController;
  late final Timer _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_currentPage < widget.prestation.imgs.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    _loadLanguage();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          _showDetailsDialog(widget.prestation);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(10), bottom: Radius.circular(10)),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.4),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Slide
              Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                ),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.prestation.imgs.length,
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)),
                      child: Image.network(
                        widget.prestation.imgs[index],
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
              Container(
                height: 46,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Text(
                    widget.prestation.title, maxLines: 2, // Limit to 2 lines
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  widget.prestation.description,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis, // Show "..." if text overflows
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  widget.prestation.date +
                      " - " +
                      widget.prestation.hour.substring(0, 5) +
                      " (${widget.prestation.nbr} h)",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 30,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.yellow,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(10)),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return PriceDescriptionDialog(
                          update: widget.update,
                          prestation: widget.prestation,
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    primary:
                        Color(0xFF005187), // Change the primary color to blue
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(10)),
                    ),
                  ),
                  child: Text(
                    translate('Envoyer offre', AllArabic, AllEnglish),
                    style: TextStyle(
                      color: Colors
                          .white, // Change text color to white for better visibility
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  void _showDetailsDialog(Prestation prestation) {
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
              _buildDetailRow(Icons.article, 'Référence', prestation.reference),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.title, 'Titre', prestation.title + prestation.title),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.description, 'Description', prestation.description),
              Divider(), // Added line between each data
              _buildDetailRow(Icons.location_on, 'Adresse', prestation.adresse),
              Divider(), // Added line between each data
              _buildDetailRow(Icons.date_range, 'Date', prestation.date),
              Divider(), // Added line between each data
              _buildDetailRow(Icons.access_time, 'Heure', prestation.hour),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.access_time, 'Durée', prestation.nbr + " h"),
              SizedBox(
                height: 20,
              ),
              /*  Center(
                child: Container(
                  height: 35,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(10)),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();

                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return PriceDescriptionDialog(
                            update: widget.update,
                            prestation: widget.prestation,
                          );
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      primary:
                          Color(0xFF005187), // Change the primary color to blue
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    child: Text(
                      translate('Accepter', AllArabic, AllEnglish),
                      style: TextStyle(
                        color: Colors
                            .white, // Change text color to white for better visibility
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),*/
              Center(
                child: Container(
                  height: 35,
                  width: 200,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(10)),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      showReviewDialog(
                          prestation.clientId.toString(), prestation.Client);
                      /* showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return PriceDescriptionDialog(
                            update: widget.update,
                            prestation: widget.prestation,
                          );
                        },
                      );*/
                    },
                    style: ElevatedButton.styleFrom(
                      primary:
                          Color(0xFF005187), // Change the primary color to blue
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    child: Text(
                      translate(
                          'Laissez un commentaire', AllArabic, AllEnglish),
                      style: TextStyle(
                        color: Colors
                            .white, // Change text color to white for better visibility
                      ),
                    ),
                  ),
                ),
              ),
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

  Future<void> showReviewDialog(String id, String fullname) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: Container(
            //height: 2,
            width: 300,
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    translate(
                        "Envoyer votre commentaire", AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187),
                    )),
                SizedBox(height: 12),
                Divider(
                  color: Color(0xFF005187),
                  thickness: 1,
                  height: 10,
                ),
                SizedBox(height: 24),
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: translate(
                        'Ajoutez un commentaire...', AllArabic, AllEnglish),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF005187)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Color(0xFF005187)),
                        ),
                      ),
                      SizedBox(width: 10), // Add spacing between buttons
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          sendMessageToApi(
                              commentController.text, id, fullname);

                          setState(() {
                            commentController.text = '';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Color(0xFF005187),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Soumettre", AllArabic, AllEnglish),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> postAvis(double rate, String comment, String id) async {
    String apiUrl = "https://app.aircub.ma/api/avis";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': authToken,
    };

    Map<String, dynamic> body = {
      "rate": rate.toStringAsFixed(0),
      "comment": comment,
      "prestataire_id": id,
    };
    body.forEach((key, value) {
      print('$key: $value');
    });
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);

        print("POST request successful");
        print("Response: ${response.body}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(e.toString()),
        onDismiss: () {},
      ).show(context);
      print("Error during POST request: $e");
    }
  }

  Future<bool> sendMessageToApi(
      String message, String sender, String fullname) async {
    print('sending message');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    String? localId = prefs.getString('id').toString();
    String url = 'https://app.aircub.ma/api/send-message/$sender';
    print("sender " + sender);
    print("Client " + localId);
    final Map<String, dynamic> requestData = {"content": message};

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(
              id: sender,
              sender: fullname,
            ),
          ),
        );
        return true;
      } else {
        print('Failed to send message. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        return false;
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error sending message: $error');
      return false;
    }
  }
}

class PriceDescriptionDialog extends StatefulWidget {
  final Prestation prestation;
  Function update;
  PriceDescriptionDialog({
    required this.prestation,
    required this.update,
  });
  @override
  _PriceDescriptionDialogState createState() => _PriceDescriptionDialogState();
}

class _PriceDescriptionDialogState extends State<PriceDescriptionDialog> {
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

  String selectedPrice = '';
  String selectedDescription = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(
          color: Color(0xFF005187),
          width: 2,
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.attach_money, color: Color(0xFF005187)),
          SizedBox(width: 5),
          Text(
            translate('Envoyer votre offre', AllArabic, AllEnglish),
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005187)),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            TextFormField(
              onChanged: (value) {
                setState(() {
                  selectedPrice = value;
                });
              },
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: translate('Prix', AllArabic, AllEnglish),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
            SizedBox(height: 10),
            TextFormField(
              onChanged: (value) {
                setState(() {
                  selectedDescription = value;
                });
              },
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                labelText: translate('Description', AllArabic, AllEnglish),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () {
                    sendDataToAPI();

                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    primary: Color(0xFF005187),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: Text(translate('Envoyer offre', AllArabic, AllEnglish),
                      style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    translate('Annuler', AllArabic, AllEnglish),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void sendDataToAPI() async {
    print(widget.prestation.id);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String url = 'https://app.aircub.ma/api/send_offre/${widget.prestation.id}';

    // Your token
    String token = authToken;

    // Body data
    Map<String, dynamic> body = {
      "description": selectedDescription,
      "price": selectedPrice
    };

    // Convert body to JSON
    String jsonBody = json.encode(body);

    try {
      // Make POST request
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Include your token here
        },
        body: jsonBody,
      );

      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Demande bien acceptée',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        widget.update();
        print('Data sent successfully');
      } else {
        Fluttertoast.showToast(
          msg: "Échec de l'acceptation de la demande",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      // Handle any errors
      print('Error: $error');
    }
  }
}
