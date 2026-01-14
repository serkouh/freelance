import 'package:flutter/material.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/places.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchLocationBox extends StatefulWidget {
  ReservationHandler reservation;

  final Function(String address, double latitude, double longitude) ondepart;
  final Function() onclosed;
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
  final TextEditingController _searchController = TextEditingController();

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
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Container(
                width: MediaQuery.of(context).size.width - 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: GooglePlaceAutoCompleteTextField(
                  textEditingController: _searchController,
                  googleAPIKey: distanceApiKey,
                  inputDecoration: InputStyles.primaryInputDecoration(
                      hintText: translate('Search for a location'),
                      prefixIcon: Icons.search),
                  debounceTime: 800, // Adjust debounce time as needed
                  countries: const ["ma"],
                  isLatLngRequired:
                      true, // if you required coordinates from place detail
                  getPlaceDetailWithLatLng: (Prediction prediction) {
                    print('Address: ${prediction.description}');
                    print('reference: ${prediction.reference}');
                    print('Latitude: ${prediction.lat.toString()}');
                    print('Longitude: ${prediction.lng.toString()}');
                    widget.ondepart(
                        prediction.description.toString(),
                        double.parse(prediction.lat.toString()),
                        double.parse(prediction.lng.toString()));
                    print("placeDetails${prediction.lng}");
                  },

                  itemClick: (Prediction prediction) {
                    /*  print('Address: ${prediction.description}');
                print('Latitude: ${prediction.lat.toString()}');
                print('Longitude: ${prediction.lng.toString()}');
                widget.ondepart(
                    prediction.description.toString(),
                    double.parse(prediction.lat.toString()),
                    double.parse(prediction.lng.toString()));*/
                    _searchController.text = prediction.description ?? "";
                    _searchController.selection = TextSelection.fromPosition(
                        TextPosition(
                            offset: prediction.description?.length ?? 0));
                  },
                  itemBuilder: (context, index, Prediction prediction) {
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.time_to_leave_outlined,
                            size: 28,
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prediction.description ?? "",
                                  style: TextStyle(
                                    fontSize: 16, // Adjust font size as needed
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade900,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  prediction.description ?? "",
                                  style: TextStyle(
                                    fontSize: 14, // Adjust font size as needed
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  seperatedBuilder: const Divider(),
                  isCrossBtnShown: true,
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.onclosed();
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero, backgroundColor: const Color(0xFF0E7255),
                  fixedSize: const Size(40, 50), // Set the button color to green
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        10.0), // Adjust the borderRadius as per your preference
                  ),
                ),
                child: const Icon(
                  Icons.check,
                  size: 25.0, // Adjust the icon size as per your preference
                  color: Colors
                      .white, // Adjust the icon color as per your preference
                ),
              )
            ],
          ),
          const SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                translate('Recommended Locations'),
                style: TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade900,
                ),
              ),
              const SizedBox(height: 10),
              widget.reservation.savedLocations.isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 100,
                        ),
                        const SizedBox(width: double.infinity),
                        Image.asset(
                          'assets/images/icons/Screenshot 2024-04-05 122247-Photoroom.png-Photoroom.png',
                          width: 150,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          translate('Aucun trajet trouvé'),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.reservation.savedLocations.length,
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        return recommendedPlaceCard(
                            widget.reservation.savedLocations[index]);
                      },
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget recommendedPlaceCard(Place place) {
    bool selected = false;
    if (widget.reservation.selectedLocation != null &&
        widget.reservation.selectedLocation!.id == place.id) {
      selected = true;
    }
    return GestureDetector(
      onTap: () {
        widget.reservation.selectedLocation = place;
        widget.ondepart(
          place.address.toString(),
          place.coordinates?['lat'] ?? 0,
          place.coordinates?['long'] ?? 0,
        );
        selected = true;
        setState(() {});
        widget.onclosed();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreenDark : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              Icons.time_to_leave_outlined,
              size: 28,
              color:
                  selected ? Colors.grey.shade100 : AppColors.primaryGreenDark,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.address,
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.grey.shade100
                          : Colors.grey.shade900,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    place.label,
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w400,
                      color: selected
                          ? Colors.grey.shade100
                          : Colors.grey.shade600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
