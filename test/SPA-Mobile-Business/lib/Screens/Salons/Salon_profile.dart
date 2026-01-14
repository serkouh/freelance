import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Peaple/staf_card.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class SalonProfilePage extends StatefulWidget {
  final Salon salon;

  SalonProfilePage({
    required this.salon,
  });

  @override
  _SalonProfilePageState createState() => _SalonProfilePageState();
}

class _SalonProfilePageState extends State<SalonProfilePage> {
  int _currentIndex = 0;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(translate('Profil du salon')),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      autoPlay: true,
                      aspectRatio: 16 / 9,
                      enlargeCenterPage: true,
                      onPageChanged: (index, _) {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                    ),
                    items: [
                      for (String img in widget.salon.AllImages)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.network(
                            img,
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //  for (int i = 0; i < 2; i++)
                      Container(
                        width: 10.0,
                        height: 10.0,
                        margin: EdgeInsets.symmetric(horizontal: 2.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentIndex == 0
                              ? MainColor
                              : Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundImage: AssetImage(
                          widget.salon.image,
                        ),
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.salon.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.salon.city,
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildDataRow(Icons.location_on, translate('Adresse') + ": ",
                      widget.salon.address),
                  _buildDataRow(Icons.phone, "${translate('Téléphone')}: ",
                      widget.salon.phoneNumber),
                  _buildDataRow(Icons.phone_android,
                      "${translate('Portable')}: ", widget.salon.mobileNumber),
                  _buildDataRow(
                      Icons.description,
                      "${translate("Description")}: ",
                      widget.salon.description),
                  _buildDataRow(Icons.category, translate('Genre') + ": ",
                      widget.salon.genre),
                  _buildDataRow(
                      Icons.check_circle,
                      translate('Disponible') + ": ",
                      // ignore: dead_code
                      ' ${widget.salon.available == 1 ? "Oui" : "Non"}'),
                  _buildDataRow(Icons.access_time,
                      translate('Plage de disponibilité') + ": ", ' 47 Km'),
                ],
              ),
            ),

            SizedBox(height: 20),
            // Staff Avatar
            Container(
                padding: EdgeInsets.only(left: 16),
                child: Text(
                  translate('Staff'),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MainColor),
                )),

            GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 5, bottom: 10),
              physics: ScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: calculateCrossAxisCount(context),
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
                childAspectRatio: 1.5,
                mainAxisExtent: 160,
              ),
              itemCount: widget.salon.StaffMember2s.length,
              itemBuilder: (context, index) {
                /*  String imageUrl =
                    'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?cs=srgb&dl=pexels-james-wheeler-417074.jpg&fm=jpg';*/
                List<StaffMember> staffMembers =
                    widget.salon.StaffMember2s.map((staffMember2) {
                  return StaffMember.fromStaffMember2(staffMember2);
                }).toList();

                return ProfileCard(
                  staff: staffMembers[index],
                );
              },
            )
          ],
        ),
      ),
    );
  }

  int calculateCrossAxisCount(BuildContext context) {
    // Calculate the number of columns based on screen width
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount =
        (screenWidth / 150).floor(); // Adjust 150 based on your item width

    return crossAxisCount > 1 ? crossAxisCount : 2; // Ensure at least 2 columns
  }

  Widget _buildDataRow(
    IconData icon,
    String label,
    String text,
  ) {
    double containerWidth = MediaQuery.of(context).size.width - 100;

    return Padding(
      padding: EdgeInsets.only(bottom: 8), // Add bottom padding here
      child: Row(
        children: [
          Icon(icon, color: MainColor, size: 20),
          SizedBox(width: 8),
          Container(
              width: containerWidth,
              child: Row(
                children: [
                  Text(
                    label + " ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }
}
