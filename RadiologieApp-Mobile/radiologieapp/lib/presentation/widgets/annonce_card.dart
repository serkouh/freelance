import 'dart:convert';

import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/cabinet/annonce_details_screen.dart';
import 'package:radiologieapp/presentation/screens/register_screen.dart';
import 'package:radiologieapp/presentation/widgets/custom_badge.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:remixicon/remixicon.dart';

//  context.pushNamed('edit_anounce', pathParameters: {'id': '1'});
class AnnonceCard extends StatefulWidget {
  const AnnonceCard({super.key});

  @override
  State<AnnonceCard> createState() => _AnnonceCardState();
}

class _AnnonceCardState extends State<AnnonceCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      decoration: BoxDecoration(
        color: AppColors.primaryWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primaryBlack.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          _cardHeader(),
          SizedBox(height: Spacing.base),
          _cardBody(),
        ],
      ),
    );
  }

  Widget _cardBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/icons/schedule.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    '1 janv. - 29 juil.',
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
                    'assets/images/icons/salary.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    '~ 282 € / jour',
                    style: TextStyle(
                      color: AppColors.primaryBlack,
                      fontSize: FontSizes.sm,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const CustomBadge(
          text: 'En ligne',
          color: AppColors.primaryBlue,
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return Row(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // title
            Text(
              "offre de remplacement",
              style: TextStyle(
                fontSize: FontSizes.lg,
                fontWeight: FontWeight.bold,
              ),
            ),
            // subtitle
            Text(
              "Non urgent • Occasionnelles",
              style: TextStyle(
                fontSize: FontSizes.sm,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        const Spacer(),
        // edit icon
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AnnonceDetailsScreen()),
            );
            //   context.pushNamed('edit_anounce', pathParameters: {'id': '1'});
          },
          child: const Icon(
            Remix.edit_2_line,
            color: AppColors.primaryBlack,
          ),
        ),
      ],
    );
  }
}
