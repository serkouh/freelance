import 'dart:convert';

import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/proposal_card.dart';
import 'package:flutter/material.dart';
import 'package:toggle_switch/toggle_switch.dart';
import 'package:http/http.dart' as http;

enum ProposalType { venir, consultes, passes }

class RemplacantProposalsScreen extends StatefulWidget {
  const RemplacantProposalsScreen({super.key});

  @override
  State<RemplacantProposalsScreen> createState() =>
      _RemplacantProposalsScreenState();
}

class _RemplacantProposalsScreenState extends State<RemplacantProposalsScreen> {
  ProposalType _proposalType = ProposalType.consultes;
  List<JobApplication> _jobApplications = [];
  List<JobApplication> FilteredJobs = [];
  Future<void> fetchJobs() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Postulation/Postulations'));

      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          _jobApplications =
              jobsData.map((job) => JobApplication.fromJson(job)).toList();
        });
        filterjobs();
        print('Jobs postulations fetched: ${_jobApplications.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs 3: $e');
    }
  }

  filterjobs() {
    if (_proposalType == ProposalType.venir) {
      FilteredJobs = _jobApplications
          .where((element) => element.status == "Publier")
          .toList();
    }
    if (_proposalType == ProposalType.consultes) {
      FilteredJobs = _jobApplications
          .where((element) => element.status == "Accepter")
          .toList();
    }
    if (_proposalType == ProposalType.passes) {
      FilteredJobs = _jobApplications
          .where((element) => element.status == "Fermer")
          .toList();
    }
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchJobs();
  }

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
    if (FilteredJobs.length > 0) {
      return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        itemCount: FilteredJobs.length,
        itemBuilder: (context, index) {
          return Column(
            children: [
              RempProposalCard(
                jobApplications: FilteredJobs[index],
                reset: fetchJobs,
                edit: _proposalType == ProposalType.consultes,
              ),
              SizedBox(height: Spacing.base),
            ],
          );
        },
      );
    } else {
      return buildUnavailableContent(
          "Aucune candidature n'est actuellement disponible.");
    }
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
          labels: const ['À venir', 'Consultes', 'Passes'],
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
              color: _proposalType == ProposalType.consultes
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
                  filterjobs();
                  break;
                case 1:
                  _proposalType = ProposalType.consultes;
                  filterjobs();
                  break;
                case 2:
                  _proposalType = ProposalType.passes;
                  filterjobs();
                  break;
              }
            });
          },
        ),
      ),
    );
  }
}
