import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import 'package:flutter/material.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({
    Key? key,
    required this.onSuccess,
    required this.emailUpdate,
    required this.passwordUpdate,
    required this.passwordConfirmation,
  }) : super(key: key);

  final Function(String) emailUpdate;
  final Function(String) passwordUpdate;
  final Function(String) passwordConfirmation;
  final Function(String email, String password) onSuccess;

  @override
  _RegisterFormState createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  String email = "";
  String password = "";
  String verifiedPassword = "";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFieldUI(
          GetValue: (value) {
            widget.emailUpdate(value);
            email = value;
          },
          hintText: 'Email',
          icon: Remix.mail_line,
        ),
        SizedBox(height: Spacing.base),
        TextFieldUI(
          GetValue: (value) {
            widget.passwordUpdate(value);
            password = value;
          },
          hintText: 'Mot de passe',
          icon: Remix.lock_line,
          suffixIcon: Icons.visibility_off,
          onSuffixIconPressed: () {},
        ),
        SizedBox(height: Spacing.base),
        TextFieldUI(
          GetValue: (value) {
            widget.passwordConfirmation(value);
            verifiedPassword = value;
          },
          hintText: 'Confirmer le mot de passe',
          icon: Remix.lock_line,
          suffixIcon: Icons.visibility_off,
          onSuffixIconPressed: () {},
        ),
        SizedBox(height: Spacing.extra),
        DefaultButton(
          text: 'Continuer',
          onPressed: () {
            handleSubmit();
          },
        ),
      ],
    );
  }

  void handleSubmit() {
    // Validate email field
    if (email.isEmpty) {
      print('Erreur: Champ email est vide');
      GeneralController()
          .ErrorNotif("Erreur", " Champ email est vide", context);
      return;
    }

    // Validate password field
    if (password.isEmpty) {
      print('Erreur: Champ mot de passe est vide');
      GeneralController()
          .ErrorNotif("Erreur", " Champ mot de passe est vide", context);
      return;
    } else if (password.length < 8) {
      print('Erreur: Mot de passe doit contenir au moins 8 caractères');
      GeneralController().ErrorNotif("Erreur",
          "Mot de passe doit contenir au moins 8 caractères", context);
      return;
    }

    // Validate password confirmation
    if (verifiedPassword.isEmpty) {
      print('Erreur: Champ de confirmation de mot de passe est vide');
      GeneralController().ErrorNotif(
          "Erreur", "Champ de confirmation de mot de passe est vide", context);
      return;
    } else if (verifiedPassword != password) {
      print('Erreur: Les mots de passe ne correspondent pas');
      GeneralController().ErrorNotif(
          "Erreur", "Les mots de passe ne correspondent pas", context);
      return;
    }

    widget.onSuccess(email, password);
  }
}
