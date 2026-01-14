import 'dart:convert';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/backend/handlers/carModel.dart';
import 'package:chauffeur/screens/cars/createCar.dart';
import 'package:chauffeur/screens/cars/updatecars.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RideListBox extends StatefulWidget {
  final List<Car> cars;
  final Function(int) onEdit;
  final Function(int) onDelete;
  String defaut_id;
  RideListBox({
    required this.cars,
    required this.onEdit,
    required this.onDelete,
    required this.defaut_id,
    Key? key,
  }) : super(key: key);

  @override
  _RideListBoxState createState() => _RideListBoxState();
}

class _RideListBoxState extends State<RideListBox> {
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

  Future<void> connectAndDisconnectChauffeur(Car item) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "vehicule_id": item.id.toString(),
      "connect": 0,
      "chauffeur_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/connectAndDisconnectChauffeur"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        prefs.setString(
          'default_car',
          item.id.toString(),
        );
        widget.defaut_id = item.id.toString();
        setState(() {});
      } else {
        print(response.body);
      }
    } catch (error) {
      print('Failed to make the API call: $error');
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
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: widget.cars.isNotEmpty
                    ? widget.cars.asMap().entries.map((entry) {
                        final int index = entry.key;
                        final Car car = entry.value;
                        return carOption(false, index, car, context);
                      }).toList()
                    : [
                        const SizedBox(
                          width: double.infinity,
                          height: 80,
                        ),
                        Image.asset(
                          'assets/images/icons/Screenshot 2024-04-05 122247-Photoroom.png-Photoroom.png',
                          width: 150,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          translate("Aucune voiture trouvée"),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
              ),
              const SizedBox(
                height: 100,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget carOption(bool isSelected, int index, Car item, BuildContext context) {
    print(widget.defaut_id);
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.only(left: 16, right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: item.valid == 1
                ? AppColors.primaryGreenDark
                : const Color.fromARGB(255, 201, 185, 42),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Car image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: item.valid == 1
                    ? AppColors.primaryGreenLight
                    : const Color.fromARGB(255, 244, 241,
                        212), // Set the background color to green
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(item.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(
                    '${item.constructorName}, ${item.model}',
                    style: TextStyle(
                      fontSize: FontSizes.large,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.matricule,
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${item.numberOfSeats} seats',
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (widget.defaut_id == item.id.toString())
                    SizedBox(
                      width: 200,
                      height: 30,
                      /*decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 3,
                          blurRadius: 7,
                          offset: Offset(0, 3), // changes position of shadow
                        ),
                      ],
                    ),*/
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            translate('Voiture par défaut'),
                            style: const TextStyle(
                              color: AppColors.primaryGreenDark,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                ],
              ),
            ),
            const SizedBox(width: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    if (item.valid == 1) {
                      connectAndDisconnectChauffeur(item);
                    } else {
                      Fluttertoast.showToast(
                          msg: translate('Voiture doit etre valide'),
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.BOTTOM,
                          backgroundColor:
                              const Color.fromARGB(255, 164, 33, 24));
                    }
                  },
                  child: Icon(
                    item.valid != 1
                        ? Icons.star_border
                        : widget.defaut_id == item.id.toString()
                            ? Icons.star
                            : Icons.star_border,
                    color: item.valid == 1
                        ? AppColors.primaryGreenDark
                        : const Color.fromARGB(255, 201, 185, 42),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateCars(item.id.toString()),
                      ),
                    );
                    ();
                  },
                  child: Icon(
                    Icons.edit,
                    color: item.valid == 1
                        ? AppColors.primaryGreenDark
                        : const Color.fromARGB(255, 201, 185, 42),
                  ),
                ),

                /* const SizedBox(height: 5),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return DeleteConfirmationDialog(
                          title: 'Confirm Deletion',
                          confirmationText:
                              'Are you sure you want to delete this item?',
                          onConfirm: () {
                            destroySavedLocation(-1, context);
                          },
                          onCancel: () {
                            // Handle cancel action
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    );
                  },
                  child: Icon(Icons.delete, color: Colors.red),
                ),*/
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> destroySavedLocation(int id, BuildContext context) async {
    final url = Uri.parse('$apiurl/localisation_saved/destroy');

    try {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'id': id,
        }),
      );

      if (response.statusCode == 200) {
        final snackBar = SnackBar(
          /// need to set following properties for best effect of awesome_snackbar_content
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          content: AwesomeSnackbarContent(
            title: 'Car deleted!',
            message:
                'This is an example error message that will be shown in the body of snackbar!',

            /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
            contentType: ContentType.success,
          ),
        );

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(snackBar);

        // Navigate to another page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const RideListPage()),
        );
      } else {
        throw Exception(
            'Failed to destroy location. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error destroying location: $e');
    }
  }
}

class RideListPage extends StatefulWidget {
  const RideListPage({super.key});

  @override
  _RideListPageState createState() => _RideListPageState();
}

class _RideListPageState extends State<RideListPage> {
  List<Car> _cars = [];
  String? default_car;
  Future<void> GetAllCars() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    default_car = prefs.getString('default_car');

    try {
      final body = jsonEncode({
        'chauffeur_id': userId,
      });

      final response = await http.post(
        Uri.parse("$apiurl/getVehiculesByChauffeurId"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);

      if (response.statusCode == 200) {
        List cars = jsonDecode(response.body)['Vehicules'];
        _cars = cars.map((item) => Car.fromJson(item)).toList();

        for (var car in _cars) {
          print('matricule: ${car.matricule}');
        }
        setState(() {});
        print('Data sent to backend successfully');
      } else {
        throw Exception('Failed to send data to backend');
      }
    } catch (e) {
      print('Error: $e');
      return;
    }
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    GetAllCars();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: Text(translate("Liste de voitures")),
      ),
      body: RideListBox(
        defaut_id: default_car.toString(),
        cars: _cars,
        onEdit: (index) {},
        onDelete: (index) {
          setState(() {
            _cars.removeAt(index);
          });
        },
      ),
      floatingActionButton: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateCar(
                parameter: true,
              ),
            ),
          );
        },
        style: BtnStyles.primaryBtn(
          borderRadius: 12.0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add,
              size: 30,
              color: Colors.white,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              translate('Ajouter une voiture'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteConfirmationDialog extends StatelessWidget {
  final String title;
  final String confirmationText;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const DeleteConfirmationDialog({super.key, 
    required this.title,
    required this.confirmationText,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 10,
            ),
            Column(
              children: [
                Image.asset(
                  'assets/images/icons/oiu].png',
                  width: 100,
                ),
                const SizedBox(height: 8), // Add space between image and title
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(confirmationText),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: onCancel,
                  child: const Text(
                    'Annuler',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Confirmer',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
