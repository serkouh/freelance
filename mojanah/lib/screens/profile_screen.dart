import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/googleAuth.dart';
import 'package:mojanah/backend/handlers/places.dart';
import 'package:mojanah/screens/Addhome.dart';
import 'package:mojanah/screens/add_card_profile.dart';
import 'package:mojanah/screens/edit_info_screen.dart';
import 'package:mojanah/screens/editsavedlocation.dart';
import 'package:mojanah/screens/login_screen.dart';
import 'package:mojanah/screens/trajets_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/menu_item.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Place> savedLocations = [];
  Future<List<Place>> fetchSavedLocations() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    print("user id : ${userId ?? ''}");
    final url = Uri.parse('$apiurl/localisation_saved/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['Saved_location'];
      setState(() {
        savedLocations =
            data.map((placeJson) => Place.fromJson(placeJson)).toList();
      });
      return savedLocations;
    } else {
      throw Exception('Failed to load saved locations');
    }
  }

  String? googleId;
  String? name;
  String? email;
  String image =
      "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchSavedUserData();
    fetchSavedLocations();
  }

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      googleId = prefs.getString('googleId');
      name = prefs.getString('name');
      email = prefs.getString('email');
      image = prefs.getString('profile') ??
          "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
    });
  }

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

  File? _image;

  Future getImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      if (_image != null) {
        image = await ProfileHandler().updateImage(_image!);
      }
    } else {
      print('No image selected.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get translations based on the selected language code
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    return Scaffold(
      appBar: PopAppBar(title: translate('Profile'), color: Colors.white),
      body: Container(
        height: double.infinity,
        color: Colors.grey.shade100,
        child: SingleChildScrollView(
          child: Column(
            children: [
              customProfileHeader(context),
              const SizedBox(height: 12),
              lieuxSauvegardes(context, savedLocations),
              const SizedBox(height: 12),
              actions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget actions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Actions'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
            title: translate('Ajouter une carte'),
            icon: Icons.credit_card_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddCardScreenProfile(),
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
            title: translate('Historique des commandes'),
            icon: Icons.history_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TrajetsScreen(),
                ),
              );

              //    context.push('profile/card');
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
            title: translate('Se déconnecter'),
            icon: Icons.logout_outlined,
            onTap: () {
              GoogleSignInHandler().signOutGoogle();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          /*  MaterialButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(20.0), // Add border radius
                    ),
                    content: const SizedBox(
                        height: 85,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete,
                                    color: AppColors.primaryGreenDark,
                                    size: 25), // Add delete icon
                                SizedBox(width: 8),
                                Text(
                                  "Supprimer le compte",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight:
                                        FontWeight.bold, // Make the text bold
                                    fontSize: 18, // Increase font size
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              "Êtes-vous sûr(e) de vouloir supprimer votre compte ?",
                              style: TextStyle(color: Colors.black),
                            ),
                          ],
                        )),
                    actions: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close the dialog
                            },
                            child: const Text('Annuler',
                                style: TextStyle(color: Colors.grey)),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await deleteProfile();
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white, backgroundColor: const Color.fromARGB(255, 171, 27,
                                  16), // Change text color to white
                            ),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      )
                    ],
                  );
                },
              );
            },
            padding: const EdgeInsets.all(0),
            child: ListTile(
              leading: Icon(
                Icons.delete,
                size: 28,
                color: Colors.grey.shade700,
              ),
              title: Text(
                translate("delete the account"),
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey.shade700,
              ),
            ),
          )*/
        ],
      ),
    );
  }

  Widget lieuxSauvegardes(BuildContext context, List<Place> savedPlaces) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Lieux sauvegardés'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...savedPlaces.map((place) {
            return Column(
              children: [
                MenuItem(
                  title: place.label,
                  icon: Icons.work_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => editsavedlocation(place: place),
                      ),
                    );
                  },
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(
                    height: 0,
                    thickness: 1,
                    color: Colors.grey.shade200,
                  ),
                ),
              ],
            );
          }).toList(),
          MenuItem(
            title: translate('Ajouter un lieu'),
            icon: Icons.add_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Addhome(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget customProfileHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: _image != null
                  ? FileImage(_image!)
                  : NetworkImage(image) as ImageProvider,
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  getImage();
                },
                child: const CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 18,
                  child: Icon(Icons.edit, color: Colors.black),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 8),

          Text(
            name ?? 'unfound',
            style: TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email ?? '+ 0000000000',
            style: TextStyle(
              fontSize: FontSizes.large,
              color: Colors.grey.shade500,
            ),
          ),
          // list of actions
          const SizedBox(height: 8),
          MenuItem(
            icon: Icons.person,
            title: translate("Données personnelles"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditInfoScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  deleteProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer ${prefs.getString('token')}";
    // If the token exists, make the API request
    try {
      print(authToken);

      final response = await http.post(
        Uri.parse('$apiurl/deleteAccountUser'),
        headers: {'Authorization': authToken},
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        GoogleSignInHandler().signOutGoogle();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compte bien supprimé"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Impossible de supprimer le compte"),
          ),
        );
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        });
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible de supprimer le compte"),
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      });
    }
  }
}
