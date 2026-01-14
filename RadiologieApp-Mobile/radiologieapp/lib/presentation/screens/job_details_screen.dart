import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/day_hours_selection_box.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryLightGray,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.symmetric(
            vertical: Paddings.base,
          ),
          child: Column(
            children: [
              const DayHoursSelectionBox(
                allowEdit: false,
              ),
              SizedBox(height: Spacing.base),
              const DayHoursSelectionBox(
                allowEdit: false,
              ),
              SizedBox(height: Spacing.base),
              const DayHoursSelectionBox(
                allowEdit: false,
              ),
              SizedBox(height: Spacing.base),
              const DayHoursSelectionBox(
                allowEdit: false,
              ),
              SizedBox(height: Spacing.base),
              const DayHoursSelectionBox(
                allowEdit: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(
          Remix.arrow_left_line,
          size: FontSizes.xl4,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      title: const Text(
        'Créneaux disponibles',
        style: TextStyle(
          fontSize: FontSizes.xl,
        ),
      ),
    );
  }
}
