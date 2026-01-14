import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyCallButton extends StatelessWidget {
  final Color color;
  final Color bordercolor;
  final IconData icon;
  final String phoneNumber;
  final String text;

  const EmergencyCallButton({
    Key? key,
    required this.color,
    required this.bordercolor,
    required this.icon,
    required this.phoneNumber,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _makePhoneCall(phoneNumber);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: bordercolor, // Use borderColor for the border color
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: bordercolor,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Function to make a phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      await launchUrl(Uri.parse('tel:$phoneNumber'));
    } catch (e) {
      throw 'Could not launch $phoneNumber';
    }
  }
}
