import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:syncfusion_flutter_core/theme.dart';

class PriceRangeSelector extends StatelessWidget {
  const PriceRangeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.color = AppColors.primaryGreen,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SfSliderTheme(
      data: SfSliderThemeData(
        tooltipBackgroundColor: color,
      ),
      child: SfSlider(
        min: 0.0,
        max: 700.0,
        value: value,
        interval: 70,
        showTicks: true,
        showLabels: true,
        enableTooltip: true,
        activeColor: color,
        minorTicksPerInterval: 0,
        onChanged: (dynamic value) {
          onChanged(value as double);
        },
      ),
    );
  }
}
