import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';

class EtablissementCard extends StatelessWidget {
  const EtablissementCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      padding: EdgeInsets.all(Paddings.base),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.black12,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _cardHeader(),
          const SizedBox(height: 12),
          _cardBody(),
        ],
      ),
    );
  }

  Widget _cardBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // cabinet name
        const Text(
          'Etablissement de radiologie',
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
            const Text(
              'Saint-Denis, de la Réunion (97400)',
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
            const Text(
              'Overt lun, mar, mer, jeu, ven, sam',
              style: TextStyle(
                color: AppColors.primaryBlack,
                fontSize: FontSizes.sm,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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
              'https://nearcasashore.com/images/casanearshore/radiologie-sidi-maarouf-casanearshore.jpg',
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
            ),
          ),
        ),
      ],
    );
  }
}
