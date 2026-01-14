import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/screens/login_verify_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:chauffeur/theme/app_colors.dart';

class LoginPhoneScreen extends StatefulWidget {
  const LoginPhoneScreen({super.key});

  @override
  State<LoginPhoneScreen> createState() => _LoginPhoneScreenState();
}

class _LoginPhoneScreenState extends State<LoginPhoneScreen> {
  String phoneText = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade50,
        elevation: 0,
        title: const Text('Connexion'),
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
              'Entrez votre numéro de téléphone',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                height: 1.75,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Nous vous enverrons un code de vérification pour vérifier votre numéro de téléphone',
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
                  contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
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
                    phoneText = phone.countryCode +
                        (phone.number[0] == '0'
                            ? phone.number.substring(1)
                            : phone.number);
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (validatePhone(phoneText)) {
                          String result =
                              await ProfileHandler().SendNumber(phoneText);
                          if (result.length == 4) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LoginVerifyScreen(
                                    myClass: result, phone: phoneText),
                              ),
                            );
                          } else {
                            final snackBar = SnackBar(
                              /// need to set following properties for best effect of awesome_snackbar_content
                              elevation: 0,
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.transparent,
                              content: AwesomeSnackbarContent(
                                title: 'Error',
                                message: "Numero de telephone n'est pas valide",

                                /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
                                contentType: ContentType.success,
                              ),
                            );

                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(snackBar);
                          }
                        }
                      },
                      style: ButtonStyle(
                        padding: MaterialStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                        ),
                        backgroundColor: MaterialStateProperty.all(
                          validatePhone(phoneText)
                              ? AppColors.primaryGreenDark
                              : Colors.grey.shade400,
                        ),
                        foregroundColor: MaterialStateProperty.all(
                          Colors.white,
                        ),
                        textStyle: MaterialStateProperty.all(
                          const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Continuer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // phone validation
  bool validatePhone(String phone) {
    if (phone.isEmpty) {
      return false;
    } else if (phone.length < 11) {
      return false;
    }
    return true;
  }
}
