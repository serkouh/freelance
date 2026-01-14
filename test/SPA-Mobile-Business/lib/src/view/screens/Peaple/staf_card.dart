import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/view/screens/Peaple/editStaff.dart';
import 'package:spabuisiness/src/view/screens/Peaple/edit_availability.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';

import '../../../../../translation/drawer_tr.dart';

// ignore: must_be_immutable
class ProfileCard extends StatelessWidget {
  StaffMember staff;

  ProfileCard({
    required this.staff,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      // width: screenWidth * 0.5, // Set width to half of the screen width
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 4, // Add some elevation for a subtle shadow effect
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    child: Icon(Icons.more_horiz),
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit),
                          title: Text('Mise à jour'.tr(context, listen: false)),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'schedule',
                        child: ListTile(
                          leading: Icon(Icons.timer),
                          title:
                              Text('Disponibilité'.tr(context, listen: false)),
                        ),
                      ),
                    ],
                    onSelected: (String value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditStaff(
                              staff: staff,
                            ),
                          ),
                        );
                      } else if (value == 'schedule') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditSchedulePage(
                              staff: staff,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              StaffAvatarImage(avatarUrl: staff.avatarUrl),
              SizedBox(height: 8.0),
              Text(
                FuncHelpers.capitalizeString(staff.name),
                style: TextStyle(
                  overflow: TextOverflow.ellipsis,
                  fontSize: 15.0,
                  fontWeight: FontWeight.bold,
                  color: MainColor, // Change text color
                ),
              ),
              SizedBox(height: 3.0),
              Text(
                FuncHelpers.capitalizeString(staff.role),
                style: TextStyle(
                  fontSize: 12.0,
                  color: Colors.grey[600], // Change text color
                ),
              ),
              const Spacer(),
              MoreStaffInfo(screenWidth: screenWidth, staff: staff),
              // Row(
              //   // mainAxisAlignment: MainAxisAlignment.spaceAround,
              //   children: [
              //     Expanded(
              //       child: Container(
              //         height: 30,
              //         decoration: BoxDecoration(
              //           color: MainColor, // Set background color to blue
              //           borderRadius: BorderRadius.circular(12), // Set border radius
              //         ),
              //         child: TextButton.icon(
              //           onPressed: () {
              //             Navigator.push(
              //               context,
              //               MaterialPageRoute(
              //                 builder: (context) => EditSchedulePage(
              //                   staff: staff,
              //                 ),
              //               ),
              //             );
              //           },

              //           icon: Icon(
              //             Icons.timer, // Icon representing availability
              //             size: 16,
              //             color: Colors.white, // Change icon color to white
              //           ),
              //           label: const SizedBox.shrink(), // Remove the label
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 4.0),
              //     Expanded(
              //       child: Container(
              //         height: 30,
              //         decoration: BoxDecoration(
              //           color: MainColor, // Set background color to grey
              //           borderRadius: BorderRadius.circular(12), // Set border radius
              //         ),
              //         child: TextButton.icon(
              //           onPressed: () {
              //             Navigator.push(
              //               context,
              //               MaterialPageRoute(
              //                 builder: (context) => EditStaff(
              //                   staff: staff,
              //                 ),
              //               ),
              //             );
              //           },
              //           icon: Icon(
              //             Icons.edit,
              //             size: 16,
              //             color: Colors.white, // Change icon color to white
              //           ),
              //           label: const SizedBox.shrink(), // Remove the label
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

class MoreStaffInfo extends StatelessWidget {
  const MoreStaffInfo({
    super.key,
    required this.screenWidth,
    required this.staff,
  });

  final double screenWidth;
  final StaffMember staff;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF3F8FC),
        border: Border.all(
          color: MainColor.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.all(
          Radius.circular(6.0),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.badge,
                size: 14,
                color: MainColor, // Change icon color
              ),
              SizedBox(width: 8), // Reduce spacing
              Expanded(
                child: Text(
                  staff.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.0,
                    color: Colors.grey[800], // Change text color
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.phone_outlined,
                size: 14,
                color: MainColor,
              ), // Change icon color
              SizedBox(width: 4), // Reduce spacing
              Expanded(
                child: Text(
                  staff.phoneNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.0,
                    color: Colors.grey[800], // Change text color
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StaffAvatarImage extends StatelessWidget {
  final String avatarUrl;
  const StaffAvatarImage({super.key, required this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: MainColor.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.all(
          Radius.circular(99999999999999),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.all(
          Radius.circular(99999999999999),
        ),
        child: CachedNetworkImage(
          fit: BoxFit.cover,
          height: 60,
          width: 60,
          imageUrl: avatarUrl,
          placeholder: (context, url) {
            return Center(
              child: CircularProgressIndicator(
                color: MainColor,
              ),
            );
          },
          errorWidget: (context, url, _) {
            return CircleAvatar(
              backgroundImage: NetworkImage(
                defaultProfileImage,
              ),
            );
          },
        ),
      ),
    );
  }
}
