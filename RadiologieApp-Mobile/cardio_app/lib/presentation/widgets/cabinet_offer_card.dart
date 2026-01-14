import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/presentation/screens/remplacant/offer_remp_detail_screen.dart';
import 'package:radiologieapp/presentation/widgets/custom_badge.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class CabinetOfferCard extends StatelessWidget {
  final Job job;
  final bool auth;
  const CabinetOfferCard({
    Key? key,
    required this.job,
    required this.auth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      // Add Material widget here
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OfferRempDetailScreen(job: job, auth: auth),
            ),
          );
        },
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              /*  _cardHeader(),
              const SizedBox(height: 12),*/
              _cardBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardBody() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.grey[200],
          backgroundImage: const NetworkImage(
            'https://lh3.googleusercontent.com/p/AF1QipNtIUX2xqbGheRBYoGEgFqdDiICveGDNAaCM8y8=s680-w680-h510',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // cabinet name
              Text(
                job.title,
                style: TextStyle(
                  color: AppColors.primaryBlack,
                  fontSize: FontSizes.lg,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Transform.translate(
                    offset: const Offset(-0.8, 0),
                    child: Image.asset(
                      'assets/images/icons/marker.png',
                      width: 20,
                      height: 20,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    job.location,
                    style: TextStyle(
                      color: AppColors.primaryBlack,
                      fontSize: FontSizes.sm,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Image.asset(
                    'assets/images/icons/schedule.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    formatDates(
                        job.startDate.toString(), job.endDate.toString()),
                    style: TextStyle(
                      color: AppColors.primaryBlack,
                      fontSize: FontSizes.sm,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (auth) const SizedBox(height: 8),
              if (auth)
                Row(
                  children: [
                    Image.asset(
                      'assets/images/icons/salary.png',
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${job.salary} € / jour',
                      style: TextStyle(
                        color: AppColors.primaryBlack,
                        fontSize: FontSizes.sm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/icons/chat.png',
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      '3 remplacements déjà intéressé',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: FontSizes.sm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 5 / 2,
            child: Image.network(
              'https://cdn.create.vista.com/api/media/small/259507338/stock-photo-illustration-picture-icon',
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          ),
        ),

        /// badge
        const Positioned(
          top: 10,
          right: 10,
          child: CustomBadge(
            text: 'Remplacement',
          ),
        ),

        /// total images
        Positioned(
          bottom: 10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Text(
                  '1',
                  style: TextStyle(
                    color: AppColors.primaryBlack,
                    fontWeight: FontWeight.bold,
                    fontSize: FontSizes.sm,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Remix.camera_fill,
                  color: AppColors.primaryBlack,
                  size: FontSizes.base,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String formatDates(String startDate, String endDate) {
    // Parse the start and end dates
    DateTime start = DateTime.parse(startDate);
    DateTime end = DateTime.parse(endDate);

    // Format the months in French abbreviation
    final months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.'
    ];

    // Format the date range
    String formattedStartDate = '${start.day} ${months[start.month - 1]}';
    String formattedEndDate = '${end.day} ${months[end.month - 1]}';

    return '$formattedStartDate - $formattedEndDate';
  }
}
