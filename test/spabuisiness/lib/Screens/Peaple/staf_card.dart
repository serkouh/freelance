import 'package:flutter/material.dart';
import 'package:spabuisiness/Screens/Peaple/editStaff.dart';
import 'package:spabuisiness/Screens/Peaple/edit_availability.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';

import '../../translation/drawer_tr.dart';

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
      width: screenWidth * 0.5, // Set width to half of the screen width
      child: Card(
        margin: EdgeInsets.all(8.0),
        elevation: 4, // Add some elevation for a subtle shadow effect
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0), // Add rounded corners
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage: NetworkImage(staff.avatarUrl),
                    radius: 20,
                  ),
                  SizedBox(width: 8.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          width: screenWidth * 0.45 - 70,
                          child: Text(
                            staff.name,
                            style: TextStyle(
                              overflow: TextOverflow.ellipsis,
                              fontSize: 14.0,
                              fontWeight: FontWeight.bold,
                              color: MainColor, // Change text color
                            ),
                          )),
                      Text(
                        staff.role,
                        style: TextStyle(
                          fontSize: 12.0,
                          color: Colors.grey[600], // Change text color
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.email,
                    size: 16,
                    color: MainColor, // Change icon color
                  ),
                  SizedBox(width: 8), // Reduce spacing
                  Container(
                      width: screenWidth * 0.3,
                      child: Text(
                        staff.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Colors.grey[800], // Change text color
                        ),
                      )),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.phone,
                      size: 16, color: MainColor), // Change icon color
                  SizedBox(width: 4), // Reduce spacing
                  Text(
                    staff.phoneNumber,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: Colors.grey[800], // Change text color
                    ),
                  ),
                  Spacer(),
                ],
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                    height: 30,
                    decoration: BoxDecoration(
                      color: MainColor, // Set background color to blue
                      borderRadius:
                          BorderRadius.circular(12), // Set border radius
                    ),
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EditSchedulePage(
                                    staff: staff,
                                  )),
                        );
                      },
                      icon: Icon(
                        Icons.timer, // Icon representing availability
                        size: 16,
                        color: Colors.white, // Change icon color to white
                      ),
                      label: Text(''), // Remove the label
                    ),
                  ),
                  Container(
                    height: 30,
                    decoration: BoxDecoration(
                      color: MainColor, // Set background color to grey
                      borderRadius:
                          BorderRadius.circular(12), // Set border radius
                    ),
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EditStaff(
                                    staff: staff,
                                  )),
                        );
                      },
                      icon: Icon(
                        Icons.edit,
                        size: 16,
                        color: Colors.white, // Change icon color to white
                      ),
                      label: Text(''), // Remove the label
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
