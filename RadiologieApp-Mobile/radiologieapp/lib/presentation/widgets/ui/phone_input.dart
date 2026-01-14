import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:remixicon/remixicon.dart';

class PhoneInput extends StatefulWidget {
  PhoneInput({
    super.key,
    required this.onChange,
    required this.value,
  });

  final ValueChanged<String> onChange;
  TextEditingController? value;
  @override
  State<PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<PhoneInput> {
  int _selectedCountryCode = 212;

  @override
  Widget build(BuildContext context) {
    return _buildPhoneInput();
  }

  Widget _buildPhoneInput() {
    return Row(
      children: [
        _countryCodePicker(),
        const SizedBox(width: 8),
        Expanded(
          child: Stack(
            children: [
              TextField(
                controller: widget.value,
                keyboardType: TextInputType.phone,
                decoration: InputStyles.primaryInputDecoration(
                    hintText: ' Mobile number',
                    paddingLeft: 48,
                    paddingRight: 50),
                onChanged: (value) {
                  if (widget.onChange != null) {
                    widget.onChange('$value');
                  }
                },
              ),
              Positioned(
                left: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 0.5,
                    ),
                    child: Text(
                      '+$_selectedCountryCode',
                      style: TextStyle(
                        fontSize: FontSizes.base,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _countryCodePicker() {
    return CountryCodePicker(
      builder: (p0) {
        return IntrinsicWidth(
          child: Container(
            color: Colors.white,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Paddings.base,
                vertical: 9.2,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Image.asset(
                    p0?.flagUri ?? '',
                    package: 'country_code_picker',
                    width: 40,
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Remix.arrow_drop_down_line,
                    size: FontSizes.xl3,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      onChanged: (countryCode) {
        setState(() {
          _selectedCountryCode = int.parse(countryCode.dialCode ?? '212');
        });
      },
      initialSelection: 'MA',
      favorite: const ['+212', 'FR'],
      hideSearch: true,
      padding: EdgeInsets.zero,
    );
  }
}
