import 'dart:convert';
import 'dart:io';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Chats/ClientModel.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:intl/intl.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import '../../translation/drawer_tr.dart';
import 'package:http/http.dart' as http;

// ignore: must_be_immutable
class EditReservationCalender extends StatefulWidget {
  ServiceModel staff;
  DateTime date;
  EditReservationCalender({required this.date, required this.staff});
  @override
  _EditReservationCalenderState createState() =>
      _EditReservationCalenderState();
}

class _EditReservationCalenderState extends State<EditReservationCalender> {
  TextEditingController addressController = TextEditingController();
  TextEditingController nomController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController telephoneController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController telephone2Controller = TextEditingController();
  bool disponible = true;
  List<String> selectedOptions = [];
  List<String> selected = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  String? location;

  bool client = true;

  String? dropdownValue;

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

  Future<bool> _requestPermission() async {
    PermissionStatus status = await Permission.photos.request();
    print('Permission status: $status');
    return status == PermissionStatus.granted;
  }

  List<StaffMember2> _listOfCities = [];

  List<Salon> allsallons = [];
  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();
    FetchClients();

    _listOfCities.addAll(widget.staff.StaffMember2s);

    setState(() {});
  }

  List<int> staffids = [];

  List<SelectedListItem> convertToSelectedList(
      List<StaffMember2> staffMembers) {
    return staffMembers.map((staffMember) {
      staffids.add(int.parse(staffMember.id));
      return SelectedListItem(
        name: staffMember.name,
        value: staffMember.id,
        isSelected: false,
      );
    }).toList();
  }

  StaffMember2? selectedSalon;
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

  List<Client> ListClient = [];
  Future<void> FetchClients() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final url = Uri.parse('$apiurl/api/getClientBySalon');
    final response = await http.post(
      url,
      body: jsonEncode({
        'salon_id': widget.staff.salonID,
      }),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print("-------------------------------------------------------");
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final List<dynamic> salonData = responseData['clients'];
      setState(() {
        ListClient = Client.listFromJson(salonData);
      });
      if (ListClient.isEmpty) {
        setState(() {
          client = !client;
        });
      }
    } else {
      throw Exception('Failed to fetch salons');
    }
  }

  String? SelectedCity;
  Client? SelectedClient;

  bool pass = true;
  bool confpass = true;

  String currentAddress = '';

  String labelText = "00 h 00 min";
  List<String> options = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    fetchalll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      padding: EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),
          if (client) _buildTitle(translate('Client')),
          if (client) SizedBox(height: 5),
          if (client) buildDropdownwidgetClient(),
          if (client) SizedBox(height: 15),
          if (!client) _buildTitle(translate('Nom')),
          if (!client) SizedBox(height: 5),
          if (!client)
            _buildTextFormField(
                translate('Nom'), TextInputType.text, nomController),
          if (!client) SizedBox(height: 15),
          if (!client) _buildTitle(translate('Email')),
          if (!client) SizedBox(height: 5),
          if (!client)
            _buildTextFormField(
                translate('Email'), TextInputType.number, emailController),
          if (!client) SizedBox(height: 15),
          if (!client) _buildTitle(translate('Numéro de téléphone')),
          if (!client) SizedBox(height: 5),
          if (!client)
            _buildTextFormField(translate('Téléphone'), TextInputType.number,
                telephoneController),
          if (!client) SizedBox(height: 15),
          _buildTitle(translate('Adresse')),
          SizedBox(height: 5),
          AdressOption(),
          if (location == "Commandez le service à domicile")
            SizedBox(height: 15),
          if (location == "Commandez le service à domicile")
            _buildTitle('Entrer votre adress'),
          if (location == "Commandez le service à domicile")
            SizedBox(height: 5),
          if (location == "Commandez le service à domicile")
            Container(
                child: TextFormField(
              scrollPadding: EdgeInsets.all(5),
              maxLines: 3,
              minLines: 1,
              style: TextStyle(fontSize: 14),
              decoration: InputDecoration(
                labelText: translate("Adresse"),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(
                    color: Colors.grey,
                    width: 2.0,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey[200],
                labelStyle: TextStyle(color: Colors.grey),
              ),
            )),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.42,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: 15),
                    _buildTitle(translate('Téléphone')),
                    SizedBox(height: 5),
                    _buildTextFormField(translate('Numéro de téléphone'),
                        TextInputType.number, telephone2Controller),
                  ],
                ),
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.42,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: 15),
                    _buildTitle(translate('Status')),
                    SizedBox(height: 5),
                    Dropdownwidget(),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          _buildTitle(translate('Staff')),
          SizedBox(height: 5),
          CustomizableSelectableChipsstaff(
            options: _listOfCities,
            //initialSelectedOptions: ['Option 1'],
            onChanged: (options) {
              selectedSalon = options;
              fetchAvailableHours(options!.id);
            },
          ),
          SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: () async {
                storeBooking();
              },
              style: ButtonStyle(
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20.0), // Set border radius here
                  ),
                ),
              ),
              icon: Icon(Icons.save), // Add icon here
              label: Text(translate('Enregistrer')),
            ),
          )
        ],
      ),
    ));
  }

  Widget _buildTextFormField(
      String labelText, TextInputType t, TextEditingController controller) {
    return Container(
        height: 45,
        child: TextFormField(
          style: TextStyle(fontSize: 14),
          decoration: InputDecoration(
            labelText: labelText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(
                color: Colors.grey,
                width: 2.0,
              ),
            ),
            filled: true,
            fillColor: Colors.grey[200],
            labelStyle: TextStyle(color: Colors.grey),
          ),
          keyboardType: t,
          controller: controller,
        ));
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
                    translate('Félicitations !'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    translate('Reservation bien cree'),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        primary:
                            Color(0xFF005187), // Change to your desired color
                      ),
                      child: Text(
                        translate('OK'),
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

  Widget Dropdownwidget() {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.42,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text("  Recus"),
          value: dropdownValue,
          onChanged: (String? newValue) {
            setState(() {
              dropdownValue = newValue!;
            });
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
          items: <String>['Reçus', 'accepté', 'traité', 'annuler']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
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
                  value,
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

  Widget buildDropdownwidgetClient() {
    return Row(
      children: [
        Container(
          height: 45,
          width: MediaQuery.of(context).size.width * 0.9 - 150,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: Colors.grey[900]!,
              width: 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Client>(
              hint: Text(translate("Client")),
              value: SelectedClient,
              onChanged: (Client? newValue) {
                setState(() {
                  SelectedClient = newValue!;
                });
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
              items: ListClient.map<DropdownMenuItem<Client>>((Client value) {
                return DropdownMenuItem<Client>(
                  value: value,
                  child: Container(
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
        ),
        SizedBox(
            width: 10), // Add some spacing between the dropdown and the button
        ElevatedButton(
          onPressed: () {
            setState(() {
              client = !client;
            });
          },
          child: Text(translate('Ajouter un client')),
        ),
      ],
    );
  }

  Widget AdressOption() {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.9,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text("  Location"),
          value: location,
          onChanged: (String? newValue) {
            setState(() {
              location = newValue!;
            });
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
          items: <String>[
            'Aller vers le salon de coiffure',
            'Commandez le service à domicile'
          ].map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Container(
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  value,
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

  String formatTime(DateTime dateTime) {
    // Create a DateFormat object with the desired time format
    final format = DateFormat('hh:mm a');
    // Format the DateTime object and return the formatted time
    return format.format(dateTime);
  }

  Future<void> storeBooking() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      String offlineclient = jsonEncode({
        'email': emailController.text,
        'phone_number': telephoneController.text,
        'name': nomController.text,
      });

      String clientId =
          SelectedClient != null ? SelectedClient!.id.toString() : '';
      String userOffline = SelectedClient != null ? '' : offlineclient;

      Map<String, dynamic> bookingData = {
        "date": widget.date.toString().substring(0, 10),
        "staff_id": selectedSalon!.id,
        "service_id": widget.staff.id,
        "hour": formatTime(widget.date),
        "client_id": clientId,
        "payment_status": "paid",
        "booking_status": dropdownValue,
        "coupon": "",
        "description": "Description of the booking",
        'user_offline': userOffline,
      };

      final response = await http.post(
        Uri.parse('$apiurl/api/storeBooking'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': authToken,
        },
        body: jsonEncode(bookingData),
      );
      print('Booking Data:');
      bookingData.forEach((key, value) {
        print('$key: $value');
      });
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        showSuccessDialog(context);
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
  }

  Future<bool> fetchAvailableHours(String id) async {
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/getHoursFromDate'),
        body: {
          'service_id': widget.staff.id.toString(),
          'staff_id': id,
          'date': widget.date.toString().substring(0, 10),
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['HoursDisponilble'] != null) {
          List<String> allHours = [];
          if (data['HoursDisponilble'] is Map) {
            allHours = (data['HoursDisponilble'] as Map<String, dynamic>)
                .values
                .where((hour) => hour is String)
                .cast<String>()
                .toList();
            print(allHours);
          } else {
            allHours = (data['HoursDisponilble'] as List<dynamic>)
                .where((hour) => hour is String)
                .cast<String>()
                .toList();
            print(allHours);
          }
          print("abcde");
          print(widget.date.hour);
          print(widget.date.minute);
          bool isDateTimeInList = allHours.any((hour) {
            try {
              // Check if the hour is a valid date string before parsing
              if (hour.isNotEmpty) {
                DateTime parsedHour = DateTime.parse(hour);
                // Check if the hour and minute of parsedHour matches with dateTimeToCheck
                return parsedHour.hour == widget.date.hour &&
                    parsedHour.minute == widget.date.minute;
              } else {
                ElegantNotification.error(
                  animationDuration: const Duration(milliseconds: 600),
                  width: 360,
                  position: Alignment.bottomCenter,
                  animation: AnimationType.fromBottom,
                  title: const Text('Personnel indisponible'),
                  description:
                      Text("Ce personnel n'est pas disponible à cette heure"),
                  onDismiss: () {},
                ).show(context);
                return false; // Invalid date format
              }
            } catch (e) {
              ElegantNotification.error(
                animationDuration: const Duration(milliseconds: 600),
                width: 360,
                position: Alignment.bottomCenter,
                animation: AnimationType.fromBottom,
                title: const Text('Personnel indisponible'),
                description:
                    Text("Ce personnel n'est pas disponible à cette heure"),
                onDismiss: () {},
              ).show(context);
              return false; // Assume invalid dates should not match
            }
          });
          if (isDateTimeInList) {
            ElegantNotification.error(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              position: Alignment.bottomCenter,
              animation: AnimationType.fromBottom,
              title: const Text('Personnel indisponible'),
              description:
                  Text("Ce personnel n'est pas disponible à cette heure"),
              onDismiss: () {},
            ).show(context);
          }
          return isDateTimeInList;
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Personnel indisponible'),
            description:
                Text("Ce personnel n'est pas disponible à cette heure"),
            onDismiss: () {},
          ).show(context);
          return false;
          setState(() {});
        } else {
          print('Error: Invalid response structure ${response.body}');
        }
      }
    } catch (error) {
      print('Error: $error');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Personnel indisponible'),
        description: Text("Ce personnel n'est pas disponible à cette heure"),
        onDismiss: () {},
      ).show(context);
      return false;
    }
    ElegantNotification.error(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: const Text('Personnel indisponible'),
      description: Text("Ce personnel n'est pas disponible à cette heure"),
      onDismiss: () {},
    ).show(context);
    return false;
  }
}

class CustomizableSelectableChipsstaff extends StatefulWidget {
  final List<StaffMember2> options;
  final List<String> initialSelectedOptions;
  final ValueChanged<StaffMember2?> onChanged;
  final Color selectedColor;
  final Color unselectedColor;
  final TextStyle selectedTextStyle;
  final TextStyle unselectedTextStyle;

  CustomizableSelectableChipsstaff({
    required this.options,
    this.initialSelectedOptions = const [],
    required this.onChanged,
    this.selectedColor = const Color(0xFF005187),
    this.unselectedColor = Colors.grey,
    this.selectedTextStyle = const TextStyle(color: Colors.white),
    this.unselectedTextStyle = const TextStyle(color: Color(0xFF005187)),
  });

  @override
  _CustomizableSelectableChipsstaffState createState() =>
      _CustomizableSelectableChipsstaffState();
}

class _CustomizableSelectableChipsstaffState
    extends State<CustomizableSelectableChipsstaff> {
  StaffMember2? selectedOption;

  @override
  void initState() {
    super.initState();
    if (widget.initialSelectedOptions.isNotEmpty) {
      selectedOption = widget.options.firstWhere(
        (option) => widget.initialSelectedOptions.contains(option.name),
        orElse: () => widget.options
            .first, // Return a default option if no matching option found
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: widget.options.map((option) {
        final isSelected = selectedOption == option;
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedOption = null;
              } else {
                selectedOption = option;
              }
              widget.onChanged(selectedOption);
            });
          },
          child: Chip(
            label: Text(
              option.name,
              style: isSelected
                  ? widget.selectedTextStyle
                  : widget.unselectedTextStyle,
            ),
            backgroundColor:
                isSelected ? widget.selectedColor : Colors.grey[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: BorderSide(
                color: widget.selectedColor,
                width: 1,
              ),
            ),
            elevation: isSelected ? 2.0 : 0.0,
          ),
        );
      }).toList(),
    );
  }
}
