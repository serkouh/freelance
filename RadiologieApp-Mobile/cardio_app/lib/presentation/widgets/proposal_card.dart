import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/cabinet/received_proposal_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/sended_proposal_screen.dart';
import 'package:radiologieapp/presentation/widgets/custom_badge.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

class RempProposalCard extends StatelessWidget {
  RempProposalCard(
      {super.key,
      required this.jobApplications,
      required this.reset,
      required this.edit});
  Function reset;
  bool edit;

  JobApplication jobApplications;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => SendedProposalScreen(
                  jobApplications: jobApplications, reset: reset, edit: edit)),
        );
        //  context.pushNamed('sended_proposal', pathParameters: {'id': '1'});
      },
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
            SizedBox(
              height: Spacing.xxsmall,
            ),
            _cardBottomFooter(),
          ],
        ),
      ),
    );
  }

  Widget _cardBottomFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Remix.chat_history_line,
              size: FontSizes.xs,
              color: Colors.black54,
            ),
            SizedBox(
              width: 5,
            ),
            Text(
              "Il y a " +
                  GeneralController()
                      .calculateDateDifference(
                          jobApplications.appliedDate.toString())
                      .toString() +
                  ' jours',
              style: TextStyle(
                fontSize: FontSizes.xs,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        /*Text(
          ' 1 jour • 2 demi-journées',
          style: TextStyle(
            fontSize: FontSizes.xs,
            color: Colors.black54,
          ),
        ),*/
      ],
    );
  }

  Widget _cardFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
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
              'Cabinet ' + jobApplications.job.postedBy,
              style: TextStyle(
                fontSize: FontSizes.base,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const CustomBadge(
          text: 'À Consulter',
          icon: Remix.checkbox_circle_fill,
          iconSize: FontSizes.base,
        ),
      ],
    );
  }

  Widget _cardBody() {
    return Row(
      children: [
        Text(
          GeneralController().formatDates(
              jobApplications.job.startDate.toString(),
              jobApplications.job.endDate.toString()),
          style: TextStyle(
            fontSize: FontSizes.base,
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryGray,
              backgroundImage: NetworkImage(
                jobApplications.job.images.isNotEmpty
                    ? jobApplications.job.images[0]
                    : 'https://lh3.googleusercontent.com/p/AF1QipNtIUX2xqbGheRBYoGEgFqdDiICveGDNAaCM8y8=s680-w680-h510',
              ),
            ),
            SizedBox(
              width: Spacing.xsmall,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jobApplications.jobTitle,
                  style: TextStyle(
                    fontSize: FontSizes.lg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  jobApplications.job.modalite,
                  style: TextStyle(
                    fontSize: FontSizes.base,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class CabinetProposalCard extends StatelessWidget {
  const CabinetProposalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ReceivedProposalScreen()),
        );
        //  context.pushNamed('received_proposal', pathParameters: {'id': '1'});
      },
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
            SizedBox(
              height: Spacing.xxsmall,
            ),
            _cardBottomFooter(),
          ],
        ),
      ),
    );
  }

  Widget _cardBottomFooter() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Remix.chat_history_line,
              size: FontSizes.xs,
              color: Colors.black54,
            ),
            SizedBox(
              width: 5,
            ),
            Text(
              'Il y a 2 jours',
              style: TextStyle(
                fontSize: FontSizes.xs,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        Text(
          ' 1 jour • 2 demi-journées',
          style: TextStyle(
            fontSize: FontSizes.xs,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _cardFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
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
              'Cabinet Dr. Dupont',
              style: TextStyle(
                fontSize: FontSizes.base,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const CustomBadge(
          text: 'En cours',
          icon: Remix.money_euro_circle_fill,
          iconSize: FontSizes.base,
          color: AppColors.primaryBlue,
        ),
      ],
    );
  }

  Widget _cardBody() {
    return const Row(
      children: [
        Text(
          'du Lun 12 Avr au Ven 16 Avr',
          style: TextStyle(
            fontSize: FontSizes.base,
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _cardHeader() {
    return Row(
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
    );
  }
}
