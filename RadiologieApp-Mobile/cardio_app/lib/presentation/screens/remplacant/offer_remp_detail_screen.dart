import 'dart:convert';

import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_proposals_screen.dart';
import 'package:radiologieapp/presentation/widgets/dot_divider.dart';
import 'package:radiologieapp/presentation/widgets/simple_cols.dart';
import 'package:radiologieapp/presentation/widgets/simple_map_location.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:remixicon/remixicon.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// list images
const List<String> images = [
  'https://lh3.googleusercontent.com/p/AF1QipMUG5Q-lPVPIv10R7R0Qq3ed0_PK41q5W6S8gs=s680-w680-h510',
];

class OfferRempDetailScreen extends StatefulWidget {
  const OfferRempDetailScreen(
      {super.key, required this.job, required this.auth});
  final Job job;
  final bool auth;
  @override
  State<OfferRempDetailScreen> createState() => _OfferRempDetailScreenState();
}

class _OfferRempDetailScreenState extends State<OfferRempDetailScreen> {
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _coverSlider(),
                  _offerDetails(),
                  _description(),
                  _logicielDetails(),
                  _horaires(),
                ],
              ),
            ),
          ),
          _bottomActions(),
        ],
      ),
    );
  }

  Widget _horaires() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Horaires',
            style: TextStyle(
              fontSize: FontSizes.xl,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Column(
            children: [
              SimpleCols(
                items: [
                  'Lundi',
                  '08:00 - 12:00 / 14:00 - 18:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Mardi',
                  '08:00 - 12:00 / 14:00 - 18:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Mercredi',
                  '08:00 - 12:00 / 14:00 - 18:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Jeudi',
                  '08:00 - 12:00 / 14:00 - 18:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Vendredi',
                  '08:00 - 12:00 / 14:00 - 18:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Samedi',
                  '08:00 - 12:00',
                ],
              ),
              SimpleCols(
                items: [
                  'Dimanche',
                  'Fermé',
                ],
              ),
            ],
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _logicielDetails() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Plan",
            style: TextStyle(
              fontSize: FontSizes.xl,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            GeneralController().formatDates(
                widget.job.startDate.toString(), widget.job.endDate.toString()),
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
          SizedBox(height: 16),
          Divider(
            color: AppColors.primaryGray,
            height: 1,
          ),
        ],
      ),
    );
  }

  Widget _description() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: TextStyle(
              fontSize: FontSizes.xl,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            widget.job.description,
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
          SizedBox(height: 16),
          Divider(
            color: AppColors.primaryGray,
            height: 1,
          ),
        ],
      ),
    );
  }

  Widget _offerDetails() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.job.title,
            style: TextStyle(
              fontSize: FontSizes.xl2,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          SizedBox(height: 4),

          /// doctor
          Row(
            children: [
              Text(
                widget.job.modalite,
                style: TextStyle(
                  fontSize: FontSizes.sm,
                  color: Colors.black54,
                  height: 1.2,
                ),
              ),
              DotDivider(
                color: Colors.black45,
              ),
              Text(
                widget.job.postedBy,
                style: TextStyle(
                  fontSize: FontSizes.sm,
                  color: Colors.black54,
                  height: 1.2,
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Remix.checkbox_circle_fill,
                color: AppColors.primaryGreen,
                size: FontSizes.lg,
              ),
            ],
          ),
          if (widget.auth) SizedBox(height: 16),

          if (widget.auth)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.job.salary.toStringAsFixed(1) + ' €',
                        style: TextStyle(
                          fontSize: FontSizes.xl3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Rétrocession par jour',
                        style: TextStyle(
                          fontSize: FontSizes.sm,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [],
                  ),
                )
              ],
            ),
          SizedBox(height: 16),

          Divider(
            color: AppColors.primaryGray,
            height: 1,
          ),
        ],
      ),
    );
  }

  Widget _coverSlider() {
    return Stack(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 180,
            viewportFraction: 1,
            enableInfiniteScroll: true,
            autoPlay: false,
            onPageChanged: (index, reason) {
              setState(() {
                _selectedImageIndex = index;
              });
            },
          ),
          items: [
            /*  ...images.map((imageUrl) {
              return _slideImage(imageUrl: imageUrl);
            }).toList(),*/
            SimpleMapLocation(
              location: LatLng(
                widget.job.lontitude,
                widget.job.latitude,
              ),
            ),
          ],
        ),
        // Pagination dots
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...[...images, 1].asMap().entries.map((entry) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _selectedImageIndex == entry.key
                          ? Colors.green
                          : Colors.grey.shade400,
                      shape: BoxShape.circle,
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _slideImage({required String imageUrl}) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
    );
  }

  Widget _bottomActions() {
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
                if (widget.auth)
                  Text(
                    widget.job.salary.toStringAsFixed(1) + ' €',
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
            text: 'Me postuler',
            onPressed: () {
              if (widget.auth) {
                showModalBottomSheet(
                  context: context,
                  builder: (context) {
                    return _buildConfirmationModal();
                  },
                );
              } else {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      elevation: 10.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                        side: BorderSide(
                          color: AppColors.primaryBlue, // Add border color here
                        ),
                      ),
                      title: Text(
                        "Vous n'êtes pas connecté!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.primaryBlue),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);

                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LobbyScreen(),
                                    ),
                                    (Route<dynamic> route) => false,
                                  );
                                },
                                icon: Icon(Icons.login), // Add the login icon
                                label: Text("Connexion"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
            },
            width: 185,
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationModal() {
    return ModalSheetWrapper(
      title: 'Confirmation',
      child: Padding(
        padding: EdgeInsets.all(Paddings.base),
        child: Column(
          children: [
            TextField(
              decoration: InputStyles.primaryInputDecoration(
                  hintText: 'Votre message ici (optionnel)'),
              maxLines: 5,
            ),
            SizedBox(
              height: Spacing.extraLarge,
            ),
            DefaultButton(
              text: 'Envoyer ma candidature',
              onPressed: () {
                apply();
                /* Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RemplacantProposalsScreen(),
                  ),
                );*/
                // context.goNamed('proposition');
              },
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar() {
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

  Future<void> apply() async {
    Navigator.of(context).pop();

    final prefs = await SharedPreferences.getInstance();
    String userid = prefs.getString(
          'user_id',
        ) ??
        '';

    final body = jsonEncode({
      "offreId": widget.job.id,
      "userId": int.parse(userid),
      "AppliedDate": DateTime.now().toString().substring(0, 10),
      "Message": "SUCCED"
    });
    try {
      final response = await http.post(
        Uri.parse('$apiurl/Postulation/Postulations'),
        //  headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print(body);
      print(response.statusCode);
      print(response.body);
      if (json.decode(response.body)['status'] == 200) {
        GeneralController()
            .sucessNotif("sucess", "vous avez bien postuler ", context);
        Navigator.of(context).pop();
      } else {
        GeneralController().ErrorNotif("Error", "Postulation failed", context);
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs: $e');
    }
  }
}

class SimpleMapLocation extends StatelessWidget {
  final LatLng location;

  const SimpleMapLocation({Key? key, required this.location}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: location,
          zoom: 14,
        ),
        markers: {
          Marker(
            markerId: MarkerId('locationMarker'),
            position: location,
          ),
        },
      ),
    );
  }
}
