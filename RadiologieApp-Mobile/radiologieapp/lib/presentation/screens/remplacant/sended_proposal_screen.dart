import 'dart:convert';
import 'dart:io';

import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:http/http.dart' as http;

class SendedProposalScreen extends StatefulWidget {
  SendedProposalScreen(
      {super.key,
      required this.jobApplications,
      required this.reset,
      required this.edit});
  JobApplication jobApplications;
  Function reset;
  bool edit;
  @override
  State<SendedProposalScreen> createState() => _SendedProposalScreenState();
}

class _SendedProposalScreenState extends State<SendedProposalScreen> {
  TextEditingController cont = new TextEditingController();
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
            edit: widget.edit,
            title: 'Détails de la proposition',
            padding: EdgeInsets.zero,
            iconBtnPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return _buildEditProposalModal();
                },
              );
            },
            icon: Remix.edit_2_fill,
          ),
          SizedBox(
            height: Spacing.base,
          ),

          /// doctor response
          Text(
            widget.jobApplications.message,
            style: TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditProposalModal() {
    return ModalSheetWrapper(
      title: 'Modifier la proposition',
      child: Padding(
        padding: EdgeInsets.all(Paddings.base),
        child: Column(
          children: [
            TextField(
              controller: cont,
              decoration: InputStyles.primaryInputDecoration(
                  hintText: 'Détails de la proposition'),
              maxLines: 5,
            ),
            SizedBox(
              height: Spacing.extraLarge,
            ),
            DefaultButton(
              text: 'Enregistrer',
              onPressed: () {
                edit();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> edit() async {
    final body = jsonEncode({"message": cont.text});
    print("${widget.jobApplications.id}");
    try {
      final response = await http.put(
        Uri.parse(
            '$apiurl/Postulation/Postulations/${widget.jobApplications.id}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print(body);
      print(response.statusCode);
      print(response.body);
      if (json.decode(response.body)['status'] == 200) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        GeneralController()
            .sucessNotif("sucess", "vous avez bien changer ", context);
        widget.reset();
      } else {
        GeneralController().ErrorNotif("Error", "Postulation failed", context);
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs 4: $e');
    }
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
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryGray,
                backgroundImage: NetworkImage(
                  widget.jobApplications.job.images.isNotEmpty
                      ? widget.jobApplications.job.images[0]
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
                    widget.jobApplications.job.postedBy,
                    style: TextStyle(
                      fontSize: FontSizes.lg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.jobApplications.job.title,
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
            text: 'Contacter le remplaçee',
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
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.jobApplications.job.salary.toStringAsFixed(1) + ' €',
                  style: TextStyle(
                    fontSize: FontSizes.lg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  GeneralController().formatDates(
                      widget.jobApplications.job.startDate.toString(),
                      widget.jobApplications.job.endDate.toString()),
                  style: TextStyle(
                    fontSize: FontSizes.sm,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (widget.edit)
            OutlinedButtonUI(
              text: 'Supprimer',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(20.0), // Add border radius
                      ),
                      content: const SizedBox(
                          height: 85,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete,
                                      color: AppColors.primaryBlue,
                                      size: 25), // Add delete icon
                                  SizedBox(width: 8),
                                  Text(
                                    "Supprimer le compte",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight:
                                          FontWeight.bold, // Make the text bold
                                      fontSize: 18, // Increase font size
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Text(
                                "Êtes-vous sûr(e) de vouloir supprimer votre condidature ?",
                                style: TextStyle(color: Colors.black),
                              ),
                            ],
                          )),
                      actions: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(); // Close the dialog
                              },
                              child: const Text('Annuler',
                                  style: TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                await DeleteOffer();
                              },
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color.fromARGB(255, 171,
                                    27, 16), // Change text color to white
                              ),
                              child: const Text('Supprimer'),
                            ),
                          ],
                        )
                      ],
                    );
                  },
                );
              },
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

  Future<void> DeleteOffer() async {
    try {
      final response = await http.delete(Uri.parse(
          '$apiurl/Postulation/Postulations/${widget.jobApplications.id}'));

      if (response.statusCode == 200) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        GeneralController()
            .sucessNotif("sucess", "Condidateure bien supprimer", context);
        widget.reset();
      } else {
        print('Failed to load files');
      }
    } catch (e) {
      print('Error initializing files: $e');
    }
  }
}
