import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/ui/phone_input.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class CorrdonatesForm extends StatefulWidget {
  const CorrdonatesForm({
    super.key,
    required this.Telephone,
    required this.Dress,
    required this.Ville,
    required this.CodePostal,
  });
  final Function(String) Telephone;
  final Function(String) Dress;
  final Function(String) Ville;
  final Function(String) CodePostal;
  @override
  _CorrdonatesFormState createState() => _CorrdonatesFormState();
}

class _CorrdonatesFormState extends State<CorrdonatesForm> {
  TextEditingController cont = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// phone number
        PhoneInput(
          onChange: (value) {
            widget.Telephone(value);
          },
          value: cont,
        ),
        SizedBox(height: Spacing.base),

        /// Address
        /*  TextFieldUI(
          GetValue: (value) {
            widget.Dress(value);
          },
          hintText: 'Adresse',
          icon: Remix.map_pin_2_line,
        ),
        SizedBox(height: Spacing.base),
*/
        /// City
        TextFieldUI(
          GetValue: (value) {
            widget.Ville(value);
          },
          hintText: 'Ville (facultatif)',
          icon: Remix.building_2_line,
        ),
        SizedBox(height: Spacing.base),

        /// zip code
        TextFieldUI(
          GetValue: (value) {
            widget.CodePostal(value);
          },
          hintText: 'Code postal (facultatif)',
          icon: Remix.mail_send_line,
        ),
      ],
    );
  }
}
