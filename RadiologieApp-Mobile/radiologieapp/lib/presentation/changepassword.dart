import 'package:radiologieapp/backend/AuthController.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';

import 'package:flutter/material.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:remixicon/remixicon.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.symmetric(
                  vertical: Paddings.base,
                ),
                child: Column(
                  children: [
                    /*  _buildEditImageProfile(),
                    Divider(
                      color: AppColors.primaryGray,
                      height: Spacing.doubleExtraLarge,
                    ),*/
                    _buildEditProfileForm(),
                  ],
                ),
              ),
            ),
          ),
          _buildSubmitBtn(),
        ],
      ),
    );
  }

  Widget _buildSubmitBtn() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryWhite,
        border: const Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlack.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Spacing.large,
      ),
      child: DefaultButton(
        text: 'Enregistrer',
        onPressed: () {
          _validatePasswords();
        },
      ),
    );
  }

  Widget _buildEditProfileForm() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          /*  Row(
            children: [
              Text(
                "Ancien mot de passe",
                style: const TextStyle(
                  fontSize: FontSizes.base,
                  color: Colors.black87,
                ),
              ),
              Spacer()
            ],
          ),
          SizedBox(height: Spacing.xsmall),
          TextFieldUI(
            controller: passwordController,
            GetValue: (value) {
              setState(() {
                passwordController.text = value;
              });
            },
            hintText: 'Mot de passe',
            icon: Remix.user_line,
          ),*/
          Row(
            children: [
              Text(
                "Nouveau mot de passe",
                style: const TextStyle(
                  fontSize: FontSizes.base,
                  color: Colors.black87,
                ),
              ),
              Spacer()
            ],
          ),
          SizedBox(height: Spacing.xsmall),
          TextFieldUI(
            controller: newPasswordController,
            GetValue: (value) {
              setState(() {
                newPasswordController.text = value;
              });
            },
            hintText: 'Nouveau mot de passe',
            icon: Remix.user_line,
          ),
          SizedBox(height: Spacing.base),
          Row(
            children: [
              Text(
                "Confirmer le nouveau mot de passe",
                style: const TextStyle(
                  fontSize: FontSizes.base,
                  color: Colors.black87,
                ),
              ),
              Spacer()
            ],
          ),
          SizedBox(height: Spacing.xsmall),
          TextFieldUI(
            controller: confirmPasswordController,
            GetValue: (value) {
              setState(() {
                confirmPasswordController.text = value;
              });
            },
            hintText: 'Confirmer le nouveau mot de passe',
            icon: Remix.user_line,
          ),
          SizedBox(height: Spacing.base),
          SizedBox(height: Spacing.large),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(
          Remix.arrow_left_line,
          size: FontSizes.xl4,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      title: const Text('Modifier votre mot de passe'),
    );
  }

  Future<void> uPDATE() async {
    String result = await AuthController().ChangePassword(
        Confirm: newPasswordController.text,
        password: confirmPasswordController.text);

    if (result == "ok") {
      GeneralController().sucessNotif(
          "sucess", "mise a jour de mot de passe bien acomplis", context);
      Navigator.of(context).pop();
    } else {
      GeneralController().ErrorNotif("Erreur", result, context);
    }
  }

  _validatePasswords() {
    if (newPasswordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      GeneralController()
          .ErrorNotif('Erreur', 'Veuillez remplir tous les champs', context);
      return false;
    }
    if (newPasswordController.text.length < 8) {
      GeneralController().ErrorNotif(
          'Erreur',
          'Le nouveau mot de passe doit contenir au moins 8 caractères',
          context);
      return false;
    }
    if (newPasswordController.text != confirmPasswordController.text) {
      GeneralController().ErrorNotif(
          'Erreur', 'Les mots de passe ne correspondent pas', context);
      return false;
    }
    uPDATE();
  }
}
