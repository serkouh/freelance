import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/proposal_card.dart';
import 'package:flutter/material.dart';
import 'package:toggle_switch/toggle_switch.dart';

enum ProposalType { venir, encours, passes }

class CabinetPropositionsScreen extends StatefulWidget {
  const CabinetPropositionsScreen({super.key});

  @override
  State<CabinetPropositionsScreen> createState() =>
      _CabinetPropositionsScreenState();
}

class _CabinetPropositionsScreenState extends State<CabinetPropositionsScreen> {
  ProposalType _proposalType = ProposalType.encours;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _typeSwitcherFilter(),
          Expanded(
            child: _proposalList(),
          ),
        ],
      ),
    );
  }

  Widget _proposalList() {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      itemCount: 10,
      itemBuilder: (context, index) {
        return Column(
          children: [
            const CabinetProposalCard(),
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
          initialLabelIndex: _proposalType.index,
          totalSwitches: 3,
          labels: const ['À venir', 'En cours', 'Passes'],
          customTextStyles: [
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _proposalType == ProposalType.venir
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _proposalType == ProposalType.encours
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
            TextStyle(
              fontSize: FontSizes.sm,
              fontWeight: FontWeight.w600,
              color: _proposalType == ProposalType.passes
                  ? AppColors.primaryBlack
                  : Colors.black38,
            ),
          ],
          radiusStyle: true,
          onToggle: (index) {
            setState(() {
              switch (index) {
                case 0:
                  _proposalType = ProposalType.venir;
                  break;
                case 1:
                  _proposalType = ProposalType.encours;
                  break;
                case 2:
                  _proposalType = ProposalType.passes;
                  break;
              }
            });
          },
        ),
      ),
    );
  }
}
