import 'package:radiologieapp/backend/AuthController.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/btn_styles.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/Documnets.dart/maipulateurdocument.dart';
import 'package:radiologieapp/presentation/Documnets.dart/medecinDocuments.dart';
import 'package:radiologieapp/presentation/Documnets.dart/secraitaire.dart';
import 'package:radiologieapp/presentation/providers/espace_provider.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_annonces_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_search_screen.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/forms/login_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar2.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/cabinet_main_wrapper.dart';
import 'package:remixicon/remixicon.dart';
import 'package:radiologieapp/config/theme/buttons.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String TypeMedical;
  final String specilaite;

  const LoginScreen({
    Key? key,
    required this.TypeMedical,
    required this.specilaite,
  }) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String email = '';
  String password = '';
  bool loading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            SizedBox(height: Spacing.extra),
            _buildLoginForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    final espaceProvider = ref.watch(espaceNotifierProvider);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      child: Column(
        children: [
          /// email & password form
          LoginForm(Email: (value) {
            setState(() {
              email = value;
            });
          }, Password: (value) {
            setState(() {
              password = value;
            });
          }),

          SizedBox(height: Spacing.base),
          // Forgot password
          _buildForgotPWD(),
          SizedBox(height: Spacing.extra),
          // login button
          Container(
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: ElevatedButton(
                    style: BtnStyle.primaryBtn(),
                    onPressed: () async {
                      setState(() {
                        loading = true;
                      });
                      String result = await AuthController().LogIn(
                        email: email,
                        password: password,
                        role: widget.TypeMedical,
                        specialite: widget.TypeMedical != "Remplaçants"
                            ? "Médecin_Radiologie"
                            : widget.specilaite,
                      );
                      if (result == "ok") {
                        if (widget.TypeMedical != "Remplaçants") {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CabinetMainWrapper2(
                                      index: 0,
                                    )),
                            (route) => false,
                          );
                        } else {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CabinetMainWrapper3(
                                      index: 0,
                                    )),
                            (route) => false,
                          );
                        }
                      } else {
                        GeneralController()
                            .ErrorNotif("Erreur", result, context);
                      }
                      setState(() {
                        loading = false;
                      });
                    },
                    child: loading == false
                        ? Text(
                            'Se connecter',
                          )
                        : SizedBox(
                            width: 20.0, // Adjust width to match text height
                            height: 20.0, // Adjust height to match text height
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )),
              )),
          /* DefaultButton(
            text: 'Se connecter',
            onPressed: () async {
              // TODO: login

            
            },
          ),*/

          _buildORDivider(),

          /// continue with google
          //_loginWithGoogleBtn(),

          SizedBox(height: Spacing.base),

          /// continue as guest
          _buildGuestConnectionBtn(),

          SizedBox(height: Spacing.base),
          _buildAlreadyHaveAccountBtn(),
        ],
      ),
    );
  }

  Widget _buildGuestConnectionBtn() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RemplacantSearchScreen()),
          );
          // context.pushNamed('remplacant_search');
        },
        style: BtnStyle.secondaryBtn(),
        child: const Text('Continuer en tant qu\'invité'),
      ),
    );
  }

  Widget _buildForgotPWD() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {},
        child: const Text(
          'Mot de passe oublié ?',
          style: TextStyle(
            fontSize: FontSizes.base,
            color: AppColors.primaryGreen,
          ),
        ),
      ),
    );
  }

  Widget _buildAlreadyHaveAccountBtn() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Vous n\'avez pas de compte ? ',
          style: TextStyle(
            fontSize: FontSizes.sm,
            color: Colors.black54,
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            context.goNamed('register');
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Paddings.base),
            child: const Text(
              'Créer un compte',
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primaryGreen,
                fontSize: FontSizes.sm,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _loginWithGoogleBtn() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {
          // TODO: login with google
          context.goNamed('cabinet_annonces');
        },
        style: BtnStyle.secondaryBtn(),
        // icon & text
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/icons/google-icon.svg',
              height: 24,
              width: 24,
              // asset name
            ),
            const SizedBox(width: 8),
            const Text('Continuer avec Google'),
          ],
        ),
      ),
    );
  }

  Widget _buildORDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Spacing.base),
      child: const Row(
        children: [
          Expanded(
            child: Divider(
              color: AppColors.primaryGray,
            ),
          ),
          SizedBox(width: 8),
          Text(
            'Or',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black54,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Divider(
              color: AppColors.primaryGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Bienvenue !',
            titleSize: FontSizes.xl4,
            padding: EdgeInsets.zero,
          ),
          Text(
            "C'est un plaisir de vous revoir, connectez-vous pour continuer votre travail de ${widget.TypeMedical}.",
            style: TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black54,
            ),
          ),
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
    );
  }
}
