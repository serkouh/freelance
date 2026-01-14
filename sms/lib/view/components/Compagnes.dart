import 'package:sms/core/model/Contact.dart';
import 'package:sms/core/model/compaings_model.dart';
import 'package:sms/core/repo/repo.dart';
import 'package:sms/view/components/compagne_details.dart';
import 'package:sms/view/page/Create_Campagne.dart';
import 'package:sms/view/utils/utils.dart';
import 'package:flutter/material.dart';

import '../constant/const_list.dart';

class Compagnes extends StatefulWidget {
  const Compagnes({Key? key}) : super(key: key);

  @override
  _CompagnesState createState() => _CompagnesState();
}

class _CompagnesState extends State<Compagnes> {
  List<Campaign> demoCompagnes = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getcomapgnes();
    processAndSendPendingMessages(context);
  }

  getcomapgnes() async {
    List<Campaign> demo = await DatabaseHelper.fetchCampaigns();
    setState(() {
      demoCompagnes = demo;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    const storiesStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 20);

    return SafeArea(
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: appBar(padding),
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: size.width,
            height: size.height * .8,
            decoration: ViewUtils.bodyDecoration(),
            child: Padding(
              padding: const EdgeInsets.only(left: 15, top: 15),
              child: /* BlocBuilder<AppCubit, AppState>(
                builder: (context, state) {
                  if (state.isInProgress) {
                    return const SpinKitDualRing(color: red);
                  }
                  if (state.isSuccess) {
                    return */
                  SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _createCompagneButton(context),
                    SizedBox(
                      height: 16,
                    ),
                    const Text('Compagnes', style: storiesStyle),
                    Compagnes(),
                  ],
                ),
                //);
                /* }
                  return const SizedBox.shrink();
                },*/
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar appBar(EdgeInsets padding) {
    return AppBar(
      backgroundColor: backgroundColor,
      flexibleSpace: Padding(
        padding: EdgeInsets.only(top: padding.top / 4, left: 7),
        child: _manageCompagnesHeader(),
      ),
      toolbarHeight: 80,
      elevation: 0,
    );
  }

  Widget Compagnes() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      itemCount: demoCompagnes.length,
      scrollDirection: Axis.vertical,
      itemBuilder: (context, i) {
        final compagne = demoCompagnes[i];

        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
            child: GestureDetector(
              onTap: () {
                // Navigate to Campaign Details page when clicked
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CampaignDetailsPage(
                      campaignId: compagne.id,
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  _circularPercentageAvatar(compagne.totalMessages,
                      compagne.sentMessages), // Custom avatar
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(compagne.title, // Display Compagne Name
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('${compagne.totalMessages} Contacts Selected',
                            style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  Text('${compagne.createdAt}',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ));
      },
    );
  }

// Custom Avatar with percentage
  Widget _circularPercentageAvatar(
      int selectedContactsCount, int sentmessagescount) {
    double greenPercentage = (sentmessagescount / selectedContactsCount) *
        100; // Just an example calculation

    return Container(
      width: 50,
      height: 50,
      child: Stack(
        children: [
          // Circular Progress Indicator
          Center(
            child: CircularProgressIndicator(
              value: greenPercentage / 100,
              strokeWidth: 5,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(backgroundColor),
            ),
          ),
          // Percentage Text in the Center
          Center(
            child: Text(
              '${greenPercentage.toStringAsFixed(0)}%',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _createCompagneButton(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
        height: 40, // Fixed height of 40
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => CreateCompagnePage(
                        onCompagneCreated: getcomapgnes,
                      )),
            );
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Create Compagne',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor, // Customize color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  /* Widget onlineStatus(AppState state, int i) {
    final user = state.data![i];
    return Container(
      height: 45,
      width: 45,
      decoration: ViewUtils.profileDecoration(user.userImage),
      child: i % 2 == 0
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    height: 12,
                    width: 12,
                    decoration: ViewUtils.onlineStatus(),
                  ),
                )
              ],
            )
          : null,
    );
  }*/

  Widget _manageCompagnesHeader() {
    return Align(
      alignment: Alignment.center,
      child: const Text(
        'Manage Compagnes',
        style: TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
