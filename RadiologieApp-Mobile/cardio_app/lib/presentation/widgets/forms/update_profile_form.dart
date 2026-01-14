import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/ui/phone_input.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class UpdateProfileForm extends StatefulWidget {
  final Function(String)? onSaveNom;
  final Function(String)? onSaveEmail;
  final Function(String)? onSavePhone;
  final Function(String)? onSaveAddress;
  final Function(String)? onSavePostalCode;
  final String email;
  final String phone;
  final String adress;
  final String postal;

  const UpdateProfileForm({
    Key? key,
    required this.onSaveNom,
    required this.onSaveEmail,
    required this.onSavePhone,
    required this.onSaveAddress,
    required this.onSavePostalCode,
    required this.email,
    required this.phone,
    required this.adress,
    required this.postal,
  }) : super(key: key);

  @override
  _UpdateProfileFormState createState() => _UpdateProfileFormState();
}

class _UpdateProfileFormState extends State<UpdateProfileForm> {
  TextEditingController _nomController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _addressController = TextEditingController();
  TextEditingController _postalCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nomController.addListener(() {
      widget.onSaveNom?.call(_nomController.text);
    });
    _emailController.addListener(() {
      widget.onSaveEmail?.call(_emailController.text);
    });
    _phoneController.addListener(() {
      widget.onSavePhone?.call(_phoneController.text);
    });
    _addressController.addListener(() {
      widget.onSaveAddress?.call(_addressController.text);
    });
    _postalCodeController.addListener(() {
      widget.onSavePostalCode?.call(_postalCodeController.text);
    });
    _emailController.text = widget.email;
    _phoneController.text = widget.phone;
    _addressController.text = widget.adress;
    _postalCodeController.text = widget.postal;
    print("--------------------------------");
    print(_emailController.text);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /*   _buildEditProfileField(
          cont: _nomController,
          label: 'Nom complet',
          value: 'Votre nom complet',
          icon: Remix.user_3_line,
        ),*/
        _buildEditProfileField(
          cont: _emailController,
          label: 'Email',
          value: 'EX: example@domain.com',
          icon: Remix.mail_line,
        ),
        _buildEditPhoneField(
          label: 'Téléphone',
        ),
        _buildEditProfileField(
          cont: _addressController,
          label: 'Adresse',
          value: 'EX: 1234 Market St',
          icon: Remix.pin_distance_line,
        ),
        _buildEditProfileField(
          cont: _postalCodeController,
          label: 'Code postal',
          value: 'EX: 94102',
          icon: Remix.record_mail_line,
        ),
      ],
    );
  }

  Widget _buildEditPhoneField({required String label}) {
    return Container(
      margin: EdgeInsets.only(bottom: Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Spacing.xsmall),
          PhoneInput(
            onChange: (value) {
              setState(() {
                _phoneController.text = value;
              });
            },
            value: _phoneController,
          ),
        ],
      ),
    );
  }

  Widget _buildEditProfileField(
      {required String label,
      required String value,
      required IconData icon,
      int totalLines = 1,
      required TextEditingController cont}) {
    return Container(
      margin: EdgeInsets.only(bottom: Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Spacing.xsmall),
          TextField(
            controller: cont,
            maxLines: totalLines,
            decoration: InputStyles.primaryInputDecoration(
              hintText: value,
            ).copyWith(
              prefixIcon: Icon(icon),
            ),
          ),
        ],
      ),
    );
  }
}
