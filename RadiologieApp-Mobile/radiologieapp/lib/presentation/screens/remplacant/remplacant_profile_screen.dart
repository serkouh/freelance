import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/Documnets.dart/demandeurDoc.dart';
import 'package:radiologieapp/presentation/Documnets.dart/maipulateurdocument.dart';
import 'package:radiologieapp/presentation/Documnets.dart/medecinDocuments.dart';
import 'package:radiologieapp/presentation/Documnets.dart/secraitaire.dart';
import 'package:radiologieapp/presentation/changepassword.dart';
import 'package:radiologieapp/presentation/screens/documents.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/splash_screen.dart';
import 'package:radiologieapp/presentation/screens/user_profile_screen.dart';
import 'package:radiologieapp/presentation/widgets/app_listtile.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar.dart';
import 'package:radiologieapp/presentation/widgets/user_profile_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RemplacantProfileScreen extends StatefulWidget {
  const RemplacantProfileScreen({super.key});

  @override
  State<RemplacantProfileScreen> createState() =>
      _RemplacantProfileScreenState();
}

class _RemplacantProfileScreenState extends State<RemplacantProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: Spacing.base),
            const UserProfileHeader(),
            SizedBox(height: Spacing.base),
            _monCompteSection(),
            SizedBox(height: Spacing.base),
            // _switchAccountBtn(),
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
        text: 'Espace Remplacé',
        icon: Remix.loop_left_fill,
        onPressed: () {
          context.goNamed('cabinet_annonces');
        },
      ),
    );
  }

  Widget _monCompteSection() {
    return Column(
      children: [
        DefaultTitle(
          title: 'Mon compte',
        ),
        SizedBox(height: Spacing.base),
        /* DefaultListTile(
          title: 'Historique de mes remplacements',
          icon: Remix.history_line,
          onTap: () {},
        ),*/
        DefaultListTile(
          title: 'Modifier mon profil',
          icon: Remix.user_settings_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UserProfileScreen()),
            );
            //   context.pushNamed('user_profile');
          },
        ),
        DefaultListTile(
          title: 'Gestion de documents',
          icon: Remix.file_text_line,
          onTap: () async {
            localdata data = localdata();
            String specialite = await data.getSpecialiteFromSharedPreferences();

            if (specialite == "Médecin_Radiologie") {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => Documentmedcin(
                          login: false,
                        )),
              );
            }
            if (specialite == "Manipulateur_Radiologie") {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => Documentmanipulateur(
                          login: false,
                        )),
              );
            }
            if (specialite == "Secrétaire_Médicale") {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => Documentsecraitaire(
                          login: false,
                        )),
              );
            }
          },
        ),
        /*   DefaultListTile(
          title: 'Abonnement et paiement',
          icon: Remix.shield_check_line,
          onTap: () {},
        ),*/
        DefaultListTile(
          title: 'Changer le mot de pass',
          icon: Remix.key_line,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ChangePassword()),
            );
          },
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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LobbyScreen()),
            );
            /*   Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (context) => CabinetMainWrapper2(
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
