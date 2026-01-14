import 'dart:convert';

import 'package:aircub/models/Client/service_ready.dart';
import 'package:aircub/models/Client/services.dart';
import 'package:aircub/screens/reserved.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:ui' as ui;
import 'package:intl/intl.dart' as intl;

import '../transition/drawer_tr.dart';

class CheckoutPage extends StatefulWidget {
  final ServiceReady product;
  final double Price;
  final double nbr;
  String unit;
  String desc;
  String date;
  CheckoutPage(
      {required this.product,
      required this.Price,
      required this.nbr,
      required this.unit,
      required this.date,
      required this.desc});

  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? selectedAddress;
  String selectedPaymentMethod = 'Credit Card';
  TextEditingController addressController = TextEditingController();
  bool isEditingAddress = false;
  bool creditCardChecked = true;
  bool payPalChecked = false;
  bool isNewLocationSelected = false;
  late SharedPreferences _prefs;
  bool loading = false;
  String adress = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      selectedAddress = _prefs.getString('adresse');
      isNewLocationSelected =
          _prefs.getString('adresse') == null ? true : false;
      adress = _prefs.getString('adresse') == null
          ? ''
          : _prefs.getString('adresse').toString();
    });
  }

  @override
  void initState() {
    super.initState();
    print(widget.product.mainImage);
    _loadLanguage();
  }

  String selectedLanguage = '';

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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          translate('Paiement', AllArabic, AllEnglish),
        ),
        backgroundColor: Color(0xFF005187),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: selectedLanguage == "Arabic"
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Text(
                translate('Sélectionnez le mode de paiement :', AllArabic,
                    AllEnglish),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF005187),
                ),
                textDirection: selectedLanguage == "Arabic"
                    ? TextDirection.rtl
                    : TextDirection.ltr,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  buildCustomCheckbox(
                    label:
                        translate('Paiement en espèce', AllArabic, AllEnglish),
                    checked: creditCardChecked,
                    onChanged: (bool value) {
                      setState(() {
                        creditCardChecked = value;
                        if (value) {
                          payPalChecked = false;
                        }
                      });
                    },
                    icon: Icons.monetization_on_outlined,
                  ),
                  buildCustomCheckbox(
                    label:
                        translate('Paiement en ligne', AllArabic, AllEnglish),
                    checked: payPalChecked,
                    onChanged: (bool value) {
                      setState(() {
                        payPalChecked = value;
                        if (value) {
                          creditCardChecked = false;
                        }
                      });
                    },
                    icon: Icons.credit_card,
                  ),
                ],
              ),
              if (payPalChecked)
                Column(
                  children: [
                    Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: Divider(
                          color: Colors.transparent, // Your main color
                          thickness: 1,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      translate(
                          "Informations de la carte :", AllArabic, AllEnglish),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF005187),
                      ),
                    ),
                    SizedBox(height: 10),
                    buildCustomTextField(
                      label:
                          translate("Numéro de carte", AllArabic, AllEnglish),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: buildCustomTextField(
                            label: translate(
                                "Date d'expiration", AllArabic, AllEnglish),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: buildCustomTextField(
                            label: translate('CVV', AllArabic, AllEnglish),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    buildCustomTextField(
                      label: translate("Nom du titulaire de la carte",
                          AllArabic, AllEnglish),
                    ),
                    SizedBox(height: 10),
                    Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: Divider(
                          color: Colors.transparent, // Your main color
                          thickness: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey, // Set your desired border color
                    width: 1.0, // Set the border width
                  ),
                  borderRadius:
                      BorderRadius.circular(10.0), // Set the border radius
                ),
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: selectedLanguage == "Arabic"
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      translate(
                          'Detail de reservation :', AllArabic, AllEnglish),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF005187),
                      ),
                      textDirection: selectedLanguage == "Arabic"
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      textAlign: selectedLanguage == "Arabic"
                          ? TextAlign.right
                          : TextAlign.left,
                    ),
                    SizedBox(
                      height: 10,
                      width: double.infinity,
                    ),
                    Directionality(
                        textDirection: selectedLanguage == "Arabic"
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: ListTile(
                          leading: widget.product.mainImage != ''
                              ? Container(
                                  width: 50.0,
                                  height: 50.0,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.circular(
                                        8.0), // Set the border radius for the image
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: NetworkImage(widget.product
                                          .mainImage), // Replace 'your_image_url' with the actual URL
                                    ),
                                  ),
                                )
                              : null,
                          title: Text(
                            widget.product.productName,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            widget.desc,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            ((widget.Price)).toStringAsFixed(1) +
                                translate(' Dh', AllArabic, AllEnglish),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )),
                    Divider(
                      height: 5,
                    ),
                    /*  Directionality(
                        textDirection: selectedLanguage == "Arabic"
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: ListTile(
                          title: Text(
                            translate(
                                "Commission AirCub", AllArabic, AllEnglish),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                            textDirection: selectedLanguage == "Arabic"
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                          ),
                          trailing: Text(
                            widget.product.rating.toStringAsFixed(1) + " Dh",
                            textDirection: selectedLanguage == "Arabic"
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                          ),
                        )),
                    Divider(
                      height: 5,
                    ),*/
                    Directionality(
                      textDirection: selectedLanguage == "Arabic"
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: ListTile(
                        title: Text(
                          translate("Temps de travail", AllArabic, AllEnglish),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Text(
                          widget.nbr.toStringAsFixed(0) + " h",
                          textDirection: selectedLanguage == "Arabic"
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          textAlign: selectedLanguage == "Arabic"
                              ? TextAlign.right
                              : TextAlign.left,
                        ),
                      ),
                    ),
                    Divider(
                      height: 5,
                    ),
                    Directionality(
                        textDirection: selectedLanguage == "Arabic"
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: ListTile(
                          title: Text(
                            translate("Date livraison", AllArabic, AllEnglish),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: Text(widget.date),
                        )),
                    Divider(
                      height: 5,
                    ),
                    Directionality(
                        textDirection: selectedLanguage == "Arabic"
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: ListTile(
                          title: Text(
                            translate("Heure livraison", AllArabic, AllEnglish),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: Text(widget.unit.substring(0, 5)),
                        )),
                    /*  Divider(
                      height: 5,
                    ),
                    ListTile(
                      title: Text(
                        translate('Total', AllArabic, AllEnglish),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        ((widget.Price * widget.nbr)).toStringAsFixed(1) +
                            " Dh",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),*/
                  ],
                ),
              ),
              SizedBox(height: 20),
              loading
                  ? Center(child: CircularProgressIndicator())
                  : Center(
                      child: ElevatedButton(
                        onPressed: () {
                          /*   if (addressController.text == '' && isNewLocationSelected) {
                      ElegantNotification.error(
                        animationDuration: const Duration(milliseconds: 600),
                        width: 360,
                        notificationPosition: NotificationPosition.bottomCenter,
                        animation: AnimationType.fromBottom,
                        title: const Text('Error'),
                        description: Text(" Aucune adresse n'a été choisie"),
                        onDismiss: () {},
                      ).show(context);
                    } else {
                      makeReservation();
                    }*/
                          sendDataToAPI();
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Color(
                              0xFF005187), // Flip color to your main color
                          onPrimary: Colors.white, // Flip color to white
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${translate('Confirmer et payer', AllArabic, AllEnglish)} ${payPalChecked ? '' : translate('en espèce', AllArabic, AllEnglish)}',
                              style: TextStyle(
                                color: Colors.white, // Flip color to white
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.shopping_cart,
                              color: Colors.white, // Flip color to white
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCustomCheckbox({
    required String label,
    required bool checked,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        onChanged(!checked);
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        margin: EdgeInsets.all(8),
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: checked ? Color(0xFF005187) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: checked ? Colors.transparent : Colors.black,
            width: 1.5,
          ),
          boxShadow: checked
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: checked ? Colors.white : Colors.black,
            ),
            Container(
                width: MediaQuery.of(context).size.width * 0.4 - 50,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: checked ? Colors.white : Colors.black,
                    fontWeight: checked ? FontWeight.bold : FontWeight.normal,
                  ),
                ))
          ],
        ),
      ),
    );
  }

  Widget buildCustomTextField({required String label}) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.all(12),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Color(0xFF005187),
            width: 2.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.grey[400]!,
            width: 1.0,
          ),
        ),
        // Additional styling can be added here
      ),
    );
  }

  Future<void> makeReservation() async {
    // Replace with your API URL
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    String? localId = prefs.getString('id');
    String apiUrl = 'https://app.aircub.ma/api/reservation';

    Map<String, dynamic> requestBody = {
      "prestation_id": widget.product.id,
      "client_id": localId,
      "date": widget.date,
      "price": widget.Price.toStringAsFixed(1),
      "nbr": widget.nbr.toString(),
      "payment_method": payPalChecked ? "Carte Bencaire" : "Paiement en espèce",
      "adresse": adress
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
        body: jsonEncode(requestBody),
      );
      print(response.statusCode);
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Reservation successful');
        showSuccessDialog(context);
      } else {
        print('Error: ${response.body}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(" ${response.body}"),
          onDismiss: () {},
        ).show(context);
      }
    } catch (error) {
      print('Error: $error');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text("Échec de la réservation"),
        onDismiss: () {},
      ).show(context);
    }
  }

  void showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Material(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.white,
            elevation: 5.0,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(
                  color: Color(0xFF005187),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Color(0xFF005187),
                    size: 50,
                  ),
                  SizedBox(height: 20),
                  Text(
                    translate('Félicitations !', AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    translate('Réservation réussie', AllArabic, AllEnglish),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        primary:
                            Color(0xFF005187), // Change to your desired color
                      ),
                      child: Text(
                        translate('OK', AllArabic, AllEnglish),
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void sendDataToAPI() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String url =
        'https://app.aircub.ma/api/demandeDeService/${widget.product.id}/accepterPrestataire/${widget.product.reviewCount}';

    print(url);
    String token = authToken;

    try {
      // Make POST request
      final response = await http.post(Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': '$token',
          },
          body: jsonEncode({"payment_method": payPalChecked ? 0 : 1}));

      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Demande bien effectue',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        showVerificationDialog(context);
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

  void showVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: Color(0xFF005187),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/image-Photoroom.png-Photoroom.png',
                width: 150,
                height: 150,
              ),
              SizedBox(height: 20),
              Text(
                translate("Réservation réussie", AllArabic, AllEnglish),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Reservations()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  primary: Colors.white, // background color
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Color(0xFF005187), // text color
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
