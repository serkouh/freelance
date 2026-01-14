import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/job_details_screen.dart';
import 'package:radiologieapp/presentation/widgets/custom_badge.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

class RempAppointmentCard extends StatelessWidget {
  RempAppointmentCard({super.key, required this.application});
  JobApplication application;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JobDetailsScreen()),
        );
        //  context.pushNamed('details_job', pathParameters: {'id': '1'});
      },
      child: Row(
        children: [
          Column(
            children: [
              _shortDate(
                date: application.job.startDate,
              ),
              SizedBox(
                height: Spacing.xsmall,
              ),
              _shortDate(
                date: application.job.endDate,
              ),
            ],
          ),
          SizedBox(
            width: Spacing.base,
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Paddings.base,
                vertical: Paddings.base,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryGray.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primaryGray,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  _cardHeader(),
                  SizedBox(
                    height: Spacing.xsmall,
                  ),
                  _cardBody(),
                  SizedBox(
                    height: Spacing.xsmall,
                  ),
                  _cardFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardFooter() {
    return Row(
      children: [
        const Icon(
          Remix.map_pin_2_fill,
          size: FontSizes.base,
          color: Colors.black87,
        ),
        SizedBox(
          width: Spacing.xsmall,
        ),
        const Text(
          'Saint denis, 93200',
          style: TextStyle(
            fontSize: FontSizes.base,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _cardBody() {
    return Row(
      children: [
        Text(
          '${application.job.postedBy} • ${application.status}',
          style: TextStyle(
            fontSize: FontSizes.base,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Remplacement',
            style: TextStyle(
              fontSize: FontSizes.lg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        CustomBadge(
          text: application.status,
          icon: Remix.checkbox_circle_fill,
          iconSize: FontSizes.base,
        ),
      ],
    );
  }

  Widget _shortDate({
    required DateTime date,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          Text(
            DateFormat('EEE', 'fr').format(date).replaceAll('.', ''),
            style: const TextStyle(
              fontSize: FontSizes.base,
              height: 1,
            ),
          ),
          Text(
            DateFormat('d').format(date),
            style: const TextStyle(
              fontSize: FontSizes.xl2,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class CabinetAppointmentCard extends StatelessWidget {
  const CabinetAppointmentCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JobDetailsScreen()),
        );
        // context.pushNamed('details_job', pathParameters: {'id': '1'});
      },
      child: Row(
        children: [
          Column(
            children: [
              _shortDate(
                date: DateTime(2023, 4, 21),
              ),
              SizedBox(
                height: Spacing.xsmall,
              ),
              _shortDate(
                date: DateTime(2023, 5, 4),
              ),
            ],
          ),
          SizedBox(
            width: Spacing.base,
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Paddings.base,
                vertical: Paddings.base,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryGray.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primaryGray,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  _cardHeader(),
                  SizedBox(
                    height: Spacing.xsmall,
                  ),
                  _cardBody(),
                  SizedBox(
                    height: Spacing.xsmall,
                  ),
                  _cardFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardFooter() {
    return Row(
      children: [
        const Icon(
          Remix.map_pin_2_fill,
          size: FontSizes.base,
          color: Colors.black87,
        ),
        SizedBox(
          width: Spacing.xsmall,
        ),
        Text(
          'Saint denis, 93200',
          style: TextStyle(
            fontSize: FontSizes.base,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _cardBody() {
    return const Row(
      children: [
        Text(
          'Médecin généraliste • Traité',
          style: TextStyle(
            fontSize: FontSizes.base,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Dr. Dupont',
          style: TextStyle(
            fontSize: FontSizes.lg,
            fontWeight: FontWeight.bold,
          ),
        ),
        CustomBadge(
          text: 'Confirmé',
          icon: Remix.checkbox_circle_fill,
          iconSize: FontSizes.base,
          color: AppColors.primaryBlue,
        ),
      ],
    );
  }

  Widget _shortDate({
    required DateTime date,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          Text(
            DateFormat('EEE', 'fr').format(date).replaceAll('.', ''),
            style: const TextStyle(
              fontSize: FontSizes.base,
              height: 1,
            ),
          ),
          Text(
            DateFormat('d').format(date),
            style: const TextStyle(
              fontSize: FontSizes.xl2,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
