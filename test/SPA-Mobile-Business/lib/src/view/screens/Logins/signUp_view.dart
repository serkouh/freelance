import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Logins/subscription_packs.dart';
import 'package:spabuisiness/src/view/screens/Logins/verify_email.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

import 'login_view.dart';

// ignore: must_be_immutable
class SignUpView extends StatefulWidget {
  bool comes;
  SignUpView({Key? key, required this.comes}) : super(key: key);

  @override
  _SignUpViewState createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  bool acceptConditions = false;
  final _formKey = GlobalKey<FormState>();
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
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
  void initState() {
    super.initState();
    _loadLanguage();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 600) {
                return _buildLargeScreen(size);
              } else {
                return _buildSmallScreen(size);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLargeScreen(Size size) {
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
          child: _buildMainBody(size),
        ),
      ],
    );
  }

  Widget _buildSmallScreen(Size size) {
    return Center(
      child: _buildMainBody(size),
    );
  }

  Widget _buildMainBody(Size size) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: size.height * 0.2,
            width: size.width,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(15.0),
                bottomRight: Radius.circular(15.0),
              ),
              boxShadow: [
                // Your shadow configuration here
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
                translate('S\'inscrire', AllArabic, AllEnglish),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(
            height: 5,
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.only(left: 20.0),
              child: Text(
                translate(
                    'Créez un compte pour commencer', AllArabic, AllEnglish),
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(30.0, 3.0, 30.0, 10.0),
            margin: EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: MainColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: MainColor,
                ),
                top: BorderSide(
                  color: MainColor,
                ),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.warning_outlined,
                  size: 30,
                ),
                SizedBox(height: 5.0),
                Text(
                  "Veuillez procéder à l'inscription uniquement si vous êtes propriétaire ou gestionnaire d'un SPA."
                      .tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0,
                    color: Colors.grey[600],
                  ),
                ),
              ],
              // added for no reason
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.person),
                      hintText: translate('Nom complet', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    controller: nameController,
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 6) {
                        return 'Veuillez entrer votre nom complet';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  TextFormField(
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.phone),
                      hintText: translate('Téléphone', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    controller: phoneController,
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 8) {
                        return 'Veuillez entrer votre numéro de téléphone';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  TextFormField(
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.email),
                      hintText: translate('Email', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 6) {
                        return 'Veuillez entrer votre adresse e-mail';
                      } else if (!value.contains('@')) {
                        return 'Veuillez entrer une adresse e-mail valide';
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
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.lock),
                      hintText:
                          translate('Mot de passe', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 6) {
                        return 'Veuillez entrer un mot de passe';
                      } else if (value.length < 7) {
                        return 'Veuillez entrer au moins 6 caractères';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  TextFormField(
                    style: const TextStyle(fontSize: 16),
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.lock),
                      hintText: translate(
                          'Confirmer le mot de passe', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 6) {
                        return 'Veuillez confirmer votre mot de passe';
                      } else if (value != passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: acceptConditions,
                        onChanged: (value) {
                          setState(() {
                            acceptConditions = value!;
                          });
                        },
                      ),
                      Text(
                        translate(
                            'J\'accepte les conditions', AllArabic, AllEnglish),
                        style: TextStyle(fontSize: 16),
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
                        await save_user();
                      }
                    },
                    child: Text(
                      translate('S\'inscrire', AllArabic, AllEnglish),
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  /* OutlinedButton(
                  onPressed: () {
                    // Implement Google authentication logic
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
                        'lib/assets/download-removebg-preview (26).png',
                        height: 24,
                        width: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        selectedLanguage == "English"
                            ? translate(
                                'S\'inscrire avec Google', AllArabic , AllEnglish)
                            : selectedLanguage == "Arabic"
                                ? translate(
                                    'S\'inscrire avec Google', signup_arabic)
                                : 'S\'inscrire avec Google',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),*/
                  SizedBox(
                    height: size.height * 0.03,
                  ),
                  Center(
                      child: GestureDetector(
                    onTap: () async {
                      // Navigator.pop(context);
                      nameController.clear();
                      phoneController.clear();
                      emailController.clear();
                      passwordController.clear();
                      confirmPasswordController.clear();
                      _formKey.currentState?.reset();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LoginView(comes: false)),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: translate(
                            'Déjà un compte ?', AllArabic, AllEnglish),
                        style: TextStyle(fontSize: 16, color: Colors.black),
                        children: [
                          TextSpan(
                            text: " ",
                            style: TextStyle(
                              fontSize: 16,
                              color: MainColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: translate(
                                "Se connecter", AllArabic, AllEnglish),
                            style: TextStyle(
                              fontSize: 16,
                              color: MainColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                  const SizedBox(
                    height: 20,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> save_user() async {
    if (nameController.text.length > 5 &&
        phoneController.text.length > 8 &&
        passwordController.text.length > 6) {
      String? newName = nameController.text;
      String? Email = emailController.text;
      String? newPhone = phoneController.text;
      String? newPassword = passwordController.text;

      try {
        final response = await http.post(
          Uri.parse('$apiurl/api/auth/register'),
          body: {
            "name": newName,
            "phone": newPhone,
            "email": Email,
            "password": newPassword,
            "role": "Spa owner",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final Map<String, dynamic> data = json.decode(response.body);
          String tokenFromResponse = data['token'];
          String userRole = data['data']['role'];
          SharedPreferences prefs = await SharedPreferences.getInstance();
          print('Before saving to SharedPreferences:');
          print('authToken: $tokenFromResponse');
          print('name: $newName');
          print('email: $Email');
          print('phone: $newPhone');
          print('id: ${data['data']['id']}');
          print('password: $newPassword');
          prefs.setString('authToken', tokenFromResponse);
          prefs.setString('name', newName);
          prefs.setString('email', Email);
          prefs.setString('phone', newPhone);
          prefs.setString('userRole', "spa owner");

          prefs.setString('id', data['data']['id'].toString());
          prefs.setString('password', newPassword);
          print("API call successful");
          nameController.clear();
          phoneController.clear();
          emailController.clear();
          passwordController.clear();
          confirmPasswordController.clear();
          _formKey.currentState?.reset();
          if (widget.comes) {
            Navigator.pop(context);
          } else {
            /* if (data['data']['email_verified_at'] == null ||
                data['data']['email_verified_at'].toString().isEmpty) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => VerifyEmailScreen()),
                (route) => false,
              );
              return;
            }*/
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (context) => SubscriptionPacksScreen()),
              (route) => false,
            );
            // Navigator.pushAndRemoveUntil(
            //   context,
            //   MaterialPageRoute(builder: (context) => dashboard()),
            //   (route) => false,
            // );
          }
        } else {
          DevLogger.log(response.body);
          final errorMessage = await FuncHelpers.googleTranslate(
            jsonDecode(response.body)['errors']
                .values
                .map((e) => e[0])
                .toList()
                .join(' and '),
            ignoreFr: false,
          );
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text(errorMessage),
            onDismiss: () {},
          ).show(context);
        }
      } catch (e) {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text("Error during API call: $e"),
          onDismiss: () {},
        ).show(context);
        print("Error during API call: $e");
      }
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text('verify feilds codition'),
        onDismiss: () {},
      ).show(context);
    }
  }
}
