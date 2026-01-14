import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:flutter/material.dart';

class RadiationZoneDialog extends StatefulWidget {
  final Function(int) onSelect;
  ReservationHandler reservation;

  RadiationZoneDialog({
    required this.onSelect,
    required this.reservation,
  });

  @override
  _RadiationZoneDialogState createState() => _RadiationZoneDialogState();
}

class _RadiationZoneDialogState extends State<RadiationZoneDialog> {
  int _selectedSeats = 5;
  @override
  Widget build(BuildContext context) {
    return /*Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child:*/
        contentBox(context);
    //);
  }

  contentBox(context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(height: 20),
          Text(
            'Choisissez la zone de radiation',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  Icons.remove,
                  size: 30,
                ),
                onPressed: () {
                  setState(() {
                    if (_selectedSeats > 1) {
                      _selectedSeats--;
                      widget.reservation.radiat = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
              SizedBox(width: 10),
              Text(
                '$_selectedSeats Km',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 10),
              IconButton(
                icon: Icon(
                  Icons.add,
                  size: 30,
                ),
                onPressed: () {
                  setState(() {
                    if (_selectedSeats < 20) {
                      _selectedSeats++;
                      widget.reservation.radiat = _selectedSeats;
                    }
                  });
                },
                color: AppColors.primaryGreenDark,
              ),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
