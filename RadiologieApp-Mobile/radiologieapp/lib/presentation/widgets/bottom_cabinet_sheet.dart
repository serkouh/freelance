import 'dart:convert';

import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/core/constants/sheet_sizes.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_filter_screen.dart';
import 'package:radiologieapp/presentation/widgets/cabinet_offer_card.dart';
import 'package:radiologieapp/presentation/widgets/dot_divider.dart';
import 'package:radiologieapp/presentation/widgets/drag_handle.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sticky_headers/sticky_headers/widget.dart';
import 'package:http/http.dart' as http;

class BottomCabinetSheet extends StatefulWidget {
  BottomCabinetSheet({super.key});

  @override
  State<BottomCabinetSheet> createState() => _BottomCabinetSheetState();
}

class _BottomCabinetSheetState extends State<BottomCabinetSheet> {
  late final DraggableScrollableController sheetController;
  List<Job> jobs = [];

  Future<void> fetchJobs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userid = prefs.getString(
          'user_id',
        ) ??
        '';
    try {
      http.Response? response;
      if (userid == '') {
        response = await http.get(Uri.parse('$apiurl/Offre/Jobs'));
      } else {
        response = await http.get(Uri.parse('$apiurl/Offre/Jobs/$userid'));
      }

      print(response.body);
      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          jobs = jobsData.map((job) => Job.fromJson(job)).toList();
        });
        print('Jobs fetched: ${jobs.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs 5: $e');
    }
  }

  bool auth = false;
  @override
  void initState() {
    sheetController = DraggableScrollableController();
    fetchJobs();
    isauth();
    super.initState();
  }

  @override
  void dispose() {
    sheetController.dispose();
    super.dispose();
  }

  isauth() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String localId = prefs.getString('token') ?? '';
    if (localId.length > 5) {
      auth = true;
    } else {
      auth = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: sheetController,
      key: const ValueKey(1),
      initialChildSize: INITIAL_HEIGHT,
      maxChildSize: MAX_HEIGHT,
      minChildSize: MIN_HEIGHT,
      snapSizes: SNAP_SIZES,
      snap: true,
      snapAnimationDuration: const Duration(milliseconds: 200),
      builder: (context, scrollController) {
        return Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColors.primaryWhite,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlack.withOpacity(0.05),
                blurRadius: 5,
                spreadRadius: 5,
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StickyHeader(
                  header: Container(
                    color: AppColors.primaryWhite,
                    child: Column(
                      children: [
                        const DragHandle(),
                        _searchBar(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                  content: _cabinetOffersList(),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _cabinetOffersList() {
    if (jobs.length > 0) {
      return Padding(
          padding: EdgeInsets.all(Paddings.base),
          child: Column(
            children: jobs
                .map((Job j) => Column(
                      children: [
                        CabinetOfferCard(
                          job: j,
                          auth: auth,
                        ),
                        SizedBox(height: 28),
                      ],
                    ))
                .toList(),
          ));
    } else {
      return Center(
        child: buildUnavailableContent("Aucune offre n'est disponible."),
      );
    }
  }

  Widget _searchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      width: double.infinity,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => RemplacantFilterScreen(
                      someFunction: (value) {
                        Clean(value);
                      },
                    )),
          );
          //  context.pushNamed('filter_offers');
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Paddings.base,
            vertical: Paddings.base,
          ),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.primaryGray,
              width: 1,
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Remix.search_line,
                color: AppColors.primaryBlack,
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rechercher un remplacement',
                    style: TextStyle(
                      color: AppColors.primaryBlack,
                      fontSize: FontSizes.base,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '3 prochains mois',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: FontSizes.sm,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      DotDivider(
                        color: Colors.black45,
                      ),
                      Text(
                        '200 € > / jour',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: FontSizes.sm,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Clean(List<Job> filtredjob) {
    setState(() {
      jobs = filtredjob;
    });
  }
}
