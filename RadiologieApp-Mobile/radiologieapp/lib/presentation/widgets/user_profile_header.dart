import 'dart:async';

import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:radiologieapp/presentation/screens/user_profile_screen.dart';
import 'package:remixicon/remixicon.dart';

class UserProfileHeader extends StatefulWidget {
  const UserProfileHeader({
    Key? key,
  }) : super(key: key);

  @override
  _UserProfileHeaderState createState() => _UserProfileHeaderState();
}

class _UserProfileHeaderState extends State<UserProfileHeader> {
  String email = '';
  String nom = '';
  String Prenom = '';
  String Telephone = '';
  String image = '';
  String _selectedSpecialty = '';
  initlise() async {
    localdata data = localdata();
    email = await data.getEmailFromSharedPreferences();
    //TypeMedical = await data.typ;
    nom = await data.getNameFromSharedPreferences();
    Prenom = await data.getPrenomFromSharedPreferences();
    _selectedSpecialty = await data.getSpecialiteFromSharedPreferences();

    Telephone = await data.getPhoneFromSharedPreferences();
    image = await data.getImageFromSharedPreferences();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Timer.periodic(Duration(seconds: 2), (Timer t) => initlise());
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserProfileScreen()),
        );
        //  context.pushNamed('user_profile');
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Paddings.base, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primaryGray,
              backgroundImage: NetworkImage(
                image,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nom,
                  style: TextStyle(
                    fontSize: FontSizes.base,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _selectedSpecialty.replaceAll("_", " "),
                  style: TextStyle(
                    fontSize: FontSizes.sm,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: FontSizes.sm,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Spacer(),
            Icon(
              Remix.arrow_right_s_line,
              size: FontSizes.xl2,
            ),
          ],
        ),
      ),
    );
  }
}
