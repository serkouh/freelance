import 'package:flutter/material.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:spabuisiness/Screens/Salons/Salon_profile.dart';
import 'package:spabuisiness/Screens/Salons/edit_salon.dart';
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
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            salon.image,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return SizedBox(
                width: 60,
                height: 60,
                child: Container(
                  color: Colors.grey, // Placeholder color for the error case
                ),
              );
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              salon.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: MainColor,
              ),
            ),
            SizedBox(height: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusLabel(/*salon.isAvailable*/ true, 'Disponible',
                    Icons.assignment_turned_in_outlined),
                SizedBox(height: 4),
                _buildStatusLabel(
                    true /*isActive*/, 'Activer', Icons.power_settings_new),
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
          ],
        ),
        trailing: Container(
            height: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SalonProfilePage(
                                salon: salon,
                              )),
                    );
                  },
                  child: Icon(Icons.visibility, size: 22, color: MainColor),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => edit_salon_home(
                                salon: salon,
                              )),
                    );
                  },
                  child: Icon(Icons.edit, size: 22, color: Colors.green),
                ),
              ],
            )),
      ),
    );
  }

  Widget _buildStatusLabel(bool status, String label, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: status ? Colors.green : Colors.red,
          size: 15,
        ),
        SizedBox(width: 8),
        Text(
          '$label: ${status ? 'Oui' : 'Non'}',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
