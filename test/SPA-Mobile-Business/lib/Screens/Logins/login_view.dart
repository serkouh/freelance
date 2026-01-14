import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:spabuisiness/Screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/Screens/Logins/signUp_view.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class SimpleUIController {
  ValueNotifier<bool> isObscure = ValueNotifier<bool>(true);

  void isObscureActive() {
    isObscure.value = !isObscure.value;
  }
}

// ignore: must_be_immutable
class LoginView extends StatefulWidget {
  bool comes;
  LoginView({Key? key, required this.comes}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController nameController =
      TextEditingController(text: "elmliki.hicham@gmail.com");
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController =
      TextEditingController(text: "password");
  bool rememberMe = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool see = false;
  late SharedPreferences _prefs;
  String selectedLanguage = '';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
    print(selectedLanguage);
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    SimpleUIController simpleUIController = SimpleUIController();
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: SafeArea(
        child: Scaffold(
          /*   floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: GestureDetector(
            onTap: () {
              nameController.clear();
              emailController.clear();
              passwordController.clear();
              _formKey.currentState?.reset();
              simpleUIController.isObscure.value = true;
              // Navigate to the desired page for logging in as a guest
              // You may replace GuestLoginView with the appropriate page
              /* Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ServiceList()),
              );*/
            },
            child: Container(
              width: 280,
              padding: EdgeInsets.symmetric(
                vertical: 10,
              ),
              margin: EdgeInsets.only(
                bottom: 10,
              ),
              decoration: BoxDecoration(
                color: Color(0xFF1a639a).withOpacity(1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                  SizedBox(width: 8),
                  Text(
                    (translate("Connexion en tant qu'invité", AllArabic,
                            AllEnglish) +
                        " ->"),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),*/
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 600) {
                return _buildLargeScreen(size, simpleUIController);
              } else {
                return _buildSmallScreen(size, simpleUIController);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLargeScreen(
    Size size,
    SimpleUIController simpleUIController,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: RotatedBox(
            quarterTurns: 3,
            child: Container(
              height: size.height * 0.3,
              width: double.infinity,
              color: MainColor, // Replace with your background color
              child: Center(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(15.0),
                    bottomRight: Radius.circular(15.0),
                  ),
                  child: Transform.rotate(
                    angle: 90 *
                        (3.14159265358979323846 /
                            180), // Convert degrees to radians
                    child: Image.asset(
                      "lib/assets/WhatsApp Image 2024-02-28 at 15.18.36-Photoroom.png-Photoroom.png",
                      width: MediaQuery.of(context).size.width * 0.3,
                      fit: BoxFit.cover,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: size.width * 0.06),
        Expanded(
          flex: 5,
          child: _buildMainBody(
            size,
            simpleUIController,
          ),
        ),
      ],
    );
  }

  Widget _buildSmallScreen(
    Size size,
    SimpleUIController simpleUIController,
  ) {
    return Center(
      child: _buildMainBody(
        size,
        simpleUIController,
      ),
    );
  }

  Widget _buildMainBody(
    Size size,
    SimpleUIController simpleUIController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment:
          size.width > 600 ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        size.width > 600
            ? Container()
            : Container(
                height: size.height * 0.2,
                width: size.width,
                decoration: const BoxDecoration(
                  // color: MainColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15.0),
                    bottomRight: Radius.circular(15.0),
                  ),
                  boxShadow: [
                    /*  BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),*/
                  ],
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(15.0),
                      bottomRight: Radius.circular(15.0),
                    ),
                    child: Image.asset(
                      "lib/assets/WhatsApp Image 2024-02-28 at 15.18.36-Photoroom.png-Photoroom.png",
                      width: MediaQuery.of(context).size.width * 0.3,
                      fit: BoxFit.cover,
                      // color: Colors.white,
                    ),
                  ),
                ),
              ),
        SizedBox(
          height: size.height * 0.02,
        ),
        Center(
            child: Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text(
            translate('Se connecter', AllArabic, AllEnglish),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        )),
        const SizedBox(
          height: 10,
        ),
        Center(
            child: Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text(
            translate('Connectez-vous pour continuer sur SpaBookin', AllArabic,
                AllEnglish),
            style: TextStyle(fontSize: 12),
          ),
        )),
        SizedBox(
          height: size.height * 0.03,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.person),
                    hintText: translate(
                        "Nom d'utilisateur ou Gmail", AllArabic, AllEnglish),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    } else if (value.length < 4) {
                      return 'At least enter 4 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  controller: passwordController,
                  obscureText: see,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_open),
                    suffixIcon: IconButton(
                      icon: Icon(
                        see ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          see = !see;
                        });
                      },
                    ),
                    hintText: translate('Mot de passe', AllArabic, AllEnglish),
                    contentPadding: const EdgeInsets.all(16),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    } else if (value.length < 7) {
                      return 'At least enter 6 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.01,
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                Row(
                  children: [
                    Checkbox(
                      value:
                          rememberMe, // Add a boolean variable for state management
                      onChanged: (value) {
                        // Implement logic for handling "Remember me"
                        setState(() {
                          rememberMe = value!;
                        });
                      },
                    ),
                    Text(
                      translate('Se souvenir de moi', AllArabic, AllEnglish),
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Implement logic for "Forgot Password"
                      },
                      child: Text(
                        translate(
                            'Mot de passe oublié ?', AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 16,
                          color: MainColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(MainColor),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    minimumSize: MaterialStateProperty.all(
                        const Size(double.infinity, 50)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      // Construct the API endpoint URL
                      String apiUrl = "$apiurl/api/auth/login";

                      Map<String, String> body;

                      bool containsOnlyNumbersAndSymbols(String input) {
                        return RegExp(r'^[0-9+\-]+$').hasMatch(input);
                      }

                      if (containsOnlyNumbersAndSymbols(nameController.text)) {
                        body = {
                          "phone_number": nameController.text,
                          "password": passwordController.text,
                        };
                      } else {
                        body = {
                          "email": nameController.text,
                          "password": passwordController.text,
                        };
                      }

                      print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");
                      try {
                        var response = await http.post(Uri.parse(apiUrl),
                            body: jsonEncode(body),
                            headers: {"Content-Type": "application/json"});
                        // Process the response

                        print(response.statusCode);
                        if (response.statusCode == 200 ||
                            response.statusCode == 201) {
                          final Map<String, dynamic> data =
                              json.decode(response.body);
                          if (data['data']['role'] == "Spa owner") {
                            String tokenFromResponse = data['token'];
                            String nameFromResponse = data['data']['name'];
                            String emailFromResponse = data['data']['email'];
                            String phoneFromResponse = data['data']['phone'];
                            String photo = '';
                            if (data.containsKey('data') &&
                                data['data'] != null &&
                                data['data'].containsKey('media') &&
                                data['data']['media'] != null &&
                                data['data']['media']
                                    .containsKey('original_url')) {
                              photo = data['data']['media']['original_url'];
                            }

                            String id = data['data']['id'].toString();

                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            prefs.setString('authToken', tokenFromResponse);
                            prefs.setString('name', nameFromResponse);
                            prefs.setString('email', emailFromResponse);
                            prefs.setString('phone', phoneFromResponse);
                            prefs.setString('image', photo);
                            prefs.setString('id', id);
                            prefs.setString(
                                'password', passwordController.text);
                            if (widget.comes) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => dashboard()),
                              );
                            }
                          } else {
                            ElegantNotification.error(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              position: Alignment.bottomCenter,
                              animation: AnimationType.fromBottom,
                              title: const Text('Error'),
                              description:
                                  const Text("votre role n'est pas compatible"),
                              onDismiss: () {},
                            ).show(context);
                          }
                        } else {
                          ElegantNotification.error(
                            animationDuration:
                                const Duration(milliseconds: 600),
                            width: 360,
                            position: Alignment.bottomCenter,
                            animation: AnimationType.fromBottom,
                            title: const Text('Error'),
                            description: const Text(
                                'Échec de la connexion, identifiant ou mot de passe incorrect'),
                            onDismiss: () {},
                          ).show(context);
                        }
                      } catch (e) {
                        print('Error during HTTP request: $e');
                        // Handle the error
                      }
                    } else {}
                  },
                  child: Text(
                    translate('Connexion', AllArabic, AllEnglish),
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                OutlinedButton(
                  onPressed: () async {
                    try {
                      String name = "Unknown";
                      String email = "Unknown";
                      GoogleSignInAccount? account =
                          await GoogleSignIn().signIn();
                      print(account);
                      if (account != null) {
                        name = account.displayName ?? "Unknown";
                        email = account.email;
                      }

                      String apiUrl = "/api/loginWithGoogle";

                      Map<String, String> body = {
                        "name": name,
                        "role": "Client",
                        "email": email,
                      };

                      // Make the POST request
                      var response = await http.post(Uri.parse(apiUrl),
                          body: jsonEncode(body),
                          headers: {"Content-Type": "application/json"});

                      // Check the response status
                      if (response.statusCode == 200 ||
                          response.statusCode == 201) {
                        final Map<String, dynamic> data =
                            json.decode(response.body);
                        print('Token: ${data['token']}');
                        print('Name: ${data['data']['name']}');
                        print('Email: ${data['data']['email']}');
                        print('Phone: ${data['data']['phone']}');
                        print('ID: ${data['data']['id'].toString()}');
                        String tokenFromResponse = data['token'].toString();
                        String nameFromResponse =
                            data['data']['name'].toString();
                        String emailFromResponse =
                            data['data']['email'].toString();
                        String phoneFromResponse =
                            data['data']['phone'].toString();
                        String id = data['data']['id'].toString();

                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        prefs.setString('authToken', tokenFromResponse);
                        prefs.setString('name', nameFromResponse);
                        prefs.setString('email', emailFromResponse);
                        prefs.setString('phone', phoneFromResponse);
                        prefs.setString('id', id);
                        if (widget.comes) {
                          Navigator.pop(context);
                        } else {
                          /* Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => ServiceList()),
                          );*/
                        }
                        /*   } else {
                          ElegantNotification.error(
                            animationDuration:
                                const Duration(milliseconds: 600),
                            width: 360,
                            notificationPosition:
                                NotificationPosition.bottomCenter,
                            animation: AnimationType.fromBottom,
                            title: Text('Error'),
                            description: Text(
                                'Échec de la connexion authentifier par votre login et mot de passe'),
                            onDismiss: () {},
                          ).show(context);
                        }*/
                      } else {
                        ElegantNotification.error(
                          animationDuration: const Duration(milliseconds: 600),
                          width: 360,
                          position: Alignment.bottomCenter,
                          animation: AnimationType.fromBottom,
                          title: Text('Error'),
                          description: Text(response.body),
                          onDismiss: () {},
                        ).show(context);
                      }
                    } catch (error) {
                      print("sssssssssssssssssssssssssssssssssssssss" +
                          error.toString());
                      ElegantNotification.error(
                        animationDuration: const Duration(milliseconds: 600),
                        width: 360,
                        position: Alignment.bottomCenter,
                        animation: AnimationType.fromBottom,
                        title: Text('Error'),
                        description: Text(
                            'Échec de la connexion authentifier par votre login et mot de passe'),
                        onDismiss: () {},
                      ).show(context);
                    }
                  },
                  style: ButtonStyle(
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'lib/assets/download-removebg-preview (26).png', // Add the path to your Google icon
                        height: 24,
                        width: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        translate('Sign in with Google', AllArabic, AllEnglish),
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: size.height * 0.03,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                    simpleUIController.isObscure.value = true;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SignUpView(comes: false)),
                    );
                  },
                  child: RichText(
                    text: TextSpan(
                      text: translate(
                          "Vous n'avez pas de compte ?", AllArabic, AllEnglish),
                      style: TextStyle(fontSize: 16, color: Colors.black),
                      children: [
                        TextSpan(
                          text: translate("Inscription", AllArabic, AllEnglish),
                          style: TextStyle(
                            fontSize: 16,
                            color: MainColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
