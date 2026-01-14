import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/widgets/drag_handle.dart';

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

  DateTime _selectedDate = DateTime.now(); // Added to store the selected date
  String? rideType = 'Instantané';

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
        children: [
          const Center(
            child: DragHandle(),
          ),
          const SizedBox(height: 10),
          Text(
            'Choisissez le type de trajet',
            style: TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.w900,
              color: Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Radio(
                activeColor: AppColors.primaryGreenDark,
                value: 'Instantané',
                groupValue: rideType,
                onChanged: (value) {
                  setState(() {
                    rideType == 'Instantané'
                        ? rideType = 'Planifié'
                        : rideType = 'Instantané';
                  });
                  widget.reservation.instant = true;
                  print(widget.reservation.instant);
                },
              ),
              GestureDetector(
                  onTap: () {
                    setState(() {
                      rideType == 'Instantané'
                          ? rideType = 'Planifié'
                          : rideType = 'Instantané';
                    });
                    widget.reservation.instant = true;
                    print(widget.reservation.instant);
                  },
                  child: const Text(
                    'Instantané',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  )),
              const SizedBox(width: 20.0),
              Radio(
                activeColor: AppColors.primaryGreenDark,
                value: 'Planifié',
                groupValue: rideType,
                onChanged: (value) {
                  setState(() {
                    rideType == 'Planifié'
                        ? rideType = 'Instantané'
                        : rideType = 'Planifié';
                  });
                  widget.reservation.instant = false;
                  print(widget.reservation.instant);
                },
              ),
              GestureDetector(
                  onTap: () {
                    setState(() {
                      rideType == 'Planifié'
                          ? rideType = 'Instantané'
                          : rideType = 'Planifié';
                    });
                    widget.reservation.instant = false;
                    print(widget.reservation.instant);
                  },
                  child: const Text(
                    'Planifié',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                print('Confirm Seats: $_selectedSeats');
                widget.onDropOffSelected();
              },
              style: BtnStyles.primaryBtn(),
              child: const Text('Suivant ->'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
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
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedSeats = 2;
      });
    }
  }
}
