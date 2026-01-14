import 'dart:async';
import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/view/screens/Logins/login_view.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({Key? key}) : super(key: key);

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool isSending = false;
  int resendDelay = 120; // 2 minutes
  int counter = 0;
  late Timer _timer;

  void startTimer() {
    counter = resendDelay;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (counter > 0) {
          counter--;
        } else {
          _timer.cancel();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    sendEmail();
  }

  void sendEmail() async {
    final _prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
    };

    var body = json.encode({
      "user_id": _prefs.getString('id'),
    });

    try {
      setState(() {
        isSending = true;
      });
      var response = await http.post(
        Uri.parse('https://app.spabooking.pro/api/SendEmailFromMobile'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Succès'),
          description: Text(
              "e-mail a été envoyée avec succès".tr(context, listen: false)),
          onDismiss: () {},
        ).show(context);
      } else {
        print('Failed to send email: ${response.reasonPhrase}');
        throw "Error";
      }
    } catch (e) {
      print('Error sending email: $e');

      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(
          "Une erreur inattendue s'est produite lors de l'envoi de l'e-mail de verification"
              .tr(context, listen: false),
        ),
        onDismiss: () {},
      ).show(context);
    }
    setState(() {
      isSending = false;
      startTimer(); // Restart the timer after sending the email
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Spacer(),
            Icon(Icons.alternate_email_rounded, size: 80),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text("Vérification de l'E-mail",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                "Nous vous avons envoyé un e-mail contenant un lien de vérification pour votre compte. Veuillez vérifier votre boîte e-mail, y compris le dossier spam, et cliquer sur le bouton 'Vérifier mon compte' pour activer le compte.",
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 40),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.65,
              child: ElevatedButton(
                onPressed: isSending ? null : (counter == 0 ? sendEmail : null),
                child: Text(
                  (isSending
                      ? "Chargement..."
                      : (counter == 0
                          ? "Renvoyer l'e-mail de vérification"
                          : "Attendre $counter secondes")),
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 10),
            Center(
              child: GestureDetector(
                onTap: () async {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => LoginView(comes: false)),
                  );
                },
                child: Text(
                  "Se connecter",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }
}
