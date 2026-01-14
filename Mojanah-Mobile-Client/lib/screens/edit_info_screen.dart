import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:mojanah/widgets/c_divider.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditInfoScreen extends StatefulWidget {
  const EditInfoScreen({Key? key}) : super(key: key);

  @override
  _EditInfoScreenState createState() => _EditInfoScreenState();
}

class _EditInfoScreenState extends State<EditInfoScreen> {
  TextEditingController name_controler = TextEditingController();
  TextEditingController email_controler = TextEditingController();
  TextEditingController phone_controler = TextEditingController();
  List<City> cities = [];
  City? _cityController;
  final ProfileHandler _profileHandler = ProfileHandler();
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

  Future<void> _fetchCitiesAndUpdateList() async {
    try {
      await _profileHandler.fetchCities();
      setState(() {
        cities = _profileHandler.cities;
        for (var cityElement in cities) {
          if (cityElement.id.toString() == city) {
            _cityController = cityElement;
            break; // Stop the loop once the condition is met
          }
        }
      });
    } catch (e) {
      print('Error fetching cities: $e');
      // Handle error
    }
  }

  String name = '';
  String email = '';
  String phone = '';
  String city = '';

  Future<void> loadDataFromSharedPref() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString('name') ?? '';
      email = prefs.getString('email') ?? '';
      phone = prefs.getString('phone') ?? '';
      city = prefs.getString('city') ?? '';
      name_controler.text = prefs.getString('name') ?? '';
      email_controler.text = prefs.getString('email') ?? '';
      phone_controler.text = prefs.getString('phone') ?? '';
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    loadDataFromSharedPref();
    _fetchCitiesAndUpdateList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(title: translate('Edit Info'), color: Colors.white),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          editTile(
            text: name,
            icon: Icons.person_outline,
            onPressed: () {
              showModalBottomSheet(
                isScrollControlled: true,
                context: context,
                builder: (context) {
                  return editFullNameWidget(context);
                },
              );
            },
          ),
          const CDivider(marginX: 16),
          editTile(
              text: email,
              icon: Icons.email_outlined,
              onPressed: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return editEmailWidget(context);
                  },
                );
              }),
          const CDivider(marginX: 16),
          editTile(
              text: phone,
              icon: Icons.phone_outlined,
              onPressed: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return EditPhoneNumberWidgetProfile(
                      onUpdatePhoneNumber: (String newPhoneNumber) async {
                        Navigator.of(context).pop();
                        // Proceed with updating the phone number
                        ProfileHandler profileHandler = ProfileHandler();
                        String success =
                            await profileHandler.updatephone(newPhoneNumber);
                        showCustomToast(success, () {
                          setState(() {
                            phone = newPhoneNumber;
                          });
                        });
                      },
                    );
                  },
                );
              }),
          editTile(
              text: _cityController?.label ?? '',
              icon: Icons.location_city,
              onPressed: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return EditCity(context);
                  },
                );
              }),
        ],
      ),
    );
  }

  Widget editFullNameWidget(BuildContext context) {
    String text = '';
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translate('Entrez votre nom complet'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  translate(
                      'Changer votre nom complet pour qu\'il apparaisse sur votre profil'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: translate('Nom complet'),
                    prefixIcon: Icons.person_outline,
                  ),
                  controller: name_controler,
                  autofocus: true,
                  onChanged: (value) {
                    text = value;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();

                      ProfileHandler profileHandler = ProfileHandler();
                      String sucess = await profileHandler.updateName(text);

                      showCustomToast(sucess, () {
                        setState(() {
                          name = text;
                        });
                      });
                    },
                    style: BtnStyles.primaryBtn(),
                    child: Text(translate('Enregistrer')),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget editEmailWidget(BuildContext context) {
    String text = '';
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translate('Entrez votre nouveaux email'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  translate(
                      'Changer votre nom Email pour qu\'il apparaisse sur votre profil'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: translate('Email'),
                    prefixIcon: Icons.person_outline,
                  ),
                  controller: email_controler,
                  onChanged: (value) {
                    text = value;
                  },
                  autofocus: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return translate('Please enter your email address');
                    }
                    if (!EmailValidator.validate(value)) {
                      return translate('Please enter a valid email address');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      ProfileHandler profileHandler = ProfileHandler();
                      String sucess = await profileHandler.updateEmail(text);

                      showCustomToast(sucess, () {
                        setState(() {
                          email = text;
                        });
                      });
                    },
                    style: BtnStyles.primaryBtn(),
                    child: Text(translate('Enregistrer')),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget editPhoneNumberWidget(BuildContext context) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translate('Entrez votre nouveau numéro de téléphone'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    translate(
                        'Changez votre numéro de téléphone pour qu\'il apparaisse sur votre profil'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IntlPhoneField(
                      decoration: InputDecoration(
                        hintText: 'Votre numéro de téléphone',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                        ),
                        border: InputBorder.none,
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        contentPadding:
                            const EdgeInsets.fromLTRB(16, 16, 16, 18),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: AppColors.primaryGreenDark,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      cursorColor: AppColors.primaryGreenDark,
                      cursorWidth: 1.5,
                      textAlignVertical: TextAlignVertical.bottom,
                      initialCountryCode: 'MA',
                      languageCode: 'fr',
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      disableLengthCheck: true,
                      autofocus: true,
                      validator: (value) {
                        if (value!.number.isEmpty) {
                          return 'Please enter your phone number';
                        }

                        if (!RegExp(r'^212\d{9}$')
                            .hasMatch(value.completeNumber)) {
                          return 'Invalid phone number (10 digits)';
                        }
                        return null;
                      },
                      onChanged: (phone) {
                        setState(() {
                          phone_controler.text = phone.countryCode +
                              (phone.number[0] == '0'
                                  ? phone.number.substring(1)
                                  : phone.number);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          Navigator.of(context).pop();
                          // Proceed with updating the phone number
                          ProfileHandler profileHandler = ProfileHandler();
                          String success = await profileHandler
                              .updatephone(phone_controler.text);
                          showCustomToast(success, () {
                            setState(() {
                              phone = phone_controler.text;
                            });
                          });
                        }
                      },
                      style: BtnStyles.primaryBtn(),
                      child: Text(translate('Enregistrer')),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget editTile(
      {required String text,
      required IconData icon,
      required Function() onPressed}) {
    return MaterialButton(
      onPressed: () {
        onPressed();
      },
      child: ListTile(
        title: Text(
          text,
          style: const TextStyle(
            fontSize: FontSizes.large,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: Icon(icon),
        trailing: Text(
          translate('Edit'),
          style: const TextStyle(
            color: AppColors.primaryGreenDark,
            fontSize: FontSizes.large,
          ),
        ),
      ),
    );
  }

  Widget EditCity(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translate('Changer votre ville'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  translate(
                      'Changez votre ville pour qu\'il apparaisse sur votre ville'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<City>(
                  value: _cityController,
                  items: cities.map((City city) {
                    return DropdownMenuItem<City>(
                      value: city,
                      child: Text(city.label),
                    );
                  }).toList(),
                  onChanged: (City? value) {
                    setState(() {
                      _cityController = value!;
                    });
                  },
                  decoration: InputStyles.primaryInputDecoration(
                    prefixIcon: Icons.location_city,
                    hintText: translate("Sélectionner la ville"),
                  ),
                  validator: (value) {
                    if (value == null) {
                      return translate("Veuillez sélectionner une ville");
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      ProfileHandler profileHandler = ProfileHandler();
                      String sucess = await profileHandler
                          .updateville(_cityController?.id.toString() ?? '');

                      showCustomToast(sucess, () {});
                    },
                    style: BtnStyles.primaryBtn(),
                    child: Text(translate('Enregistrer')),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  showCustomToast(String success, Function() Fuction) {
    String title;
    String message;
    Color backgroundColor;

    if (success == '') {
      title = translate('Mise à jour réussie');
      message = translate('Votre profil a été mis à jour avec succès');
      backgroundColor = AppColors.primaryGreenDark;
      Fuction();
    } else {
      title = 'Échec de la mise à jour';
      message = success;
      backgroundColor = Colors.red; // Failure color
    }

    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: backgroundColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}

class CustomToast {
  static ScaffoldMessengerState? _scaffoldMessengerState;

  static void init(BuildContext context) {
    _scaffoldMessengerState = ScaffoldMessenger.of(context);
  }

  static void show(bool success) {
    String title;
    String message;
    Color backgroundColor;

    if (success) {
      title = 'Mise à jour réussie';
      message = 'Votre profil a été mis à jour avec succès';
      backgroundColor = Colors.green; // Success color
    } else {
      title = 'Échec de la mise à jour';
      message =
          'Une erreur s\'est produite lors de la mise à jour de votre profil';
      backgroundColor = Colors.red; // Failure color
    }

    _scaffoldMessengerState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }
}

class EditPhoneNumberWidgetProfile extends StatefulWidget {
  final Function(String) onUpdatePhoneNumber;

  const EditPhoneNumberWidgetProfile({super.key, required this.onUpdatePhoneNumber});

  @override
  EditPhoneNumberWidgetProfileState createState() =>
      EditPhoneNumberWidgetProfileState();
}

class EditPhoneNumberWidgetProfileState
    extends State<EditPhoneNumberWidgetProfile> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController phoneController = TextEditingController();
  String phones = '';
  @override
  void initState() {
    super.initState();
    // Initialize phoneController if needed
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter your new phone number',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Change your phone number to appear on your profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IntlPhoneField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        hintText: 'Votre numéro de téléphone',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                        ),
                        border: InputBorder.none,
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        contentPadding:
                            const EdgeInsets.fromLTRB(16, 16, 16, 18),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: AppColors.primaryGreenDark,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      cursorColor: AppColors.primaryGreenDark,
                      cursorWidth: 1.5,
                      textAlignVertical: TextAlignVertical.bottom,
                      initialCountryCode: 'MA',
                      languageCode: 'fr',
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      disableLengthCheck: true,
                      autofocus: true,
                      onChanged: (phone) {
                        setState(() {
                          phones = phone.countryCode;
                          phoneController.text = (phone.number[0] == '0'
                              ? phone.number.substring(1)
                              : phone.number);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (validatePhone(phoneController.text)) {
                          widget.onUpdatePhoneNumber(
                              phones + phoneController.text);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(("Enter un numero valid")),
                          ));
                        }
                      },
                      style: BtnStyles.primaryBtn(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            validatePhone(phoneController.text)
                                ? Icons.lock_open
                                : Icons.lock,
                            color: Colors.white,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          const Text('Save'),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool validatePhone(String phone) {
    if (phone.isEmpty) {
      return false;
    } else if (phone.length < 8) {
      return false;
    }
    return true;
  }
}
