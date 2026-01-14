import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';

class SimpleCols extends StatelessWidget {
  const SimpleCols({
    super.key,
    required this.items,
    this.bottomSpacing = 8,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
  });

  final List<String> items;
  final double bottomSpacing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: mainAxisAlignment,
          children: [
            ...items.map(
              (text) => Text(
                text,
                style: const TextStyle(
                  fontSize: FontSizes.sm,
                  color: Colors.black87,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}
