import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class Calendar extends StatefulWidget {
  Calendar({
    Key? key,
    this.colorScheme = AppColors.primaryGreen,
    required this.startdate,
    required this.enddate,
  }) : super(key: key);

  final Color colorScheme;
  final void Function(String value) startdate;
  final void Function(String value) enddate;

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.05,
      child: SfDateRangePicker(
        view: DateRangePickerView.month,
        selectionMode: DateRangePickerSelectionMode.range,
        monthViewSettings: const DateRangePickerMonthViewSettings(
          firstDayOfWeek: 1,
          viewHeaderStyle: DateRangePickerViewHeaderStyle(
            textStyle: TextStyle(
              fontSize: FontSizes.xs,
            ),
          ),
        ),
        minDate: DateTime.now(),
        rangeSelectionColor: widget.colorScheme.withOpacity(0.3),
        selectionColor: widget.colorScheme,
        startRangeSelectionColor: widget.colorScheme,
        endRangeSelectionColor: widget.colorScheme,
        todayHighlightColor: widget.colorScheme,
        headerStyle: const DateRangePickerHeaderStyle(
          textAlign: TextAlign.center,
          backgroundColor: AppColors.primaryWhite,
          textStyle: TextStyle(
            fontSize: FontSizes.xl,
          ),
        ),
        monthCellStyle: DateRangePickerMonthCellStyle(
          todayTextStyle: const TextStyle(
            fontSize: FontSizes.sm,
          ),
          todayCellDecoration: BoxDecoration(
            color: widget.colorScheme.withOpacity(0.15),
            border: Border.all(
              width: 1,
              color: widget.colorScheme,
            ),
            shape: BoxShape.circle,
          ),
          cellDecoration: BoxDecoration(
            color: AppColors.primaryWhite,
            border: Border.all(
              width: 1,
              color: AppColors.primaryGray,
            ),
            shape: BoxShape.circle,
          ),
          textStyle: const TextStyle(
            fontSize: FontSizes.sm,
          ),
        ),
        yearCellStyle: const DateRangePickerYearCellStyle(
          textStyle: TextStyle(
            fontSize: FontSizes.base,
          ),
        ),
        selectionTextStyle: const TextStyle(
          fontSize: FontSizes.base,
        ),
        rangeTextStyle: const TextStyle(
          fontSize: FontSizes.base,
        ),
        backgroundColor: AppColors.primaryWhite,
        onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
          if (args.value is PickerDateRange) {
            final startDate = args.value.startDate;
            final endDate = args.value.endDate;
            if (startDate != null && endDate != null) {
              print('Start Date: ${startDate.toString()}');
              print('End Date: ${endDate.toString()}');
              widget.startdate(startDate.toString().substring(0, 10));
              widget.enddate(endDate.toString().substring(0, 10));
            } else {
              widget.startdate("");
              widget.enddate("");
            }
          }
        },
      ),
    );
  }
}
