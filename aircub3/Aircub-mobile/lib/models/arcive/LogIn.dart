import 'package:flutter/material.dart';
import '../../screens/login_view.dart';
import '../../screens/signUp_view.dart';

void notLoggedIn(BuildContext context, String selectedLanguage) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        elevation: 0.0,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/access-control-system-abstract-concept_335657-3180-Photoroom.png-Photoroom.png',
                width: 150,
                height: 150,
              ),
              SizedBox(height: 20),
              Text(
                selectedLanguage == "English"
                    ? "You are not signed in!"
                    : selectedLanguage == "Arabic"
                        ? "أنت غير مسجل الدخول!"
                        : "Vous n'êtes pas connecté!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoginView(comes: true),
                        ),
                      );
                    },
                    icon: Icon(Icons.login),
                    label: Text(
                      selectedLanguage == "English"
                          ? "Sign In"
                          : selectedLanguage == "Arabic"
                              ? "تسجيل الدخول"
                              : "Connexion",
                      style: TextStyle(fontSize: 12), // Reduced font size
                    ),
                    style: ElevatedButton.styleFrom(
                      primary: Color(0xFF005187),
                      padding: EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16), // Smaller padding
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15), // Smaller border radius
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SignUpView(comes: true),
                        ),
                      );
                    },
                    icon: Icon(Icons.person_add),
                    label: Text(
                      selectedLanguage == "English"
                          ? "Sign Up"
                          : selectedLanguage == "Arabic"
                              ? "التسجيل"
                              : "S'inscrire",
                      style: TextStyle(fontSize: 12), // Reduced font size
                    ),
                    style: ElevatedButton.styleFrom(
                      primary: Color(0xFF005187),
                      padding: EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16), // Smaller padding
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15), // Smaller border radius
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
