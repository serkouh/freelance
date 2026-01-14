import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

typedef ChangeDateCallback = void Function(DateTime date);

class InputDatePicker extends StatefulWidget {
  InputDatePicker({
    super.key,
    required this.hintText,
    this.totalLines = 1,
    this.onDateSelected,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final String hintText;
  final int totalLines;
  final ChangeDateCallback? onDateSelected;
  DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<InputDatePicker> createState() => _InputDatePickerState();
}

class _InputDatePickerState extends State<InputDatePicker> {
  String? _displayDate;
  TextEditingController cont = new TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print("-----------------");
    print(widget.initialDate);
    inillise();
  }

  inillise() async {
    localdata data = localdata();

    cont.text = await data.getDateNaissanceFromSharedPreferences();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Remove focus from other text fields
        FocusScope.of(context).requestFocus(FocusNode());
        showDatePicker(
          builder: (context, child) {
            return Theme(
              data: ThemeData.light().copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Colors.black, // DatePicker's primary color
                  onPrimary: Colors.white, // DatePicker's text color
                ),
                buttonTheme:
                    ButtonThemeData(textTheme: ButtonTextTheme.primary),
              ),
              child: child!,
            );
          },
          context: context,
          initialDate: widget.initialDate,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
        ).then(
          (value) {
            if (value != null) {
              final String formattedDate =
                  DateFormat('yyyy/MM/dd').format(value);
              setState(() {
                cont.text = formattedDate;
                if (widget.onDateSelected != null) {
                  widget.onDateSelected!(value);
                }
              });
            }
          },
        );
      },
      child: AbsorbPointer(
        child: TextField(
          controller: cont,
          decoration: InputDecoration(
            hintText: "Choisir la date",
            hintStyle: TextStyle(color: Colors.black), // Set hint text color
            prefixIcon: const Icon(Icons.calendar_today,
                color: Colors.black), // Icon color
            enabled: false,
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.transparent,
              ),
            ),
          ),
          style: TextStyle(color: Colors.black), // Set text color
        ),
      ),
    );
  }
}
