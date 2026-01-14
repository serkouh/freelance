import 'dart:convert';

import 'package:aircub/prestatire_screens/P_profile.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:aircub/transition/LoginTR.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toggle_switch/toggle_switch.dart';

import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:lite_rolling_switch/lite_rolling_switch.dart';

class SimpleUIController {
  ValueNotifier<bool> isObscure = ValueNotifier<bool>(true);

  void isObscureActive() {
    isObscure.value = !isObscure.value;
  }
}

class LoginView extends StatefulWidget {
  bool comes;
  LoginView({Key? key, required this.comes}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController nameController =
      TextEditingController(); // text: "kaoutarboudouft2@gmail.com"
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController =
      TextEditingController(); // text: "password"
  bool rememberMe = false;
  final _formKey = GlobalKey<FormState>();
  bool client = true;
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
  String tel = '';
  String email = '';
  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    print(_prefs.getString('selectedLanguage'));
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      print(selectedLanguage);
    });
  }

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    SimpleUIController simpleUIController = SimpleUIController();
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: SafeArea(
        child: Scaffold(
          floatingActionButtonLocation: selectedLanguage == "Arabic"
              ? FloatingActionButtonLocation.endDocked
              : FloatingActionButtonLocation.centerDocked,
          floatingActionButton: selectedLanguage == "Arabic"
              ? GestureDetector(
                  onTap: () {
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                    simpleUIController.isObscure.value = true;
                    if (widget.comes) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyHomePage()),
                      );
                    }
                  },
                  child: Container(
                    width: 50,
                    padding: EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    margin: EdgeInsets.only(
                      bottom: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFF005187),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_off,
                          color: Colors.white,
                        ),
                        /* SizedBox(width: 8),
                        Text(
                          (selectedLanguage == "English"
                              ? translate(
                                  "Connexion en tant qu'invité", AllEnglish)
                              : selectedLanguage == "Arabic"
                                  ? translate(
                                      "Connexion en tant qu'invité", AllArabic)
                                  : "Connexion en tant qu'invité" + " ->"),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),*/
                      ],
                    ),
                  ),
                )
              : GestureDetector(
                  onTap: () {
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                    simpleUIController.isObscure.value = true;
                    if (widget.comes) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyHomePage()),
                      );
                    }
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
                      color: Color(0xFF005187),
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
                          (selectedLanguage == "English"
                              ? translate(
                                  "Connexion en tant qu'invité", AllEnglish)
                              : selectedLanguage == "Arabic"
                                  ? translate(
                                      "Connexion en tant qu'invité", AllArabic)
                                  : "Connexion en tant qu'invité" + " ->"),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
              color:
                  const Color(0xFF005187), // Replace with your background color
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
                      "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
                      width: MediaQuery.of(context).size.width * 0.5,
                      fit: BoxFit.fitWidth,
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
                height: size.height * 0.17,
                width: size.width,
                decoration: const BoxDecoration(
                  // color: Color(0xFF005187),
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
                      "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
                      width: MediaQuery.of(context).size.width * 0.5,
                      fit: BoxFit.cover,
                      color: Color(0xFF005187),
                    ),
                  ),
                ),
              ),
        Center(
            child: Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text(
            selectedLanguage == "English"
                ? translate('Se connecter', login_english)
                : selectedLanguage == "Arabic"
                    ? translate('Se connecter', login_arabic)
                    : 'Se connecter',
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
            selectedLanguage == "English"
                ? translate(
                    'Connectez-vous pour continuer sur Aircub', login_english)
                : selectedLanguage == "Arabic"
                    ? translate('Connectez-vous pour continuer sur Aircub',
                        login_arabic)
                    : 'Connectez-vous pour continuer sur Aircub',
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
                    hintText: selectedLanguage == "English"
                        ? translate("Nom d'utilisateur ou Gmail", login_english)
                        : selectedLanguage == "Arabic"
                            ? translate(
                                "Nom d'utilisateur ou Gmail", login_arabic)
                            : "Nom d'utilisateur ou Gmail",
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    } else if (value.length < 2) {
                      return 'At least enter 2 characters';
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
                    hintText: selectedLanguage == "English"
                        ? translate('Mot de passe', login_english)
                        : selectedLanguage == "Arabic"
                            ? translate('Mot de passe', login_arabic)
                            : 'Mot de passe',
                    contentPadding: const EdgeInsets.all(16),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    } else if (value.length < 3) {
                      return 'At least enter 3 characters';
                    }
                    return null;
                  },
                ),

                /*  Row(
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
                      selectedLanguage == "English"
                          ? translate('Se souvenir de moi', login_english)
                          : selectedLanguage == "Arabic"
                              ? translate('Se souvenir de moi', login_arabic)
                              : 'Se souvenir de moi',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),*/
                SizedBox(
                  height: size.height * 0.01,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Implement logic for "Forgot Password"
                      },
                      child: Text(
                        selectedLanguage == "English"
                            ? translate('Mot de passe oublié ?', login_english)
                            : selectedLanguage == "Arabic"
                                ? translate(
                                    'Mot de passe oublié ?', login_arabic)
                                : 'Mot de passe oublié ?',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF005187),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: size.height * 0.03,
                ),
                ToggleSwitch(
                  minWidth: 120,
                  minHeight: 40,
                  cornerRadius: 20,
                  activeBgColor: [Color(0xFF005187)],
                  inactiveBgColor: Color.fromARGB(255, 157, 204, 235),
                  activeFgColor: Colors.white,
                  inactiveFgColor: Colors.white,
                  initialLabelIndex: client ? 0 : 1,
                  labels: [
                    selectedLanguage == "English"
                        ? translate('Client', AllEnglish)
                        : selectedLanguage == "Arabic"
                            ? translate('Client', AllArabic)
                            : 'Client',
                    selectedLanguage == "English"
                        ? translate('Prestataire', AllEnglish)
                        : selectedLanguage == "Arabic"
                            ? translate('Prestataire', AllArabic)
                            : 'Prestataire',
                  ],
                  icons: [Icons.person, Icons.business],
                  onToggle: (index) {
                    setState(() {
                      client = index == 0 ? true : false;
                    });
                  },
                ),
                SizedBox(
                  width: 10,
                  height: 15,
                ),
                Container(
                  width: MediaQuery.of(context).size.width - 100,
                  height: 40,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all(const Color(0xFF005187)),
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
                        /*  Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyHomePage()),
                      );*/
                        String apiUrl = "https://app.aircub.ma/api/login";
                        if (client == false) {
                          apiUrl = "https://app.aircub.ma/api/login-seller";
                        }
                        Map<String, String> body;

                        body = {
                          "email": nameController.text,
                          "password": passwordController.text,
                        };
                        body.forEach((key, value) {
                          print('$key: $value');
                        });
                        try {
                          var response = await http.post(Uri.parse(apiUrl),
                              body: jsonEncode(body),
                              headers: {"Content-Type": "application/json"});
                          // Process the response

                          print(response.statusCode);
                          print(response.body);
                          if (response.statusCode == 200 ||
                              response.statusCode == 201) {
                            print(response.body);
                            final Map<String, dynamic> data =
                                json.decode(response.body);
                            List<dynamic> mediaList =
                                data['user']['media'] as List<dynamic>;
                            String mainImage =
                                'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';
                            for (var media in mediaList) {
                              if (media['collection_name'] == 'profile') {
                                mainImage = media['original_url'];
                                break;
                              }
                            }

                            String Roles = data['user']['roles']
                                .map((role) => role['name'])
                                .join(' , ');
                            String? Image = data['token'];
                            String? tokenFromResponse = data['token'];
                            String? nameFromResponse =
                                data['user']['firstname'];
                            String? prenameFromResponse =
                                data['user']['lastname'];
                            String? emailFromResponse = data['user']['email'];
                            String? phoneFromResponse = data['user']['tel'];
                            String? City = data['user']['city'];
                            String? Cityid =
                                data['user']['ville_id'].toString();

                            String? AdressFromResponse =
                                data['user']['adresse'];
                            String? ZipFromResponse = data['user']['zip'];
                            String? id = data['user']['id'].toString();
                            print(tokenFromResponse);
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            if (tokenFromResponse != null) {
                              prefs.setString('authToken', tokenFromResponse);
                            }

                            if (nameFromResponse != null) {
                              prefs.setString('firstname', nameFromResponse);
                            }

                            if (prenameFromResponse != null) {
                              prefs.setString('lastname', prenameFromResponse);
                            }

                            if (emailFromResponse != null) {
                              prefs.setString('email', emailFromResponse);
                            }

                            if (phoneFromResponse != null) {
                              prefs.setString('phone', phoneFromResponse);
                            }

                            if (id != null) {
                              prefs.setString('id', id);
                            }

                            if (passwordController.text != '') {
                              prefs.setString(
                                  'password', passwordController.text);
                            }

                            if (AdressFromResponse != null) {
                              prefs.setString('adresse', AdressFromResponse);
                            }

                            if (ZipFromResponse != null) {
                              prefs.setString('zip', ZipFromResponse);
                            }

                            if (City != null) {
                              prefs.setString('city', City);
                            }

                            if (Cityid != 'null') {
                              prefs.setString('cityid', Cityid);
                            }

                            print("++++++++++++++++++++++++++++++++++++++++");
                            print(Cityid);
                            print("++++++++++++++++++++++++++++++++++++++++");
                            print(mainImage);
                            prefs.setString('image', mainImage);

                            prefs.setString('roles', Roles);
                            if (client == false) {
                              if (Roles.contains("User_Prestataire")) {
                                if (widget.comes) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => MyHomePage()),
                                  );
                                }
                              } else {
                                if (widget.comes) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            PrestataireHomepage()),
                                  );
                                }
                              }
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MyHomePage()),
                              );
                            }
                          } else {
                            ElegantNotification.error(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              notificationPosition:
                                  NotificationPosition.bottomCenter,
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
                      selectedLanguage == "English"
                          ? translate('Connexion', login_english)
                          : selectedLanguage == "Arabic"
                              ? translate('Connexion', login_arabic)
                              : 'Connexion',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                SizedBox(
                  width: 10,
                  height: 15,
                ),
                /* ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all(const Color(0xFF005187)),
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
                      /*  Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyHomePage()),
                      );*/
                      String apiUrl = "https://app.aircub.ma/api/login-seller";

                      Map<String, String> body;

                      body = {
                        "email": nameController.text,
                        "password": passwordController.text,
                      };
                      body.forEach((key, value) {
                        print('$key: $value');
                      });
                      try {
                        var response = await http.post(Uri.parse(apiUrl),
                            body: jsonEncode(body),
                            headers: {"Content-Type": "application/json"});
                        // Process the response

                        print(response.statusCode);
                        print(response.body);
                        if (response.statusCode == 200 ||
                            response.statusCode == 201) {
                          final Map<String, dynamic> data =
                              json.decode(response.body);
                          List<dynamic> mediaList =
                              data['user']['media'] as List<dynamic>;

                          String mainImage = mediaList.isNotEmpty
                              ? mediaList[0]['original_url']
                              : 'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';
                          String Roles = data['user']['roles']
                              .map((role) => role['name'])
                              .join(' , ');
                          String? Image = data['token'];
                          String? tokenFromResponse = data['token'];
                          String? nameFromResponse = data['user']['firstname'];
                          String? prenameFromResponse =
                              data['user']['lastname'];
                          String? emailFromResponse = data['user']['email'];
                          String? phoneFromResponse = data['user']['tel'];
                          String? City = data['user']['city'];
                          String? AdressFromResponse = data['user']['adresse'];
                          String? ZipFromResponse = data['user']['zip'];
                          String? id = data['user']['id'].toString();
                          print(tokenFromResponse);
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          if (tokenFromResponse != null) {
                            prefs.setString('authToken', tokenFromResponse);
                          }

                          if (nameFromResponse != null) {
                            prefs.setString('firstname', nameFromResponse);
                          }

                          if (prenameFromResponse != null) {
                            prefs.setString('lastname', prenameFromResponse);
                          }

                          if (emailFromResponse != null) {
                            prefs.setString('email', emailFromResponse);
                          }

                          if (phoneFromResponse != null) {
                            prefs.setString('phone', phoneFromResponse);
                          }

                          if (id != null) {
                            prefs.setString('id', id);
                          }

                          if (passwordController.text != '') {
                            prefs.setString(
                                'password', passwordController.text);
                          }

                          if (AdressFromResponse != null) {
                            prefs.setString('adresse', AdressFromResponse);
                          }

                          if (ZipFromResponse != null) {
                            prefs.setString('zip', ZipFromResponse);
                          }

                          if (City != null) {
                            prefs.setString('city', City);
                          }

                          prefs.setString('image', mainImage);

                          prefs.setString('roles', Roles);

                          if (Roles.contains("User_Prestataire") ||
                              Roles.contains("Client")) {
                            if (widget.comes) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MyHomePage()),
                              );
                            }
                          } else {
                            if (widget.comes) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MyHomePage()),
                              );
                            }
                          }
                        } else {
                          ElegantNotification.error(
                            animationDuration:
                                const Duration(milliseconds: 600),
                            width: 360,
                            notificationPosition:
                                NotificationPosition.bottomCenter,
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
                    selectedLanguage == "English"
                        ? translate('Connexion Prestataire', login_english)
                        : selectedLanguage == "Arabic"
                            ? translate('Connexion Prestataire', login_arabic)
                            : 'Connexion Prestataire',
                    style: TextStyle(fontSize: 18),
                  ),
                ),*/

                OutlinedButton(
                  onPressed: () async {
                    try {
                      String name = "Unknown";
                      String email = "Unknown";
                      String toekn = "Unknown";
                      GoogleSignInAccount? account =
                          await GoogleSignIn().signIn();
                      String access = '';
                      String id = '';
                      print(account);
                      if (account != null) {
                        name = account.displayName ?? "Unknown";
                        email = account.email;
                        id = account.id.toString();
                        GoogleSignInAuthentication googleSignInAuthentication =
                            await account.authentication;
                        toekn = googleSignInAuthentication.serverAuthCode ??
                            "Unknown";
                        print(
                            "Server Auth Code: ${googleSignInAuthentication.serverAuthCode}");

                        print(
                            "Access Token: ${googleSignInAuthentication.accessToken}");
                        access =
                            googleSignInAuthentication.accessToken.toString();
                        print(
                            "ID Token: ${googleSignInAuthentication.idToken}");

                        print(
                            "Hash Code: ${googleSignInAuthentication.hashCode}");
                      }

                      String apiUrl =
                          "https://app.aircub.ma/api/login-mobile/google";

                      Map<String, String> body = {
                        "name": name,
                        "email": email,
                        "google_id": id,
                      };

                      var response = await http.post(Uri.parse(apiUrl),
                          body: jsonEncode(body),
                          headers: {"Content-Type": "application/json"});

                      print(response.body);
                      print(response.statusCode);
                      if (response.statusCode == 403) {
                        showbanndialog();
                        return;
                      } else if (response.statusCode == 200 ||
                          response.statusCode == 201) {
                        final Map<String, dynamic> data =
                            json.decode(response.body);
                        List<dynamic> mediaList =
                            data['user']['media'] as List<dynamic>;

                        String mainImage = mediaList.isNotEmpty
                            ? mediaList[0]['original_url']
                            : 'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png';
                        String Roles = data['user']['roles']
                            .map((role) => role['name'])
                            .join(' , ');
                        String? Image = data['token'];
                        String? tokenFromResponse = data['token'];
                        String? nameFromResponse = data['user']['firstname'];
                        String? prenameFromResponse = data['user']['lastname'];
                        String? emailFromResponse = data['user']['email'];
                        String? phoneFromResponse = data['user']['tel'];
                        String? City = data['user']['city'];
                        String? Cityid = data['user']['ville_id'].toString();
                        String? AdressFromResponse = data['user']['adresse'];
                        String? ZipFromResponse = data['user']['zip'];
                        String? id = data['user']['id'].toString();
                        print(tokenFromResponse);
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        if (tokenFromResponse != null) {
                          prefs.setString('authToken', tokenFromResponse);
                        }

                        if (nameFromResponse != null) {
                          prefs.setString('firstname', nameFromResponse);
                        }

                        if (prenameFromResponse != null) {
                          prefs.setString('lastname', prenameFromResponse);
                        }

                        if (emailFromResponse != null) {
                          prefs.setString('email', emailFromResponse);
                        }

                        if (phoneFromResponse != null) {
                          prefs.setString('phone', phoneFromResponse);
                        }

                        if (id != null) {
                          prefs.setString('id', id);
                        }

                        if (passwordController.text != '') {
                          prefs.setString('password', passwordController.text);
                        }

                        if (AdressFromResponse != null) {
                          prefs.setString('adresse', AdressFromResponse);
                        }

                        if (ZipFromResponse != null) {
                          prefs.setString('zip', ZipFromResponse);
                        }

                        if (City != null) {
                          prefs.setString('city', City);
                        }

                        if (Cityid != 'null') {
                          prefs.setString('cityid', Cityid);
                        }

                        prefs.setString('image',
                            "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png");

                        prefs.setString('roles', Roles);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => MyHomePage()),
                        );
                      } else {
                        ElegantNotification.error(
                          animationDuration: const Duration(milliseconds: 600),
                          width: 360,
                          notificationPosition:
                              NotificationPosition.bottomCenter,
                          animation: AnimationType.fromBottom,
                          title: Text('Error'),
                          description: Text(
                              'Échec de la connexion authentifier par votre login et mot de passe'),
                          onDismiss: () {},
                        ).show(context);
                      }
                    } catch (error) {
                      print(
                          "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr" +
                              error.toString());
                      ElegantNotification.error(
                        animationDuration: const Duration(milliseconds: 600),
                        width: 360,
                        notificationPosition: NotificationPosition.bottomCenter,
                        animation: AnimationType.fromBottom,
                        title: Text('Error'),
                        description: Text(error.toString()),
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
                        'assets/download-removebg-preview (26).png', // Add the path to your Google icon
                        height: 24,
                        width: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        selectedLanguage == "English"
                            ? translate('Sign in with Google', login_english)
                            : selectedLanguage == "Arabic"
                                ? translate('Sign in with Google', login_arabic)
                                : 'Sign in with Google',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                GestureDetector(
                  onTap: () {
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                    simpleUIController.isObscure.value = true;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SignUpView(comes: false)),
                    );
                  },
                  child: RichText(
                    text: TextSpan(
                      text: selectedLanguage == "English"
                          ? translate(
                              "Vous n'avez pas de compte ?", login_english)
                          : selectedLanguage == "Arabic"
                              ? translate(
                                  "Vous n'avez pas de compte ?", login_arabic)
                              : "Vous n'avez pas de compte ?",
                      style: TextStyle(fontSize: 16, color: Colors.black),
                      children: [
                        TextSpan(
                          text: selectedLanguage == "English"
                              ? translate("Inscription", login_english)
                              : selectedLanguage == "Arabic"
                                  ? translate("Inscription", login_arabic)
                                  : "Inscription",
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF005187),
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

  void showbanndialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: Colors.red, // Changed to indicate a warning/ban
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning, // Changed to warning icon
                size: 50,
                color: Colors.white,
              ),
              SizedBox(height: 10),
              Text(
                "Votre compte est banni pour violation des règles.", // French ban text
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                "Merci d'avoir attendu plus longtemps",
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  primary: Colors.white, // background color
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.red, // Changed to indicate a warning/ban
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
