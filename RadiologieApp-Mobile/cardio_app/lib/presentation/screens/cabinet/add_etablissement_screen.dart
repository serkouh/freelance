import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/ui/check_box_ui.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

enum AnounceStep {
  stepOne,
  stepTwo,
}

class AddEtablissementScreen extends StatefulWidget {
  const AddEtablissementScreen({super.key});

  @override
  State<AddEtablissementScreen> createState() => _AddEtablissementScreenState();
}

class _AddEtablissementScreenState extends State<AddEtablissementScreen> {
  AnounceStep _currentStep = AnounceStep.stepOne;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (value) {
                setState(() {
                  _currentStep = AnounceStep.values[value];
                });
              },
              children: const [
                StepOneForm(),
                StepTwoForm(),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryWhite,
        border: Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Paddings.base,
      ),
      child: Row(
        children: [
          Expanded(
            child: DefaultButton(
              color: AppColors.primaryLightGray,
              textColor: AppColors.primaryBlack,
              text:
                  _currentStep == AnounceStep.stepOne ? 'Annuler' : 'Précédent',
              onPressed: () {
                if (_currentStep != AnounceStep.stepOne) {
                  _goToPreviousStep();
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          // btn
          Expanded(
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: _currentStep == AnounceStep.stepOne
                  ? 'Étape suivante'
                  : 'Valider',
              onPressed: () {
                if (_currentStep != AnounceStep.stepTwo) {
                  _goToNextStep();
                } else {
                  // TODO: submit form
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _goToNextStep() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _goToPreviousStep() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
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
      title: Text(
        _currentStep == AnounceStep.stepOne
            ? 'Créez votre établissement'
            : 'Présentez votre établissement',
        style: const TextStyle(
          fontSize: FontSizes.lg,
          color: AppColors.primaryBlack,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Paddings.base,
          ),
          child: Text(
            '${_currentStep.index + 1} / 2',
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: AppColors.primaryBlack,
            ),
          ),
        ),
      ],
    );
  }
}

class StepTwoForm extends StatelessWidget {
  const StepTwoForm({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: Paddings.base,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Paddings.base,
          ),
          child: Column(
            children: [
              TextFieldUI(
                GetValue: (value) {},
                hintText: 'Description de l\'établissement (facultatif)',
                totalLines: 5,
              ),
              SizedBox(height: Spacing.base),
              DefaultTitle(
                title: 'Photos de l\'établissement',
                titleSize: FontSizes.lg,
                padding: EdgeInsets.zero,
              ),
              _buildPhotosUpload(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotosUpload() {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: Spacing.base,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.primaryGray,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              vertical: Spacing.base,
              horizontal: Paddings.base,
            ),
            child: const Row(
              children: [
                Icon(
                  Remix.image_line,
                  color: AppColors.primaryBlue,
                ),
                SizedBox(width: 5),
                Text(
                  'Ajouter des photos',
                  style: TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: FontSizes.base,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 100,
            color: AppColors.primaryLightGray,
            child: const Center(
              child: Text(
                'Aucune photo sélectionnée',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: FontSizes.base,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StepOneForm extends StatelessWidget {
  const StepOneForm({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: Paddings.base,
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Paddings.base,
              ),
              child: Column(
                children: [
                  TextFieldUI(
                    GetValue: (value) {},
                    hintText: 'Nom de l\'établissement',
                    icon: Remix.building_2_line,
                  ),
                  SizedBox(height: Spacing.base),
                  TextFieldUI(
                    GetValue: (value) {},
                    hintText: 'Adresse',
                    icon: Remix.route_line,
                  ),
                  SizedBox(height: Spacing.base),

                  /// choice on map
                  GestureDetector(
                    onTap: () {},
                    child: const Row(
                      children: [
                        Icon(
                          Remix.map_pin_2_line,
                          color: AppColors.primaryBlue,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Choisir sur la carte',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: FontSizes.base,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: Spacing.base),
            DefaultTitle(
              title: 'Horaires de l\'établissement',
              titleSize: FontSizes.lg,
            ),
            SizedBox(height: Spacing.base),
            _selectedHours(title: 'Lundi'),
            _selectedHours(title: 'Mardi'),
            _selectedHours(title: 'Mercredi'),
            _selectedHours(title: 'Jeudi'),
            _selectedHours(title: 'Vendredi'),
            _selectedHours(title: 'Samedi'),
            _selectedHours(title: 'Dimanche', showDivider: false),
          ],
        ),
      ),
    );
  }

  Widget _selectedHours({
    required String title,
    bool showDivider = true,
  }) {
    return InkWell(
      onTap: () {},
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              vertical: Spacing.base,
              horizontal: Paddings.base,
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: FontSizes.base,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const CheckBoxUI()
              ],
            ),
          ),
          if (showDivider)
            Container(
              height: 1,
              color: AppColors.primaryGray,
            ),
        ],
      ),
    );
  }
}
