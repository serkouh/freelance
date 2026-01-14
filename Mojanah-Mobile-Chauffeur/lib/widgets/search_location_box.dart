import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/widgets/Clietns.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchLocationBox extends StatefulWidget {
  final Function(String address, double latitude, double longitude) ondepart;
  final Function() onclosed;
  ReservationHandler reservation;

  SearchLocationBox({
    Key? key,
    required this.ondepart,
    required this.onclosed,
    required this.reservation,
  }) : super(key: key);

  @override
  _SearchLocationBoxState createState() => _SearchLocationBoxState();
}

class _SearchLocationBoxState extends State<SearchLocationBox> {
  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    print(widget.reservation.instant);
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          //   const SizedBox(height: 16),
          // this is the recent searches
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                translate('Liste des clients'),
                style: TextStyle(
                  fontSize: FontSizes.x2Large,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade900,
                ),
              ),
              const SizedBox(height: 16),
              // this is the recent searches list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.reservation.AllClient.length,
                separatorBuilder: (BuildContext context, int index) {
                  return const SizedBox(height: 10);
                },
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (widget.reservation.SelectedClient?.id !=
                            widget.reservation.AllClient[index].id) {
                          widget.reservation.SelectedClient =
                              widget.reservation.AllClient[index];
                          widget.onclosed();
                        } else {
                          widget.reservation.SelectedClient = null;
                        }
                      });
                    },
                    child: recommendedPlaceCard(
                      widget.reservation.AllClient[index],
                      isSelected: widget.reservation.AllClient[index].id ==
                          (widget.reservation.SelectedClient?.id ?? ''),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget recommendedPlaceCard(Trip T, {bool isSelected = false}) {
    return RecommendedPlaceCard(trip: T, isSelected: isSelected);
  }
}
