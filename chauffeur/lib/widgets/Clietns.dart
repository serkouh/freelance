import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecommendedPlaceCard extends StatefulWidget {
  final Trip trip;
  final bool isSelected;

  const RecommendedPlaceCard({
    Key? key,
    required this.trip,
    required this.isSelected,
  }) : super(key: key);

  @override
  _RecommendedPlaceCardState createState() => _RecommendedPlaceCardState();
}

class _RecommendedPlaceCardState extends State<RecommendedPlaceCard> {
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isSelected
            ? widget.trip.status == "en future"
                ? const Color.fromARGB(255, 224, 135, 0)
                : AppColors.primaryGreenDark
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.isSelected
              ? widget.trip.status == "en future"
                  ? const Color.fromARGB(255, 224, 135, 0)
                  : AppColors.primaryGreenDark
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.trip.status == "en future")
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${translate("Course future le :")} ${widget.trip.departDate.substring(0, 10)}',
                        style: TextStyle(
                          color: widget.isSelected
                              ? Colors.white
                              : const Color.fromARGB(255, 224, 135, 0),
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        " ${widget.trip.price} Dh",
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w600,
                          color: widget.isSelected
                              ? Colors.white
                              : Colors.grey.shade900,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                if (widget.trip.status == "en future")
                  const SizedBox(height: 10),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${translate("Durée du trajet :")} ${widget.trip.duration} min",
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w600,
                          color: widget.isSelected
                              ? Colors.white
                              : Colors.grey.shade900,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        " ${widget.trip.price} Dh",
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w600,
                          color: widget.isSelected
                              ? Colors.white
                              : Colors.grey.shade900,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ]),
                const SizedBox(height: 5),
                Text(
                  translate("Depart : ") + widget.trip.departPlace,
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.w400,
                    color:
                        widget.isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  "${translate("Arrive :")} ${widget.trip.arrivalPlace}",
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.w400,
                    color:
                        widget.isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${translate("Telephone :")} ${widget.trip.phone}",
                      style: TextStyle(
                        fontSize: FontSizes.medium,
                        fontWeight: FontWeight.w400,
                        color: widget.isSelected
                            ? Colors.white
                            : Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor:
                                    widget.trip.status == "en future"
                                        ? const Color.fromARGB(255, 224, 135, 0)
                                        : AppColors.primaryGreenDark,
                                content: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Center(
                                      child: Text(
                                        translate('Client information'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    if (widget.trip.reduction != 'null')
                                      _buildRow2(
                                          Icons.payment,
                                          translate(
                                              "Prix payé par le client: "),
                                          "${widget.trip.reduction} Dh"),
                                    _buildRow2(
                                        Icons.home,
                                        translate('Depart :'),
                                        widget.trip.departPlace),
                                    _buildRow2(
                                        Icons.location_on,
                                        translate('Arriver :'),
                                        widget.trip.arrivalPlace),
                                    _buildRow2(
                                        Icons.directions_car,
                                        translate('Distance:'),
                                        '${(double.parse(widget.trip.distance.toString()) / 1000).toStringAsFixed(1)} km'),
                                    _buildRow2(
                                        Icons.access_time,
                                        translate('Duration:'),
                                        '${widget.trip.duration} ${translate('minutes')}'),
                                    _buildRow2(
                                        Icons.people,
                                        translate('Nombre de personnes:'),
                                        '${widget.trip.NuberPeople} '),
                                    _buildRow2(
                                        Icons.attach_money,
                                        translate('Prix original:'),
                                        '${widget.trip.price} Dh'),
                                    _buildRow2(
                                        Icons.payment,
                                        translate('Mode de paiement:'),
                                        widget.trip.payment),

                                    /* Text(
                        " ${widget.trip.price} Dh",
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w600,
                          color: widget.isSelected
                              ? Colors.white
                              : Colors.grey.shade900,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),  _buildRow2(
                                        Icons.person,
                                        translate('Status:'),
                                        widget.trip.status),
                                      _buildRow2(
                                        Icons.people, 'User ID:', trip.userId),*/
                                    const SizedBox(height: 15),
                                    Center(
                                      child: Container(
                                        height: 35,
                                        width: 100,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          color: Colors.white,
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.close,
                                                color:
                                                    AppColors.primaryGreenDark,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                translate('Close'),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors
                                                      .primaryGreenDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              );
                            },
                          );
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.info,
                              size: 28,
                              color: widget.isSelected
                                  ? Colors.white
                                  : widget.trip.status == "en future"
                                      ? const Color.fromARGB(255, 224, 135, 0)
                                      : AppColors.primaryGreenDark,
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(
                              translate("Voir detail"),
                              style: TextStyle(
                                fontSize: FontSizes.medium,
                                fontWeight: FontWeight.bold,
                                color: widget.isSelected
                                    ? Colors.white
                                    : widget.trip.status == "en future"
                                        ? const Color.fromARGB(255, 224, 135, 0)
                                        : AppColors.primaryGreenDark,
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _buildRow(IconData iconData, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            iconData,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '$label $value ',
              style: const TextStyle(color: Colors.white),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow2(IconData iconData, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        height: 70,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  iconData,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            const Spacer(),
            Container(
              height: 1, // Define the height of the divider
              color: Colors.white, // Define the color of the divider
            ),
          ],
        ),
      ),
    );
  }
}
