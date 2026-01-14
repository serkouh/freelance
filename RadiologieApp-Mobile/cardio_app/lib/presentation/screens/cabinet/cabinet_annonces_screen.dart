import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/cabinet/add_anounce_screen.dart';
import 'package:radiologieapp/presentation/widgets/annonce_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:toggle_switch/toggle_switch.dart';

enum ProposalType { occasionnelles, recurrentes, expirees }

class CabinetAnnoncesScreen extends StatefulWidget {
  const CabinetAnnoncesScreen({super.key});

  @override
  State<CabinetAnnoncesScreen> createState() => _CabinetAnnoncesScreenState();
}

class _CabinetAnnoncesScreenState extends State<CabinetAnnoncesScreen> {
  ProposalType _annonceType = ProposalType.occasionnelles;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _typeSwitcherFilter(),
                Expanded(
                  child: _annonceList(),
                ),
              ],
            ),

            /// add floating action button
            Positioned(
              bottom: Spacing.large,
              right: Spacing.large,
              child: FloatingActionButton(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddAnounceScreen()),
                  );
                  //  context.pushNamed('add_anounce');
                },
                backgroundColor: AppColors.primaryBlue,
                child: const Icon(
                  Remix.add_line,
                  color: AppColors.primaryWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _annonceList() {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      itemCount: 10,
      itemBuilder: (context, index) {
        return Column(
          children: [
            const AnnonceCard(),
            SizedBox(height: Spacing.base),
          ],
        );
      },
    );
  }

  Widget _typeSwitcherFilter() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Spacing.base,
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 231, 231, 231),
          borderRadius: BorderRadius.circular(999),
        ),
        child: ToggleSwitch(
          minWidth: double.infinity,
          cornerRadius: 20.0,
          activeBgColors: const [
            [AppColors.primaryWhite],
            [AppColors.primaryWhite],
            [AppColors.primaryWhite],
          ],
          activeFgColor: Colors.white,
          inactiveBgColor: const Color.fromARGB(255, 231, 231, 231),
          inactiveFgColor: Colors.white,
          initialLabelIndex: _annonceType.index,
          totalSwitches: 3,
          labels: const ['Occasionnelles', 'Récurente', 'Expirées'],
          customTextStyles: [
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _annonceType == ProposalType.occasionnelles
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _annonceType == ProposalType.recurrentes
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _annonceType == ProposalType.expirees
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
          ],
          radiusStyle: true,
          onToggle: (index) {
            setState(() {
              switch (index) {
                case 0:
                  _annonceType = ProposalType.occasionnelles;
                  break;
                case 1:
                  _annonceType = ProposalType.recurrentes;
                  break;
                case 2:
                  _annonceType = ProposalType.expirees;
                  break;
              }
            });
          },
        ),
      ),
    );
  }
}
