import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/screens/Trips.dart';

class RecommendedPlaceCard extends StatelessWidget {
  final Trip trip;
  final bool isSelected;

  const RecommendedPlaceCard({
    required this.trip,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected
            ? trip.status == "en future"
                ? Color.fromARGB(255, 224, 135, 0)
                : AppColors.primaryGreenDark
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected
              ? trip.status == "en future"
                  ? Color.fromARGB(255, 224, 135, 0)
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
                if (trip.status == "en future")
                  Row(
                    children: [
                      Text(
                        'Course future le : ${trip.departDate.substring(0, 10)}',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Color.fromARGB(255, 224, 135, 0),
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                if (trip.status == "en future") const SizedBox(height: 10),
                Text(
                  "Durée du trajet : ${trip.duration} min",
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.grey.shade900,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  "Depart : " + trip.departPlace,
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.w400,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  "Arrive : ${trip.arrivalPlace}",
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.w400,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Telephone : ${trip.phone}",
                      style: TextStyle(
                        fontSize: FontSizes.medium,
                        fontWeight: FontWeight.w400,
                        color: isSelected ? Colors.white : Colors.grey.shade600,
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
                                backgroundColor: trip.status == "en future"
                                    ? Color.fromARGB(255, 224, 135, 0)
                                    : AppColors.primaryGreenDark,
                                content: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Center(
                                      child: Text(
                                        'Client information',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    _buildRow2(Icons.home, 'Depart :',
                                        trip.departPlace),
                                    _buildRow2(Icons.location_on, 'Arriver :',
                                        trip.arrivalPlace),
                                    _buildRow2(
                                        Icons.directions_car,
                                        'Distance:',
                                        '${(double.parse(trip.distance.toString()) / 1000).toStringAsFixed(1)} km'),
                                    _buildRow2(Icons.access_time, 'Duration:',
                                        '${trip.duration} minutes'),
                                    _buildRow2(
                                        Icons.person, 'Status:', trip.status),
                                    /*  _buildRow2(
                                        Icons.people, 'User ID:', trip.userId),*/
                                    SizedBox(height: 20),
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
                                              Icon(
                                                Icons.close,
                                                color:
                                                    AppColors.primaryGreenDark,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                'Close',
                                                style: TextStyle(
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
                              color: isSelected
                                  ? Colors.white
                                  : trip.status == "en future"
                                      ? Color.fromARGB(255, 224, 135, 0)
                                      : AppColors.primaryGreenDark,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              "Voir detail",
                              style: TextStyle(
                                fontSize: FontSizes.medium,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : trip.status == "en future"
                                        ? Color.fromARGB(255, 224, 135, 0)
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
          SizedBox(width: 8),
          Flexible(
            child: Text(
              '$label $value ',
              style: TextStyle(color: Colors.white),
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
      child: Container(
        height: 60,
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
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '$label',
                    style: TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Flexible(
              child: Text(
                '$value',
                style: TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            Spacer(),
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
