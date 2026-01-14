import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/Documnets.dart/demandeurDoc.dart';
import 'package:radiologieapp/presentation/screens/account_solde_screen.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_etablissements_screen.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/splash_screen.dart';
import 'package:radiologieapp/presentation/screens/user_profile_screen.dart';
import 'package:radiologieapp/presentation/widgets/app_listtile.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar2.dart';
import 'package:radiologieapp/presentation/widgets/user_profile_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CabinetProfileScreen extends StatefulWidget {
  const CabinetProfileScreen({super.key});

  @override
  State<CabinetProfileScreen> createState() => _CabinetProfileScreenState();
}

class _CabinetProfileScreenState extends State<CabinetProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: Spacing.base),
            const UserProfileHeader(),
            SizedBox(height: Spacing.base),
            _cabinetSection(),
            SizedBox(height: Spacing.base),
            _monCompteSection(),
            SizedBox(height: Spacing.base),
            // _switchAccountBtn(),
            SizedBox(height: Spacing.doubleExtraLarge),
          ],
        ),
      ),
    );
  }

  Widget _switchAccountBtn() {
    return Container(
      margin: EdgeInsets.only(top: Spacing.base),
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      child: DefaultButton(
        text: 'Espace Remplaçant',
        icon: Remix.loop_left_fill,
        color: AppColors.primaryBlue,
        onPressed: () {
          context.goNamed('remplacant_search');
        },
      ),
    );
  }

  Widget _cabinetSection() {
    return Column(
      children: [
        DefaultTitle(
          title: 'Etat des lieux',
        ),
        SizedBox(height: Spacing.base),
        DefaultListTile(
          title: 'Historique des annonces',
          icon: Remix.history_line,
          onTap: () {},
        ),
        DefaultListTile(
          title: 'Mes etablissements',
          icon: Remix.building_2_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => CabinetEtablissementsScreen()),
            );
            // context.pushNamed('cabinet_etablissements');
          },
        ),
      ],
    );
  }

  Widget _monCompteSection() {
    return Column(
      children: [
        DefaultTitle(
          title: 'Mon compte',
        ),
        SizedBox(height: Spacing.base),
        DefaultListTile(
          title: 'Modifier mon profil',
          icon: Remix.user_settings_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UserProfileScreen()),
            );
            //  context.pushNamed('user_profile');
          },
        ),
        DefaultListTile(
          title: 'Solde SWAP Rx',
          icon: Remix.money_dollar_circle_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AccountSoldeScreen()),
            );
            //  context.pushNamed('account_solde');
          },
        ),
        DefaultListTile(
          title: 'Gestion de documents',
          icon: Remix.file_text_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => Documentdemandeur(
                        login: false,
                      )),
            );
          },
        ),
        DefaultListTile(
          title: 'Abonnement et paiement',
          icon: Remix.shield_check_line,
          onTap: () {},
        ),
        DefaultListTile(
          title: 'Aide et support',
          icon: Remix.questionnaire_line,
          onTap: () {},
        ),
        DefaultListTile(
          title: 'Se déconnecter',
          icon: Remix.logout_box_line,
          color: AppColors.secondaryRed,
          removeDivider: true,
          removeTrailingIcon: true,
          onTap: () async {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            prefs.clear();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => LobbyScreen()),
              (route) => false,
            );
            /*   Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (context) => CabinetMainWrapper3(
                        index: 0,
                      )),
              (route) => false,
            );
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SplashScreen()),
            );*/
          },
        ),
      ],
    );
  }
}
