import 'package:flutter/material.dart';

class YourDataModel {
  static List<YourDataModel> data = [
    YourDataModel('Reference1', 'Date1', 'Method1', 100, 10, 90),
    YourDataModel('Reference2', 'Date2', 'Method2', 150, 15, 135),
    // Add more data entries as needed
  ];

  final String reference;
  final String date;
  final String paymentMethod;
  final double totalSales;
  final double aircubCommission;
  final double grossRevenue;

  YourDataModel(
    this.reference,
    this.date,
    this.paymentMethod,
    this.totalSales,
    this.aircubCommission,
    this.grossRevenue,
  );
}

class ColumnTableHeader extends StatelessWidget {
  final String text;

  const ColumnTableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Color(0xFF005187),
      ),
      child: Text(
        text,
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}

class DataCellTable extends StatelessWidget {
  final String text;

  const DataCellTable(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.0),
      child: Text(text),
    );
  }
}
