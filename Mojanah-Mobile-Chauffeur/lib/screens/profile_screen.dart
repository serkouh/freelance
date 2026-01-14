import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/screens/editDocuments.dart';
import 'package:chauffeur/screens/edit_info_screen.dart';
import 'package:chauffeur/screens/login_screen.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/widgets/menu_item.dart';
import 'package:chauffeur/widgets/pop_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? googleId;
  String? name;
  String? email;
  String? id;
  String selectedLanguage = 'french';
  String image =
      "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
  bool isMajanahMapEnabled = false;
  bool isWaseEnabled = false;
  bool isAppleMapEnabled = false;
  String default_map = '';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    const storage = FlutterSecureStorage();

    String value = await storage.read(key: 'default_map') ?? 'Majanah Map';
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
      default_map = value;
      if (default_map == 'apple') {
        isAppleMapEnabled = true;
      } else if (default_map == 'waze') {
        isWaseEnabled = true;
      } else {
        isMajanahMapEnabled = true;
      }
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
    super.initState();
    fetchSavedUserData();
    _loadLanguage();
  }

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      googleId = prefs.getString('googleId2');
      name = prefs.getString('name2');
      email = prefs.getString('email2');
      id = prefs.getString('user_id2');
      image = prefs.getString('profile2') ??
          "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(title: 'Profile', color: Colors.white),
      body: Container(
        height: double.infinity,
        color: Colors.grey.shade100,
        child: SingleChildScrollView(
          child: Column(
            children: [
              customProfileHeader(context),
              const SizedBox(height: 12),
              /*    lieuxSauvegardes(),
              const SizedBox(height: 12),*/
              actions(context),
              const SizedBox(height: 12),
              Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16.0, horizontal: 12.0),
                            child: Text(
                              "Map utiliser",
                              style: TextStyle(
                                fontSize: FontSizes.xLarge,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            )),
                        optionRow(
                          Icons.map,
                          'Majanah Map',
                          isMajanahMapEnabled,
                          (val) async {
                            setState(() {
                              isWaseEnabled = false;
                              isAppleMapEnabled = false;
                              isMajanahMapEnabled = true;
                            });
                            const storage = FlutterSecureStorage();

                            // Write data securely
                            await storage.write(
                                key: 'default_map', value: 'mojanah');
                          },
                        ),
                        optionRow(
                          Icons.navigation,
                          'Wase',
                          isWaseEnabled,
                          (val) async {
                            setState(() {
                              isWaseEnabled = true;
                              isAppleMapEnabled = false;
                              isMajanahMapEnabled = false;
                            });
                            const storage = FlutterSecureStorage();

                            // Write data securely
                            await storage.write(
                                key: 'default_map', value: 'waze');
                          },
                        ),
                        optionRow(
                          Icons.map_outlined,
                          'Apple Map',
                          isAppleMapEnabled,
                          (val) async {
                            setState(() {
                              isWaseEnabled = false;
                              isMajanahMapEnabled = false;
                              isAppleMapEnabled = true;
                            });
                            const storage = FlutterSecureStorage();

                            // Write data securely
                            await storage.write(
                                key: 'default_map', value: 'apple');
                          },
                        ),
                      ])),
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
          /* MaterialButton(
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
                              foregroundColor: Colors.white,
                              backgroundColor: const Color.fromARGB(255, 171,
                                  27, 16), // Change text color to white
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

  Widget lieuxSauvegardes() {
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
          MenuItem(
              title: translate('Ajouter l\'adresse de domicile'),
              icon: Icons.home_outlined),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
              title: translate('Ajouter l\'adresse de travail'),
              icon: Icons.work_outline),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
              title: translate('Ajouter un lieu'), icon: Icons.add_outlined),
        ],
      ),
    );
  }

  Widget customProfileHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: NetworkImage(image),
          ),
          const SizedBox(height: 8),
          Text(
            (name ?? ''),
            style: TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email ?? '',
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 0,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
          MenuItem(
            icon: Icons.attach_file,
            title: translate("Document professionnel"),
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const ImageSelectionPage(),
                ),
                (route) => false, // Supprime toutes les autres pages de la pile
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
            icon: Icons.directions_car,
            title: translate('Vos voitures'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RideListPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget optionRow(
      IconData icon, String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryGreenDark),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
          FlutterSwitch(
            width: 55.0,
            height: 25.0,
            toggleSize: 18.0,
            value: value,
            borderRadius: 30.0,
            padding: 4.0,
            activeColor: AppColors.primaryGreenDark,
            onToggle: onChanged,
          ),
        ],
      ),
    );
  }

  deleteProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer ${prefs.getString('token2')}";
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compte bien supprimé"),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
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
