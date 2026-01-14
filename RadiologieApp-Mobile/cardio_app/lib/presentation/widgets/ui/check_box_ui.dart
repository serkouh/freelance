import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CheckBoxUI extends StatefulWidget {
  const CheckBoxUI({
    super.key,
    this.color = Colors.blue,
    this.value = true,
    this.onChanged,
  });

  final Color color;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  _CheckBoxUIState createState() => _CheckBoxUIState();
}

class _CheckBoxUIState extends State<CheckBoxUI> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  void _handleChanged(bool? newValue) {
    if (newValue != null) {
      setState(() {
        _value = newValue;
      });
      if (widget.onChanged != null) {
        widget.onChanged!(newValue);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      visualDensity: const VisualDensity(
        horizontal: VisualDensity.minimumDensity,
        vertical: VisualDensity.minimumDensity,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      activeColor: widget.color,
      checkColor: Colors.white,
      side: const BorderSide(
        color: Colors.black54,
        width: 2,
      ),
      value: _value,
      onChanged: _handleChanged,
    );
  }
}
