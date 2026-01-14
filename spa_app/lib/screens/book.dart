import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/Models/Staff.dart';
import 'package:spa_app/page_transltion/Reservation_tr.dart';

class Book extends StatefulWidget {
  final String serviceId;

  const Book({required this.serviceId});

  @override
  _BookState createState() => _BookState();
}

class _BookState extends State<Book> {
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String? selectedOption;
  String notes = '';
  String adress = '';
  String couponCode = '';
  bool home = false;
  bool at_salon = false;
  int? selectedStaffIndex;
  String id_staff = '';
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController backupController = TextEditingController();
  List<Staff> stf = [];
  Future<void> fetchAvailableStaff() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    nameController.text = prefs.getString('name').toString();
    phoneController.text = prefs.getString('phone').toString();

    print(widget.serviceId.toString());
    try {
      final response = await http.get(Uri.parse(
          'https://app.spabooking.pro/api/getServiceById/${widget.serviceId}'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['service'] != null) {
          Map<String, dynamic> serviceData = data['service'];

          setState(() {
            home = serviceData['enable_at_customer_address'] == '1';
            at_salon = serviceData['enable_booking_at_salon'] == '1';
          });

          // Now, you can use the 'name', 'address', 'description', and 'images' as needed.
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    try {
      final response = await http.post(
          Uri.parse('https://app.spabooking.pro/api/getStaff'),
          body: {"service_id": widget.serviceId.toString()});
      if (response.statusCode == 200) {
        print('good');

        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == true && data['staff'] != null) {
          List<Map<String, dynamic>> staffList =
              List<Map<String, dynamic>>.from(data['staff']);
          stf =
              staffList.map((staffData) => Staff.fromJson(staffData)).toList();
          setState(() {});
        } else {
          print('Error: Invalid response structure');
          return;
        }
      } else {
        print('Error: ${response.statusCode} : ${response.body}');
        return;
      }
    } catch (error) {
      print('Error: $error');
      return;
    }
  }

  String at_salons = '';
  String at_home = "";
  String selectedHour = ''; // Variable to store the selected hour
  List<String> staffAvailabilityDates = [];
  List<String> staffAvailabilityhours = [];

  Future<void> fetchStaffAvailability(String staffId) async {
    print(widget.serviceId);
    try {
      final response = await http.post(
        Uri.parse('https://app.spabooking.pro/api/getDateFromStaff'),
        body: {
          'service_id': widget.serviceId,
          'staff_id': staffId,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == true && data['date'] != null) {
          // Assuming 'dates' is the key containing the list of dates in the response
          Map<String, String> dateMap = Map<String, String>.from(data['date']);
          staffAvailabilityDates = dateMap.values.toList();
          for (int a = 0; a < staffAvailabilityDates.length; a++) {
            staffAvailabilityDates[a] =
                "20" + staffAvailabilityDates[a] + " 00:00:00.000";
          }
          setState(() {});
        } else {
          print('Error: Invalid response structure ${response.body}');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  Future<void> fetchAvailableHours() async {
    try {
      final response = await http.post(
          Uri.parse('https://app.spabooking.pro/api/getHoursFromDate'),
          body: {
            'service_id': widget.serviceId,
            'staff_id': stf[selectedStaffIndex!].id,
            'date': selectedDate.toString().substring(0, 10),
          });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == true && data['HoursDisponilble'] != null) {
          staffAvailabilityhours = (data['HoursDisponilble'] as List<dynamic>)
              .map((dynamic item) => item.toString())
              .toList();
          /* for (int a = 0; a < staffAvailabilityhours.length; a++) {
            staffAvailabilityhours[a] =
                "20" + staffAvailabilityhours[a] + " 00:00:00.000";
          }*/
          setState(() {});
          print("aaaaaa" + staffAvailabilityhours.toString());
        } else {
          print('Error: Invalid response structure ${response.body}');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
      return;
    }
  }

  Future<void> storeBooking(
      String date,
      String staffId,
      String serviceId,
      String hour,
      String clientId,
      String paymentStatus,
      String bookingStatus) async {
    try {
      final response = await http.post(
          Uri.parse('https://app.spabooking.pro/api/storeBooking'),
          body: {
            'date': date,
            'staff_id': staffId,
            'service_id': serviceId,
            'hour': hour,
            'client_id': clientId,
            'payment_status': paymentStatus,
            'booking_status': bookingStatus,
            'coupon': '',
            'description': '',
          });

      if (response.statusCode == 200) {
        // Handle success, if needed
      } else {
        print('Error: ${response.statusCode}');
        // Handle the error
      }
    } catch (error) {
      print('Error: $error');
      // Handle the error
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();

    fetchAvailableStaff();
  }

  late SharedPreferences _prefsss;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefsss = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefsss.getString('selectedLanguage') ?? 'Frensh';
    });
    at_salons = translate("Aller vers le salon de coiffure", Reservation_Arabic,
        Reservation_English);
    at_home = translate("Commandez le service a domicile", Reservation_Arabic,
        Reservation_English);
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefsss.setString('selectedLanguage', language);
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
            translate("Resevation", Reservation_Arabic, Reservation_English)),
        backgroundColor: const Color(0xFFD91B5B),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (home) _buildCheckbox(at_salons),
              const SizedBox(height: 20.0),
              if (at_salon) _buildCheckbox(at_home),
              const SizedBox(height: 20.0),
              AnimatedContainer(
                duration: Duration(milliseconds: 500),
                height: selectedOption == at_home ? 144.0 : 0.0,
                child: Visibility(
                  visible: selectedOption == at_home,
                  child: _buildSection(
                    title: translate(
                        "Adresse", Reservation_Arabic, Reservation_English),
                    child: _buildTextField(
                      onChanged: (value) {
                        setState(() {
                          adress = value;
                        });
                        print(adress);
                      },
                      hintText: translate("Entrez votre adresse ici",
                          Reservation_Arabic, Reservation_English),
                    ),
                  ),
                ),
              ),
              AnimatedContainer(
                  duration: Duration(milliseconds: 500),
                  height: selectedOption == at_home ? 20.0 : 0.0,
                  child: Visibility(
                    child: Container(),
                  )),

              buildStaffSelectionUI(),
              const SizedBox(height: 20.0),
              _buildSection2(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          onTap: staffAvailabilityDates.isEmpty
                              ? null // Disable onTap if the list is empty
                              : () => _selectDate(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            decoration: BoxDecoration(
                              color: staffAvailabilityDates.isEmpty
                                  ? Colors
                                      .grey // Set to grey if the list is empty
                                  : const Color(0xFFD91B5B),
                              borderRadius: BorderRadius.circular(15.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today, color: Colors.white),
                                SizedBox(width: 8.0),
                                Text(
                                  translate("Choisir Date", Reservation_Arabic,
                                      Reservation_English),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: staffAvailabilityhours.isNotEmpty
                              ? () => _showAvailableHours(
                                  context, staffAvailabilityhours)
                              : null,
                          child: Opacity(
                            opacity:
                                staffAvailabilityhours.isNotEmpty ? 1.0 : 0.5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 12.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD91B5B),
                                borderRadius: BorderRadius.circular(15.0),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.access_time, color: Colors.white),
                                  SizedBox(width: 8.0),
                                  Text(
                                    translate(
                                        "Choisir l'heure",
                                        Reservation_Arabic,
                                        Reservation_English),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${translate("Date choisi:", Reservation_Arabic, Reservation_English)}  ${selectedDate.toLocal().toString().substring(0, 10)} | ${selectedTime.format(context)}',
                          style: const TextStyle(
                            fontSize: 16.0,
                            color: Color(0xFFD91B5B),
                            fontWeight: FontWeight
                                .bold, // Added fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

              // Option Section

              Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 10.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9), // Light gray background
                    borderRadius: BorderRadius.circular(15.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          translate("Téléphone", Reservation_Arabic,
                              Reservation_English),
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD91B5B),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        TextField(
                          keyboardType: TextInputType.phone,
                          controller: phoneController,
                          decoration: InputDecoration(
                            hintText: translate(
                                "Entrez votre numéro de téléphone",
                                Reservation_Arabic,
                                Reservation_English),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        Text(
                          translate(
                              "Nom", Reservation_Arabic, Reservation_English),
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD91B5B),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            hintText: translate("Entrez votre nom",
                                Reservation_Arabic, Reservation_English),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        Text(
                          translate("Message", Reservation_Arabic,
                              Reservation_English),
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD91B5B),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        TextField(
                          minLines: 2,
                          maxLines: 5,
                          controller: backupController,
                          decoration: InputDecoration(
                            hintText: translate("Entrez votre message ici",
                                Reservation_Arabic, Reservation_English),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        )
                      ])),

              const SizedBox(height: 20.0),

// Coupon Code Section
              /*   _buildSection(
                title: 'Coupon Code',
                child: _buildTextField(
                  onChanged: (value) {
                    setState(() {
                      couponCode = value;
                    });
                  },
                  hintText: 'Enter your coupon code here',
                ),
              ),
              const SizedBox(height: 20.0),*/

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      String adress_ = '';
                      String adress_home = "null";

                      if (selectedOption == at_home) {
                        adress_ = "client";
                      } else if (selectedOption == at_salons) {
                        adress_ = "salon";
                        adress_home = adress;
                      }
                      if (adress_home == '') {
                        adress_home = "null";
                      }
                      if (selectedTime != TimeOfDay.now() &&
                          adress_ != '' &&
                          !(adress_ == at_home && adress_home == "null") &&
                          backupController.text != '' &&
                          phoneController.text != '') {
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        String? localId = prefs.getString('id').toString();
                        String formattedHour =
                            selectedTime.hour.toString().padLeft(2, '0');
                        String formattedMinute =
                            selectedTime.minute.toString().padLeft(2, '0');
                        String formattedTime =
                            '$formattedHour:$formattedMinute';

                        Map<String, dynamic> bookingData = {
                          "date": selectedDate
                              .toLocal()
                              .toString()
                              .substring(2, 10),
                          "staff_id": id_staff,
                          "service_id": widget.serviceId,
                          "hour": formattedTime + ':00',
                          "client_id": localId.toString(),
                          "payment_status": "Payé",
                          "booking_status": "reçu",
                          "coupon": "",
                          "description": backupController.text,
                          "at_address": adress_,
                          "phone_number": phoneController.text,
                          "address": adress_home,
                        };
                        print('Booking Data:');
                        bookingData.forEach((key, value) {
                          print('$key: $value');
                        });
                        final response = await http.post(
                          Uri.parse(
                              'https://app.spabooking.pro/api/storeBooking'),
                          headers: <String, String>{
                            'Content-Type': 'application/json',
                            // Add any additional headers as needed
                          },
                          body: jsonEncode(bookingData),
                        );

                        if (response.statusCode == 200) {
                          print('Booking data sent successfully');
                          ElegantNotification.success(
                            animationDuration:
                                const Duration(milliseconds: 600),
                            width: 360,
                            position: Alignment.bottomCenter,
                            animation: AnimationType.fromBottom,
                            title: const Text('success'),
                            description:
                                const Text('Reservastion bien accomplis'),
                            onDismiss: () {},
                          ).show(context);
                        } else {
                          print(
                              'Failed to send booking data. Status code: ${response.statusCode}');
                          print('Response body: ${response.body}');
                          ElegantNotification.error(
                            animationDuration:
                                const Duration(milliseconds: 600),
                            width: 360,
                            position: Alignment.bottomCenter,
                            animation: AnimationType.fromBottom,
                            title: const Text('Error'),
                            description: const Text('Complete formulaire'),
                            onDismiss: () {},
                          ).show(context);
                        }
                      } else {
                        ElegantNotification.error(
                          animationDuration: const Duration(milliseconds: 600),
                          width: 360,
                          position: Alignment.bottomCenter,
                          animation: AnimationType.fromBottom,
                          title: const Text('Error'),
                          description: const Text('Complete formulaire'),
                          onDismiss: () {},
                        ).show(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      primary: const Color(0xFFD91B5B), // Pink color
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold, // Bold text
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            15.0), // Adjust the radius as needed
                      ),
                      minimumSize: const Size(
                          150.0, 50.0), // Adjust the width and height as needed
                      elevation: 5.0, // Add elevation (shadow)
                    ),
                    child: Text(
                      translate("Réserver maintenant", Reservation_Arabic,
                          Reservation_English),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  Text(
                    '${translate("Prix", Reservation_Arabic, Reservation_English)}: ${calculateTotalPrice()} Dh',
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Color(0xFFD91B5B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double calculateTotalPrice() {
    return 750.0;
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9), // Light gray background
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD91B5B),
            ),
          ),
          const SizedBox(height: 12.0),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required ValueChanged<String> onChanged,
    required String hintText,
  }) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSection2({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
        ],
      ),
    );
  }

  Widget _buildCheckbox(String option) {
    bool isSelected = selectedOption == option;

    return GestureDetector(
      onTap: () {
        setState(() {
          isSelected = !isSelected;
          selectedOption = option;
        });
      },
      child: Container(
        height: 50,
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD91B5B) : Colors.white,
          borderRadius: BorderRadius.circular(15.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  isSelected = value ?? false;
                  selectedOption = isSelected ? option : null;
                });
              },
              activeColor: const Color(0xFFD91B5B),
            ),
            const SizedBox(width: 8.0),
            Text(
              option,
              style: TextStyle(
                fontSize: 16.0,
                color: isSelected ? Colors.white : const Color(0xFFD91B5B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool preficate(DateTime day) {
    // If initialDate is provided, check if it's selectable
    if (day.isAtSameMomentAs(selectedDate)) {
      return staffAvailabilityDates.contains(selectedDate.toString());
    }

    // Check if the day is selectable
    return staffAvailabilityDates.contains(day.toString());
  }

  Future<void> _selectDate(BuildContext context) async {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd");
    String formattedDate =
        dateFormat.format(DateTime.parse(staffAvailabilityDates[0]));
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(formattedDate).add(const Duration(days: 0)),
      firstDate: DateTime(2022),
      lastDate: DateTime(2101),
      selectableDayPredicate: preficate,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFFD91B5B),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFD91B5B), // Button color
            ).copyWith(secondary: const Color(0xFFD91B5B)),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null &&
        staffAvailabilityDates.contains(pickedDate.toString())) {
      setState(() {
        selectedDate = pickedDate;
      });
      await fetchAvailableHours();
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description:
            const Text('Failed to connect, incorrect identifier or password'),
        onDismiss: () {},
      ).show(context);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFFD91B5B),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFD91B5B), // Button color
            ).copyWith(secondary: const Color(0xFFD91B5B)),
          ),
          child: child!,
        );
      },
    );
    if (pickedTime != null && pickedTime != selectedTime) {
      setState(() {
        selectedTime = pickedTime;
      });
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text(
            'Échec de la connexion, identifiant ou mot de passe incorrect'),
        onDismiss: () {},
      ).show(context);
    }
  }

  Widget buildStaffSelectionUI() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 3,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate("Choisir un staff", Reservation_Arabic,
                    Reservation_English) +
                ' :',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD91B5B)),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            itemCount: stf.length,
            itemBuilder: (context, index) {
              return CheckboxListTile(
                title: Text(stf[index].name),
                // subtitle: Text('ID: ${stf[index].id}'),
                value: selectedStaffIndex == index,
                onChanged: (bool? value) async {
                  setState(() {
                    id_staff = stf[index].id;
                    selectedStaffIndex = value! ? index : null;
                  });
                  await fetchStaffAvailability(stf[index].id);
                },
              );
            },
          ),
          /* SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (selectedStaffIndex != null) {
                Staff selectedStaff = stf[selectedStaffIndex!];
                // Do something with the selected staff
                print(
                  'Selected Staff: ${selectedStaff.name}, ID: ${selectedStaff.id}',
                );
              } else {
                // Handle the case where no staff is selected
                print('No staff selected');
              }
            },
            child: Text('Confirm Selection'),
          ),*/
        ],
      ),
    );
  }

  void _showAvailableHours(BuildContext context, List<dynamic> availableHours) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select Available Hour:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: List.generate(availableHours.length, (index) {
                          String hour = availableHours[index];
                          return ListTile(
                            title: Text(hour.substring(0, 5)),
                            leading: Radio<String>(
                              value: hour,
                              groupValue: selectedHour,
                              onChanged: (String? value) {
                                setState(() {
                                  selectedHour = value!;
                                  selectedTime = TimeOfDay(
                                      hour: int.parse(
                                          selectedHour.substring(0, 2)),
                                      minute: int.parse(
                                          selectedHour.substring(3, 5)));
                                });
                              },
                            ),
                            onTap: () {
                              setState(() {
                                selectedHour = hour;
                              });
                            },
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedHour = selectedHour;
                        selectedTime = TimeOfDay(
                            hour: int.parse(selectedHour.substring(0, 2)),
                            minute: int.parse(selectedHour.substring(3, 5)));
                      });
                      print('Selected hour: $selectedHour');
                      Navigator.pop(context);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
