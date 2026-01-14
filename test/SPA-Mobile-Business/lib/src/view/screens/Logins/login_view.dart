import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Logins/signUp_view.dart';
import 'package:spabuisiness/src/view/screens/Logins/subscription_packs.dart';
import 'package:spabuisiness/src/view/screens/Logins/verify_email.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:url_launcher/url_launcher.dart';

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
  // TextEditingController nameController = TextEditingController(text: "elmliki.hicham@gmail.com");
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  // TextEditingController passwordController = TextEditingController(text: "password");
  bool rememberMe = false;
  final _formKey = GlobalKey<FormState>();
  bool isLoggingIn = false;
  String userRoleVal = 'owner';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    isLoggingIn = false;
    super.dispose();
  }

  bool see = false;
  // late SharedPreferences _prefs;
  // String selectedLanguage = '';

  // @override
  // void initState() {
  //   super.initState();
  //   _loadLanguage();
  // }

  // Future _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //   });
  //   print(selectedLanguage);
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  Future<List<SubscriptionPack>> _getSubscriptionPacks() async {
    List<SubscriptionPack> subscriptionPacks = [];
    try {
      final response = await http
          .get(Uri.parse('https://app.spabooking.pro/api/getSubscriptions'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);

        for (var item in jsonData) {
          subscriptionPacks.add(SubscriptionPack.fromJson(item));
        }
      } else {
        throw Exception(
            'Failed to load subscription packs: ${response.statusCode}');
      }
    } catch (e) {
      DevLogger.log('Failed to load subscription packs: $e');
    }
    return subscriptionPacks;
  }

  void _login({String role = "spa owner"}) async {
    if (_formKey.currentState!.validate()) {
      // Construct the API endpoint URL
      String apiUrl = "$apiurl/api/auth/login";

      Map<String, String> body;

      bool containsOnlyNumbersAndSymbols(String input) {
        return RegExp(r'^[0-9+\-]+$').hasMatch(input);
      }

      if (containsOnlyNumbersAndSymbols(nameController.text)) {
        body = {
          "phone_number": nameController.text.trim(),
          "password": passwordController.text.trim(),
        };
      } else {
        body = {
          "email": nameController.text.trim(),
          "password": passwordController.text.trim(),
        };
      }

      print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");
      try {
        setState(() {
          isLoggingIn = true;
        });
        var response = await http.post(Uri.parse(apiUrl),
            body: jsonEncode(body),
            headers: {"Content-Type": "application/json"});
        // Process the response

        print(response.statusCode);
        if (response.statusCode == 200 || response.statusCode == 201) {
          _formKey.currentState!.reset();
          final Map<String, dynamic> data = json.decode(response.body);
          if (data['data']['role'].toString().toLowerCase() ==
              role.toLowerCase()) {
            String tokenFromResponse = data['token'];
            DevLogger.log("Token: ${tokenFromResponse}");
            String userRole = data['data']['role'];
            String nameFromResponse = data['data']['name'];
            String emailFromResponse = data['data']['email'];
            String phoneFromResponse = data['data']['phone'];
            var subscriptionFromResponse = data['data']['subscription'];
            var emailVerificationTimeStampFromResponse =
                data['data']['email_verified_at'];
            String photo = '';

            String id = data['data']['id'].toString();

            SharedPreferences prefs = await SharedPreferences.getInstance();
            final authTokenSaved =
                await prefs.setString('authToken', tokenFromResponse);
            await prefs.setString('name', nameFromResponse);
            await prefs.setString('email', emailFromResponse);
            await prefs.setString('phone', phoneFromResponse);
            if (subscriptionFromResponse is String) {
              await prefs.setString('subscription', subscriptionFromResponse);
            } else {
              await prefs.setString(
                  'subscription', subscriptionFromResponse['label']);
              await Prefs.storeSubscriptionPack(
                  SubscriptionPack.fromJson(subscriptionFromResponse));
            }

            if (data.containsKey('data') &&
                data['data'] != null &&
                data['data'].containsKey('media') &&
                data['data']['media'] != null &&
                data['data']['media'].containsKey('original_url')) {
              photo = data['data']['media']['original_url'];
            }

            await prefs.setString('image', photo);
            await prefs.setString('id', id);
            await prefs.setString('userRole', userRole.toLowerCase());
            await prefs.setString('password', passwordController.text);
            DevLogger.log("user id: $id");
            DevLogger.log("auth token saved: $authTokenSaved");

            // see if user email is verified, of not, take them to verification screen
            /* if (emailVerificationTimeStampFromResponse == null ||
                emailVerificationTimeStampFromResponse.isEmpty) {
              if (isLoggingIn) isLoggingIn = false;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => VerifyEmailScreen()),
              );
              return;
            }*/

            // see if SPA OWNER user has a subscription if not, force them to select one
            if (role.toLowerCase() == 'spa owner' &&
                (subscriptionFromResponse.isEmpty ||
                    subscriptionFromResponse == 'not have subscription')) {
              if (isLoggingIn) isLoggingIn = false;
              final subPacks = await _getSubscriptionPacks();
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        SubscriptionPacksScreen(packs: subPacks)),
              );
              return;
            }

            if (widget.comes) {
              Navigator.pop(context);
            } else {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => dashboard()),
                (route) => false,
              );
            }
          } else {
            ElegantNotification.error(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              position: Alignment.bottomCenter,
              animation: AnimationType.fromBottom,
              title: Text('Error'.tr(context, listen: false)),
              description: Text(
                  "votre role n'est pas compatible".tr(context, listen: false)),
              onDismiss: () {},
            ).show(context);
          }
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: Text('Error'.tr(context, listen: false)),
            description: Text(
                'Échec de la connexion, identifiant ou mot de passe incorrect'
                    .tr(context, listen: false)),
            onDismiss: () {},
          ).show(context);
        }
      } catch (e) {
        DevLogger.log('Error during HTTP request: $e', cause: 'Login');
        // Handle the error
      }
    } else {}
    if (isLoggingIn)
      setState(() {
        isLoggingIn = false;
      });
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
        SizedBox(height: size.height * 0.02),
        Center(
            child: Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text(
            ('Se connecter').tr(context),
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
            ('Connectez-vous pour continuer sur SpaBookin').tr(context),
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
                    hintText: ("Nom d'utilisateur ou Gmail").tr(context),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Merci d'entrer un nom d'utilisateur"
                          .tr(context, listen: false);
                    } else if (value.length < 4) {
                      return "Entrez au moins 4 caractères"
                          .tr(context, listen: false);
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
                    hintText: ('Mot de passe').tr(context),
                    contentPadding: const EdgeInsets.all(16),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un mot de passe'
                          .tr(context, listen: false);
                    } else if (value.length < 7) {
                      return 'Le mot de passe doit comporter au moins 6 caractères'
                          .tr(context, listen: false);
                    }
                    return null;
                  },
                ),
                // SizedBox(
                //   height: size.height * 0.01,
                // ),

                SizedBox(
                  height: size.height * 0.02,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        launchUrl(Uri.parse(
                            "https://app.spabooking.pro/forgot-password"));
                      },
                      child: Text(
                        ('Mot de passe oublié ?').tr(context),
                        style: TextStyle(
                          fontSize: 16,
                          color: MainColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // SizedBox(
                //   height: size.height * 0.02,
                // ),
                // Row(
                //   children: [
                //     Checkbox(
                //       value: rememberMe, // Add a boolean variable for state management
                //       onChanged: (value) {
                //         // Implement logic for handling "Remember me"
                //         setState(() {
                //           rememberMe = value!;
                //         });
                //       },
                //     ),
                //     Text(
                //       translate('Se souvenir de moi', AllArabic, AllEnglish),
                //       style: TextStyle(fontSize: 16),
                //     ),
                //   ],
                // ),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MainColor.withOpacity(0.05),
                    border: Border.all(color: MainColor),
                    borderRadius: BorderRadius.all(
                      Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          ("Je suis un").tr(context),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                        child: RadioListTile<String>(
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 5.0, horizontal: 8.0),
                          value: 'owner',
                          groupValue: userRoleVal,
                          title: Text(("Propriétaire du SPA").tr(context)),
                          onChanged: (newValue) {
                            setState(() {
                              userRoleVal = newValue!;
                            });
                          },
                          selected: userRoleVal == 'owner',
                        ),
                      ),
                      SizedBox(
                        height: 50,
                        child: RadioListTile<String>(
                          value: 'staff',
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 5.0, horizontal: 8.0),
                          groupValue: userRoleVal,
                          title: Text(("Membre du personnel").tr(context)),
                          onChanged: (newValue) {
                            setState(() {
                              userRoleVal = newValue!;
                            });
                          },
                          selected: userRoleVal == 'staff',
                        ),
                      ),
                    ],
                  ),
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
                  onPressed: isLoggingIn
                      ? null
                      : () => _login(
                          role: userRoleVal == 'owner' ? "spa owner" : 'staff'),
                  child: Text(
                    isLoggingIn
                        ? "Chargement...".tr(context)
                        : ('Connexion').tr(context),
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(height: 10),
                SizedBox(
                  height: size.height * 0.02,
                ),
                // OutlinedButton(
                //   onPressed: () async {
                //     try {
                //       String name = "Unknown";
                //       String email = "Unknown";
                //       GoogleSignInAccount? account = await GoogleSignIn().signIn();
                //       print(account);
                //       if (account != null) {
                //         name = account.displayName ?? "Unknown";
                //         email = account.email;
                //       }

                //       String apiUrl = "/api/loginWithGoogle";

                //       Map<String, String> body = {
                //         "name": name,
                //         "role": "Client",
                //         "email": email,
                //       };

                //       // Make the POST request
                //       var response = await http.post(Uri.parse(apiUrl), body: jsonEncode(body), headers: {"Content-Type": "application/json"});

                //       // Check the response status
                //       if (response.statusCode == 200 || response.statusCode == 201) {
                //         final Map<String, dynamic> data = json.decode(response.body);
                //         print('Token: ${data['token']}');
                //         print('Name: ${data['data']['name']}');
                //         print('Email: ${data['data']['email']}');
                //         print('Phone: ${data['data']['phone']}');
                //         print('ID: ${data['data']['id'].toString()}');
                //         String tokenFromResponse = data['token'].toString();
                //         String nameFromResponse = data['data']['name'].toString();
                //         String emailFromResponse = data['data']['email'].toString();
                //         String phoneFromResponse = data['data']['phone'].toString();
                //         String id = data['data']['id'].toString();

                //         SharedPreferences prefs = await SharedPreferences.getInstance();
                //         prefs.setString('authToken', tokenFromResponse);
                //         prefs.setString('name', nameFromResponse);
                //         prefs.setString('email', emailFromResponse);
                //         prefs.setString('phone', phoneFromResponse);
                //         prefs.setString('id', id);
                //         if (widget.comes) {
                //           Navigator.pop(context);
                //         } else {
                //           /* Navigator.pushReplacement(
                //             context,
                //             MaterialPageRoute(builder: (context) => ServiceList()),
                //           );*/
                //         }
                //         /*   } else {
                //           ElegantNotification.error(
                //             animationDuration:
                //                 const Duration(milliseconds: 600),
                //             width: 360,
                //             notificationPosition:
                //                 NotificationPosition.bottomCenter,
                //             animation: AnimationType.fromBottom,
                //             title: Text('Error'),
                //             description: Text(
                //                 'Échec de la connexion authentifier par votre login et mot de passe'),
                //             onDismiss: () {},
                //           ).show(context);
                //         }*/
                //       } else {
                //         ElegantNotification.error(
                //           animationDuration: const Duration(milliseconds: 600),
                //           width: 360,
                //           position: Alignment.bottomCenter,
                //           animation: AnimationType.fromBottom,
                //           title: Text('Error'),
                //           description: Text(response.body),
                //           onDismiss: () {},
                //         ).show(context);
                //       }
                //     } catch (error) {
                //       print("sssssssssssssssssssssssssssssssssssssss" + error.toString());
                //       ElegantNotification.error(
                //         animationDuration: const Duration(milliseconds: 600),
                //         width: 360,
                //         position: Alignment.bottomCenter,
                //         animation: AnimationType.fromBottom,
                //         title: Text('Error'),
                //         description: Text('Échec de la connexion authentifier par votre login et mot de passe'),
                //         onDismiss: () {},
                //       ).show(context);
                //     }
                //   },
                //   style: ButtonStyle(
                //     shape: MaterialStateProperty.all(
                //       RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(15),
                //       ),
                //     ),
                //   ),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.center,
                //     children: [
                //       Image.asset(
                //         'lib/assets/download-removebg-preview (26).png', // Add the path to your Google icon
                //         height: 24,
                //         width: 24,
                //       ),
                //       const SizedBox(width: 10),
                //       Text(
                //         translate('Sign in with Google', AllArabic, AllEnglish),
                //         style: TextStyle(fontSize: 16, color: Colors.black),
                //       ),
                //     ],
                //   ),
                // ),
                SizedBox(
                  height: size.height * 0.03,
                ),
                GestureDetector(
                  onTap: () {
                    // Navigator.pop(context);
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                    simpleUIController.isObscure.value = true;
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (context) => SignUpView(comes: false)),
                    // );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SignUpView(comes: false)),
                    );
                  },
                  child: RichText(
                    text: TextSpan(
                      text: ("Vous n'avez pas de compte ? ").tr(context),
                      style: TextStyle(fontSize: 16, color: Colors.black),
                      children: [
                        TextSpan(
                          text: ("Inscription").tr(context),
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
