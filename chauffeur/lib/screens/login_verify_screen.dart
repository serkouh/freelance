import 'dart:async';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/screens/entry.dart/jail_profile.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class LoginVerifyScreen extends StatefulWidget {
  String myClass;
  String phone;

  LoginVerifyScreen({Key? key, required this.myClass, required this.phone})
      : super(key: key);

  @override
  _LoginVerifyScreenState createState() => _LoginVerifyScreenState();
}

class _LoginVerifyScreenState extends State<LoginVerifyScreen> {
  int _seconds = 120;
  Timer? _timer;
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        setState(() {
          _seconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> _startCountdown() async {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        setState(() {
          _seconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
    widget.myClass = await ProfileHandler().SendNumber(widget.phone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resendCode() {
    setState(() {
      _seconds = 120;
    });
    _startCountdown();
    // TODO: Resend the code
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade50,
        elevation: 0,
        title: const Text('Vérification'),
        // back button
        leading: Container(
          margin: const EdgeInsets.all(5),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop();
            },
            color: const Color.fromRGBO(14, 114, 85, 1),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Entrez le code de vérification',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                height: 1.75,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Nous vous avons envoyé un code de vérification sur Whatsapp',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 280,
                child: PinCodeTextField(
                  autoFocus: true,
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  pinTheme: PinTheme(
                    fieldHeight: 50,
                    fieldWidth: 60,
                    activeFillColor: AppColors.primaryGreenDark,
                    inactiveFillColor: Colors.grey.shade200,
                    selectedFillColor: AppColors.primaryGreenDark,
                    inactiveColor: Colors.grey.shade200,
                    activeColor: AppColors.primaryGreenDark,
                    selectedColor: AppColors.primaryGreenDark,
                  ),
                  cursorColor: Colors.transparent,
                  appContext: context,
                  length: 4,
                  onChanged: (value) {
                    print(value);
                  },
                  onCompleted: (value) async {
                    if (widget.myClass == value) {
                      String result = await ProfileHandler()
                          .VerifyNumber(widget.phone, widget.myClass, value);
                      if (result == 'jail') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const jail_profile(),
                          ),
                        );
                      } else if (result == '') {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HomeScreen(
                              comesfromjail: false,
                            ),
                          ),
                          (Route<dynamic> route) => false,
                        );
                      } else if (result == 'Client') {
                        final snackBar = SnackBar(
                          /// need to set following properties for best effect of awesome_snackbar_content
                          elevation: 0,
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.transparent,
                          content: AwesomeSnackbarContent(
                            title: 'Error',
                            message:
                                "Ce compt est deja enregistre comme client",

                            /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
                            contentType: ContentType.failure,
                          ),
                        );

                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(snackBar);
                      } else {
                        final snackBar = SnackBar(
                          /// need to set following properties for best effect of awesome_snackbar_content
                          elevation: 0,
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.transparent,
                          content: AwesomeSnackbarContent(
                            title: 'Error',
                            message: result,

                            /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
                            contentType: ContentType.failure,
                          ),
                        );

                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(snackBar);
                      }
                    } else {
                      final snackBar = SnackBar(
                        /// need to set following properties for best effect of awesome_snackbar_content
                        elevation: 0,
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.transparent,
                        content: AwesomeSnackbarContent(
                          title: 'Error',
                          message: "Le code n'est pas correct",

                          /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
                          contentType: ContentType.failure,
                        ),
                      );

                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(snackBar);
                    }
                  },
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Text(
                  'Vous n\'avez pas reçu le code?  ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 4),
                _seconds > 0
                    ? Text(
                        '$_seconds s',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey,
                        ),
                      )
                    : TextButton(
                        onPressed: _resendCode,
                        style: ButtonStyle(
                          overlayColor:
                              MaterialStateProperty.all(Colors.green.shade50),
                        ),
                        child: const Text(
                          'Renvoyer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors
                                .green, // Adjust according to AppColors.primaryGreenDark
                          ),
                        ),
                      )
              ],
            )
          ],
        ),
      ),
    );
  }
}
