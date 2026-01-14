import 'package:flutter/material.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({Key? key}) : super(key: key);

  @override
  _ChangePasswordPageState createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(title: 'Change Password', color: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your old password:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                obscureText: true,
                controller: _oldPasswordController,
                decoration: InputStyles.primaryInputDecoration(
                  prefixIcon: Icons.lock_outline,
                  hintText: 'Old Password',
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your old password';
                  }
                  // Add custom validation logic here if needed
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Enter your new password:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                obscureText: true,
                controller: _newPasswordController,
                decoration: InputStyles.primaryInputDecoration(
                  prefixIcon: Icons.lock_outline,
                  hintText: 'New Password',
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a new password';
                  }
                  // Add custom validation logic here if needed
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Confirm your new password:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                obscureText: true,
                controller: _confirmPasswordController,
                decoration: InputStyles.primaryInputDecoration(
                  prefixIcon: Icons.lock_outline,
                  hintText: 'Confirm Password',
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please confirm your new password';
                  }
                  if (value != _newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: BtnStyles.primaryBtn(),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // All fields are valid, perform password change logic here
                          }
                        },
                        child: const Text("Enregistrer"),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
