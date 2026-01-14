import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:location/location.dart' as loc;

class SelectTime extends StatefulWidget {
  const SelectTime({
    Key? key,
    required this.onDropOffSelected,
    required this.reservation,
  }) : super(key: key);

  final VoidCallback onDropOffSelected;
  final ReservationHandler reservation;

  @override
  _SelectTimeState createState() => _SelectTimeState();
}

class _SelectTimeState extends State<SelectTime> {
  int _selectedSeats = 1;
  int _selectedSeats2 = 1;

  DateTime? _selectedDate;
  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getCurrentLocatsion();
  }

  String banana = '';

  void getCurrentLocatsion() async {
    loc.Location location = loc.Location();
    loc.LocationData locationData = await location.getLocation();
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          locationData.latitude!, locationData.longitude!);

      if (placemarks.isNotEmpty && banana == '') {
        String? cityName = placemarks[0].locality;
        print('City Name: $cityName');
        if (cityName.toString() != "null" &&
            (cityName.toString().toLowerCase() == "tanger" ||
                cityName.toString().toLowerCase() == "طنجة" ||
                cityName.toString().toLowerCase() == "tangier")) {
          banana = '1';
          ProfileHandler().updateville("1");
          ProfileHandler().updategeolocation(locationData.latitude.toString(),
              locationData.longitude.toString());
        } else {
          setState(() {
            banana = 'no';
          });
        }
      } else {}
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: //banana != 'no'
            true
                ? [
                    const Center(
                      child: DragHandle(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      translate("Quand prenez-vous le trajet ?"),
                      style: TextStyle(
                        fontSize: FontSizes.xLarge,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedSeats = 1;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.book,
                                  color: _selectedSeats == 1
                                      ? AppColors.primaryGreenDark
                                      : Colors.grey,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  translate('Maintenant'),
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedSeats == 1
                                        ? AppColors.primaryGreenDark
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        GestureDetector(
                          onTap: () {
                            _selectDateTime(
                                context); // Call function to show date picker
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  color: _selectedSeats == 2
                                      ? AppColors.primaryGreenDark
                                      : Colors.grey,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _selectedDate == null
                                      ? translate("Sélectionner le jour")
                                      : _selectedDate
                                          .toString()
                                          .substring(0, 16),
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedSeats == 2
                                        ? AppColors.primaryGreenDark
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.6,
                        child: const Divider(
                          color: AppColors.primaryGreenDark,
                          thickness: 2.0, // Adjust thickness as needed
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (selectedLanguage == 'arabic')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 20),
                          IconButton(
                            icon: const Icon(
                              Icons.remove,
                              size: 30,
                            ),
                            onPressed: () {
                              setState(() {
                                if (_selectedSeats2 > 1) {
                                  _selectedSeats2--;
                                  widget.reservation.passengers =
                                      _selectedSeats2;
                                }
                              });
                            },
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$_selectedSeats2',
                            style: const TextStyle(
                              fontSize: FontSizes.large,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(
                              Icons.add,
                              size: 30,
                            ),
                            onPressed: () {
                              setState(() {
                                if (_selectedSeats2 < 5) {
                                  _selectedSeats2++;
                                  widget.reservation.passengers =
                                      _selectedSeats2;
                                }
                              });
                            },
                            color: AppColors.primaryGreenDark,
                          ),
                          const Spacer(),
                          Text(
                            translate("Combien de places ?"),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.grey.shade900,
                            ),
                          ),
                          const SizedBox(width: 20),
                        ],
                      ),
                    if (selectedLanguage != 'arabic')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              translate("Combien de places ?"),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.grey.shade900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            icon: const Icon(
                              Icons.remove,
                              size: 30,
                            ),
                            onPressed: () {
                              setState(() {
                                if (_selectedSeats2 > 1) {
                                  _selectedSeats2--;
                                  widget.reservation.passengers =
                                      _selectedSeats2;
                                }
                              });
                            },
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$_selectedSeats2',
                            style: const TextStyle(
                              fontSize: FontSizes.large,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(
                              Icons.add,
                              size: 30,
                            ),
                            onPressed: () {
                              setState(() {
                                if (_selectedSeats2 < 5) {
                                  _selectedSeats2++;
                                  widget.reservation.passengers =
                                      _selectedSeats2;
                                }
                              });
                            },
                            color: AppColors.primaryGreenDark,
                          ),
                        ],
                      ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          print('Confirm Seats: $_selectedSeats');
                          if (_selectedSeats == 1) {
                            widget.reservation.now = true;
                            widget.reservation.dateReservation =
                                DateTime.now().toString().substring(0, 16);
                          } else {
                            widget.reservation.now = false;
                            widget.reservation.dateReservation =
                                _selectedDate.toString().substring(0, 16);
                          }
                          widget.onDropOffSelected();
                        },
                        style: BtnStyles.primaryBtn(),
                        child: Text(translate('Suivant')),
                      ),
                    ),
                  ]
                : [
                    const Center(
                      child: DragHandle(),
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(
                      height: 20,
                    ),
                    Center(
                        child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16.0),
                        topRight: Radius.circular(16.0),
                      ),
                      child: Image.asset(
                        'assets/images/icons/404-error-icon-design-vector-Photoroom.png', // Replace with your image asset path
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    )),
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        // translate("La course a été annulée."),
                        "La ville n'est pas disponible.",
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Votre ville sera bientôt disponible.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
      ),
    );
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3)),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreenDark, // Use your green color here
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (BuildContext context, Widget? child) {
          return Theme(
            data: ThemeData.light().copyWith(
              colorScheme: const ColorScheme.light(
                primary:
                    AppColors.primaryGreenDark, // Use your green color here
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _selectedSeats = 2; // Assuming you're setting seats here
        });
      }
    }
  }
}
