import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Salons/Salon_profile.dart';
import 'package:spabuisiness/src/view/screens/Salons/edit_salon.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class SalonCard extends StatelessWidget {
  final Salon salon;

  SalonCard({
    required this.salon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      // margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: MainColor,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border(
            bottom: BorderSide(
              color: Colors.white,
            ),
          ),
          image: DecorationImage(
            image: NetworkImage(
              salon.image.isNotEmpty
                  ? salon.image
                  : 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3f/Placeholder_view_vector.svg/681px-Placeholder_view_vector.svg.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      MainColor,
                      Colors.transparent,
                    ],
                  ),
                ),
                padding: EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // ClipRRect(
                        //   borderRadius: BorderRadius.circular(10),
                        //   child: CachedNetworkImage(
                        //     imageUrl: salon.image,
                        //     fit: BoxFit.cover,
                        //     width: 60,
                        //     height: 60,
                        //     placeholder: (context, url) {
                        //       return Center(
                        //         child: CircularProgressIndicator(
                        //           color: MainColor,
                        //         ),
                        //       );
                        //     },
                        //     errorWidget: (context, error, stackTrace) {
                        //       return SizedBox(
                        //         width: 60,
                        //         height: 60,
                        //         child: Container(
                        //           color: Colors.grey, // Placeholder color for the error case
                        //         ),
                        //       );
                        //     },
                        //   ),
                        // ),
                        SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 5.0, bottom: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        salon.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          overflow: TextOverflow.ellipsis,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatusLabel(context, salon.accepted == 1,
                            'Accepté', Icons.check_circle_outline),
                        SizedBox(height: 4),
                        if (salon.accepted == 1)
                          _buildStatusLabel(context, salon.enabled == 1,
                              'Activer', Icons.check_circle_outline),
                        SizedBox(height: 4),
                        _buildStatusLabel(context, salon.available == 1,
                            'Disponible', Icons.check_circle_outline),
                        SizedBox(height: 4),
                        /*  Row(
                            children: [
                              Icon(
                                Icons.category,
                                color: MainColor,
                                size: 15,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Genre: " + genre,
                                style: TextStyle(fontSize: 14, color: Colors.black),
                              ),
                            ],
                          ),*/
                      ],
                    ),
                    Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => edit_salon_home(
                                    salon: salon,
                                  ),
                                ),
                              );
                            },
                            child: Icon(
                              Icons.edit,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor:
                                  MaterialStatePropertyAll(Colors.white),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SalonProfilePage(
                                    salon: salon,
                                  ),
                                ),
                              );
                            },
                            child: Icon(
                              Icons.visibility,
                              size: 22,
                              color: MainColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ListTile(
      //   leading: ClipRRect(
      //     borderRadius: BorderRadius.circular(10),
      //     child: Image.network(
      //       salon.image,
      //       width: 100,
      //       height: 100,
      //       fit: BoxFit.cover,
      //       errorBuilder: (context, error, stackTrace) {
      //         return SizedBox(
      //           width: 60,
      //           height: 60,
      //           child: Container(
      //             color: Colors.grey, // Placeholder color for the error case
      //           ),
      //         );
      //       },
      //     ),
      //   ),
      //   title: Text(
      //     salon.name,
      //     style: TextStyle(
      //       fontWeight: FontWeight.bold,
      //       fontSize: 16,
      //       color: MainColor,
      //     ),
      //   ),
      //   subtitle: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       SizedBox(height: 4),
      //       Column(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           _buildStatusLabel(/*salon.isAvailable*/ true, 'Disponible', Icons.assignment_turned_in_outlined),
      //           SizedBox(height: 4),
      //           _buildStatusLabel(true /*isActive*/, 'Activer', Icons.power_settings_new),
      //           SizedBox(height: 4),
      //           /*  Row(
      //             children: [
      //               Icon(
      //                 Icons.category,
      //                 color: MainColor,
      //                 size: 15,
      //               ),
      //               SizedBox(width: 8),
      //               Text(
      //                 "Genre: " + genre,
      //                 style: TextStyle(fontSize: 14, color: Colors.black),
      //               ),
      //             ],
      //           ),*/
      //         ],
      //       ),
      //     ],
      //   ),
      //   trailing: Container(
      //       height: 100,
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           GestureDetector(
      //             onTap: () {
      //               Navigator.push(
      //                 context,
      //                 MaterialPageRoute(
      //                     builder: (context) => SalonProfilePage(
      //                           salon: salon,
      //                         )),
      //               );
      //             },
      //             child: Icon(Icons.visibility, size: 22, color: MainColor),
      //           ),
      //           GestureDetector(
      //             onTap: () {
      //               Navigator.push(
      //                 context,
      //                 MaterialPageRoute(
      //                     builder: (context) => edit_salon_home(
      //                           salon: salon,
      //                         )),
      //               );
      //             },
      //             child: Icon(Icons.edit, size: 22, color: Colors.green),
      //           ),
      //         ],
      //       )),
      // ),
    );
  }

  Widget _buildStatusLabel(context, bool status, String label, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: MainColor,
        border: Border.all(color: Colors.white60, width: 0.3),
        borderRadius: BorderRadius.all(
          Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.tr(context),
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Montserrat',
              color: Colors.white,
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                WidgetSpan(
                  child: Icon(
                    icon,
                    color: status ? Colors.green : Colors.red,
                    size: 15,
                  ),
                ),
                WidgetSpan(
                  child: SizedBox(width: 3),
                ),
                TextSpan(
                  text: status ? 'Oui'.tr(context) : 'Non'.tr(context),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: status ? Colors.green : Colors.red,
                  ),
                ),
              ],
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Montserrat',
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
