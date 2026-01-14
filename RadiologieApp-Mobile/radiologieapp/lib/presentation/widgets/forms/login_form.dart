import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class LoginForm extends StatefulWidget {
  final Function(String) Email;
  final Function(String) Password;

  const LoginForm({
    Key? key,
    required this.Email,
    required this.Password,
  }) : super(key: key);

  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFieldUI(
          GetValue: (value) {
            widget.Email(value);
          },
          hintText: 'Email',
          icon: Remix.mail_line,
        ),
        SizedBox(height: Spacing.base),
        TextFieldUI(
          GetValue: (value) {
            widget.Password(value);
          },
          hintText: 'Mot de passe',
          icon: Remix.lock_line,
          suffixIcon: Icons.visibility_off,
          onSuffixIconPressed: () {},
        ),
      ],
    );
  }
}
