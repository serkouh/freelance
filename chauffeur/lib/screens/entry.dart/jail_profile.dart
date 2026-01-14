import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/screens/entry.dart/jail_document.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/theme/input_styles.dart';
import 'package:chauffeur/widgets/c_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:email_validator/email_validator.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class jail_profile extends StatefulWidget {
  const jail_profile({Key? key}) : super(key: key);

  @override
  _jail_profileState createState() => _jail_profileState();
}

class _jail_profileState extends State<jail_profile> {
  TextEditingController name_controler = TextEditingController();
  TextEditingController email_controler = TextEditingController();
  TextEditingController phone_controler = TextEditingController();
  City? _cityController;
  List<City> cities = [];

  final ProfileHandler _profileHandler = ProfileHandler();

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
      name = prefs.getString('name2') ?? '';
      email = prefs.getString('email2') ?? '';
      phone = prefs.getString('phone2') ?? '';
      city = prefs.getString('city2') ?? '';
      name_controler.text = prefs.getString('name2').toString() == 'null'
          ? ''
          : prefs.getString('name2').toString();
      email_controler.text = prefs.getString('email2') ?? '';
      phone_controler.text = prefs.getString('phone2') ?? '';
    });
  }

  @override
  void initState() {
    super.initState();
    loadDataFromSharedPref();
    _fetchCitiesAndUpdateList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        scrolledUnderElevation: 0.2,
        shadowColor: Colors.green.shade50,
        elevation: 0,
        title: const Text(
          "Complete your profile",
        ),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(
            height: 20,
          ),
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
                    return EditPhoneNumberWidget(
                      onUpdatePhoneNumber: (String newPhoneNumber) async {
                        if (validatePhone(newPhoneNumber)) {
                          // Proceed with updating the phone number
                          ProfileHandler profileHandler = ProfileHandler();
                          String success =
                              await profileHandler.updatephone(newPhoneNumber);
                          showCustomToast(success, () {
                            setState(() {
                              phone = newPhoneNumber;
                            });
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                              ("Enter un numero valid"),
                            ),
                          ));
                        }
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
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ElevatedButton(
                onPressed: () async {
                  if (name_controler.text.isEmpty) {
                    showError(context, 'Name is missing');
                  } else if (email_controler.text.isEmpty) {
                    showError(context, "Email is missing");
                  } else if (phone.isEmpty) {
                    showError(context, 'Phone number is missing');
                  } else if (_cityController == null) {
                    showError(context, 'City is missing');
                  } else {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const JailImageSelectionPage(),
                      ),
                    );
                  }
                },
                style: BtnStyles.primaryBtn(),
                child: const Text('Suivant '),
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }

  void showError(BuildContext context, String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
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
                const Text(
                  'Enter your full name',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Change your full name to appear on your profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Full name',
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
                          name_controler.text = text;
                        });
                      });
                      // CustomToast.show(sucess);
                    },
                    style: BtnStyles.primaryBtn(),
                    child: const Text('Save'),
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
                const Text(
                  'Enter your new email',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Change your email address to appear on your profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icons.person_outline,
                  ),
                  controller: email_controler,
                  onChanged: (value) {
                    text = value;
                  },
                  autofocus: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Veuillez entrer votre adresse e-mail';
                    }
                    if (!EmailValidator.validate(value)) {
                      return 'Veuillez entrer une adresse e-mail valide';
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
                    child: const Text('Save'),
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
                        if (validatePhone(phone_controler.text)) {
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
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                              ("Enter un numero valid"),
                            ),
                          ));
                        }
                      },
                      style: BtnStyles.primaryBtn(),
                      child: const Text('Save'),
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
        trailing: const Text(
          'Edit',
          style: TextStyle(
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
                const Text(
                  'Change your city',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Change your city for it to appear on your profile.",
                  style: TextStyle(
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
                    hintText: "Select the city",
                  ),
                  validator: (value) {
                    if (value == null) {
                      return "Please select a city";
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
                    child: const Text('Save'),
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
      title = 'Update Successful';
      message = 'Your profile has been successfully updated';

      backgroundColor = AppColors.primaryGreenDark;
      Fuction();
    } else {
      title = 'Update Failed';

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
      title = 'Update Successful';
      message = 'Your profile has been successfully updated';
      backgroundColor = Colors.green; // Success color
    } else {
      title = 'Update Failed';
      message = 'An error occurred while updating your profile';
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

/*import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/screens/entry.dart/jail_document.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/theme/input_styles.dart';
import 'package:chauffeur/widgets/c_divider.dart';
import 'package:chauffeur/widgets/pop_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:email_validator/email_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class jail_profile extends StatefulWidget {
  const jail_profile({Key? key}) : super(key: key);

  @override
  _jail_profileState createState() => _jail_profileState();
}

class _jail_profileState extends State<jail_profile> {
  TextEditingController name_controler = TextEditingController();
  TextEditingController email_controler = TextEditingController();
  TextEditingController phone_controler = TextEditingController();
  City? _cityController;
  List<City> cities = [];

  ProfileHandler _profileHandler = ProfileHandler();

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
      name = prefs.getString('name2') ?? '';
      email = prefs.getString('email2') ?? '';
      phone = prefs.getString('phone2') ?? '';
      city = prefs.getString('city2') ?? '';
      name_controler.text = prefs.getString('name2') ?? '';
      email_controler.text = prefs.getString('email2') ?? '';
      phone_controler.text = prefs.getString('phone2') ?? '';
      city = prefs.getString('city2') ?? '';
    });
  }

  @override
  void initState() {
    super.initState();
    loadDataFromSharedPref();
    _fetchCitiesAndUpdateList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        scrolledUnderElevation: 0.2,
        shadowColor: Colors.green.shade50,
        elevation: 0,
        title: Text(
          "Completer votre profile",
        ),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(
            height: 20,
          ),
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
                    return editPhoneNumberWidget(context);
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
          Spacer(),
          Container(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: ElevatedButton(
                onPressed: () async {
                  if (name_controler.text.isEmpty) {
                    showError(context, 'Le nom est manquant');
                  } else if (email_controler.text.isEmpty) {
                    showError(context, "L'email est manquant");
                  } else if (phone_controler.text.isEmpty) {
                    showError(context, 'Le numéro de téléphone est manquant');
                  } else if (_cityController == null) {
                    showError(context, 'La ville est manquante');
                  } else {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => JailImageSelectionPage(),
                      ),
                    );
                  }
                },
                child: const Text('Suivant '),
                style: BtnStyles.primaryBtn(),
              ),
            ),
          ),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }

  void showError(BuildContext context, String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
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
                const Text(
                  'Entrez votre nom complet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Changer votre nom complet pour qu\'il apparaisse sur votre profil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Nom complet',
                    prefixIcon: Icons.person_outline,
                  ),
                  controller: name_controler,
                  autofocus: true,
                  onChanged: (value) {
                    text = value;
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();

                      ProfileHandler profileHandler = ProfileHandler();
                      String sucess = await profileHandler.updateName(text);

                      showCustomToast(sucess, () {
                        setState(() {
                          name = text;
                          name_controler.text = text;
                        });
                      });
                      // CustomToast.show(sucess);
                    },
                    child: const Text('Enregistrer'),
                    style: BtnStyles.primaryBtn(),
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
                const Text(
                  'Entrez votre nouveaux email',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Changer votre nom Email pour qu\'il apparaisse sur votre profil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputStyles.primaryInputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icons.person_outline,
                  ),
                  controller: email_controler,
                  onChanged: (value) {
                    text = value;
                  },
                  autofocus: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your email address';
                    }
                    if (!EmailValidator.validate(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Container(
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
                    child: const Text('Enregistrer'),
                    style: BtnStyles.primaryBtn(),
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
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
                    'Entrez votre nouveau numéro de téléphone',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Changez votre numéro de téléphone pour qu\'il apparaisse sur votre profil',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: InputDecoration(
                      hintText: 'Numéro de téléphone',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    controller: phone_controler,
                    onChanged: (value) {
                      // Update state or perform any necessary actions
                    },
                    keyboardType: TextInputType.phone,
                    autofocus: true,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Veuillez saisir votre numéro de téléphone';
                      }
                      if (!RegExp(r'^212').hasMatch(value)) {
                        return 'Numéro de téléphone invalide (commencez par 212)';
                      }

// Check if there are exactly 9 digits after "212"
                      if (!RegExp(r'^212\d{9}$').hasMatch(value)) {
                        return 'Numéro de téléphone invalide (9 chiffres doivent suivre 212)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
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
                      child: const Text('Enregistrer'),
                      style: BtnStyles.primaryBtn(),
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
        trailing: const Text(
          'Edit',
          style: TextStyle(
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
                const Text(
                  'Changer votre ville',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Changez votre ville pour qu\'il apparaisse sur votre ville',
                  style: TextStyle(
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
                    hintText: "Sélectionner la ville",
                  ),
                  validator: (value) {
                    if (value == null) {
                      return "Veuillez sélectionner une ville";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      ProfileHandler profileHandler = ProfileHandler();
                      String sucess = await profileHandler
                          .updateville(_cityController?.id.toString() ?? '');

                      showCustomToast(sucess, () {});
                    },
                    child: const Text('Enregistrer'),
                    style: BtnStyles.primaryBtn(),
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
      title = 'Mise à jour réussie';
      message = 'Votre profil a été mis à jour avec succès';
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
*/

class EditPhoneNumberWidget extends StatefulWidget {
  final Function(String) onUpdatePhoneNumber;

  const EditPhoneNumberWidget({super.key, required this.onUpdatePhoneNumber});

  @override
  _EditPhoneNumberWidgetState createState() => _EditPhoneNumberWidgetState();
}

class _EditPhoneNumberWidgetState extends State<EditPhoneNumberWidget> {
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
                          Navigator.of(context).pop();
                          // Call the onUpdatePhoneNumber callback with the updated phone number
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
