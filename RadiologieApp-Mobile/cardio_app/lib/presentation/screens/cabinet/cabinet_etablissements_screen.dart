import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/screens/cabinet/add_etablissement_screen.dart';
import 'package:radiologieapp/presentation/widgets/etablissement_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

class CabinetEtablissementsScreen extends StatefulWidget {
  const CabinetEtablissementsScreen({super.key});

  @override
  State<CabinetEtablissementsScreen> createState() =>
      _CabinetEtablissementsScreenState();
}

class _CabinetEtablissementsScreenState
    extends State<CabinetEtablissementsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: Padding(
        padding: EdgeInsets.all(Paddings.base),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: 2,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      const EtablissementCard(),
                      SizedBox(height: Spacing.large),
                    ],
                  );
                },
              ),
            ),
            _buildAddEtablissementBtn(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddEtablissementBtn() {
    return DefaultButton(
      color: AppColors.primaryBlue,
      text: 'Créer un établissement',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddEtablissementScreen()),
        );
        //   context.pushNamed('cabinet_add_etablissement');
      },
    );
  }

  AppBar _appBar() {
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
      title: const Text('Etablissements'),
    );
  }
}
