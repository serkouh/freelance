import 'dart:convert';

import 'package:aircub/prestatire_screens/P_profile.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:aircub/transition/LoginTR.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toggle_switch/toggle_switch.dart';

import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:lite_rolling_switch/lite_rolling_switch.dart';

class ForgotPasswordScreen extends StatefulWidget {
  ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  bool loading = false;
  bool emailSentWithSuccess = false;
  bool emailSentWithError = false;
  late TextEditingController _emailController;

  @override
  initState() {
    super.initState();
    _emailController = TextEditingController();
    _loadLanguage();
  }

  @override
  dispose() {
    super.dispose();
    _emailController.dispose();
  }

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    print(_prefs.getString('selectedLanguage'));
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      print(selectedLanguage);
    });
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

  requestEmailVerification(emailAddress) async {
    setState(() {
      loading = true;
    });
    try {
      var headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      final body = json.encode({"email": emailAddress});
      // final body = {"email": emailAddress};
      http.Response response = await http.post(
        Uri.parse('https://app.aircub.ma/api/password/reset'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final bool emailSent = jsonDecode(response.body)['status'] == 'success';
        if (emailSent) {
          ElegantNotification.success(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Succès'),
            description: Text(translate(
                "E-mail a été envoyée avec succès", AllArabic, AllEnglish)),
            onDismiss: () {},
          ).show(context);
          emailSentWithSuccess = true;
        }
      } else if (response.statusCode == 422) {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description:
              Text(translate("Cet email n'existe pas", AllArabic, AllEnglish)),
          onDismiss: () {},
        ).show(context);
        emailSentWithError = true;
      } else {
        DevLogger.log(response.reasonPhrase);
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(translate(
              "Une erreur inattendue s'est produite lors de l'envoi de l'e-mail",
              AllArabic,
              AllEnglish)),
          onDismiss: () {},
        ).show(context);
        emailSentWithError = true;
      }
    } catch (e) {
      DevLogger.log(e);
      emailSentWithError = true;
    }
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            translate('Réinitialiser le mot de passe', AllArabic, AllEnglish)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.email,
                  size: 100,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 20),
                Text(
                  translate(
                      'Réinitialiser le mot de passe', AllArabic, AllEnglish),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  translate(
                      "un lien de réinitialisation du mot de passe sera envoyé à votre adresse e-mail. veuillez entrer votre email ci-dessous:",
                      AllArabic,
                      AllEnglish),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(fontSize: 16),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.email),
                    hintText: translate("E-mail", AllArabic, AllEnglish),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return translate(
                          'Veuillez entrer votre email', AllArabic, AllEnglish);
                    }
                    if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                        .hasMatch(value!)) {
                      return translate('Veuillez entrer un email valide',
                          AllArabic, AllEnglish);
                    }
                    return null; // Return null if the input is valid
                  },
                ),
                SizedBox(height: 20),
                // if (emailSentWithSuccess)
                //   Text(
                //     translate("E-mail a été envoyée avec succès", AllArabic, AllEnglish),
                //     textAlign: TextAlign.center,
                //     style: TextStyle(
                //       color: Colors.green,
                //       fontWeight: FontWeight.bold,
                //     ),
                //   )
                // else if (emailSentWithError)
                //   Text(
                //     translate("Une erreur inattendue s'est produite lors de l'envoi de l'e-mail", AllArabic, AllEnglish),
                //     textAlign: TextAlign.center,
                //     style: TextStyle(
                //       color: Color.fromARGB(255, 255, 0, 0),
                //       fontWeight: FontWeight.bold,
                //     ),
                //   )
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all(const Color(0xFF005187)),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    minimumSize:
                        MaterialStateProperty.all(Size(double.infinity, 50)),
                  ),
                  onPressed: emailSentWithSuccess
                      ? null
                      : loading
                          ? null
                          : () async {
                              if (_formKey.currentState!.validate()) {
                                requestEmailVerification(
                                    _emailController.text.trim());
                              }
                            },
                  child: Text(
                    emailSentWithSuccess
                        ? translate("Email envoyé.", AllArabic, AllEnglish)
                        : loading
                            ? translate(
                                "Envoi en cours...", AllArabic, AllEnglish)
                            : translate("Réinitialiser le mot de passe",
                                AllArabic, AllEnglish),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
