import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class ReceivedProposalScreen extends StatefulWidget {
  const ReceivedProposalScreen({super.key});

  @override
  State<ReceivedProposalScreen> createState() => _ReceivedProposalScreenState();
}

class _ReceivedProposalScreenState extends State<ReceivedProposalScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.symmetric(
                  vertical: Paddings.base,
                ),
                child: Column(
                  children: [
                    _buildProposalSenderInfo(),
                    Divider(
                      color: AppColors.primaryGray,
                      height: Spacing.doubleExtraLarge,
                    ),
                    _buildProposalDetails(),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildProposalDetails() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Détails de la proposition',
            padding: EdgeInsets.zero,
          ),
          SizedBox(
            height: Spacing.base,
          ),

          /// doctor response
          const Text(
            'Bonjour, je vous propose un suivi de 7 jours pour votre maladie cardiaque. Je vous propose un suivi de 7 jours pour votre maladie cardiaque. Je vous propose un suivi de 7 jours pour votre maladie cardiaque.',
            style: TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProposalSenderInfo() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryGray,
                    backgroundImage: NetworkImage(
                      'https://img.freepik.com/free-photo/doctor-offering-medical-teleconsultation_23-2149329007.jpg',
                    ),
                  ),

                  /// review rating
                  Positioned(
                    bottom: -5,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryWhite,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Remix.star_fill,
                            size: FontSizes.xxs,
                            color: Colors.amber,
                          ),
                          Text(
                            '4.5',
                            style: TextStyle(
                              fontSize: FontSizes.xxs,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: Spacing.xsmall,
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. François',
                    style: TextStyle(
                      fontSize: FontSizes.lg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Spécialiste en cardiologie',
                    style: TextStyle(
                      fontSize: FontSizes.base,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: Spacing.large,
          ),
          OutlinedButtonUI(
            text: 'Contacter le médecin',
            padding:
                EdgeInsets.symmetric(vertical: 12, horizontal: Paddings.base),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryWhite,
        border: Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Paddings.base,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              children: [
                Text(
                  '~ 7515.0 €',
                  style: TextStyle(
                    fontSize: FontSizes.lg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'lun 15 nov. - dim 21 nov.',
                  style: TextStyle(
                    fontSize: FontSizes.sm,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // btn
          DefaultButton(
            color: AppColors.primaryBlue,
            text: 'Accepter',
            onPressed: () {},
            width: 185,
          ),
        ],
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
    );
  }
}
