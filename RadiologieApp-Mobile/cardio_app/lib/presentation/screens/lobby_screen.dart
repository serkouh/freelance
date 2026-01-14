import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/btn_styles.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/providers/account_type_provider.dart';
import 'package:radiologieapp/presentation/providers/espace_provider.dart';
import 'package:radiologieapp/presentation/screens/login_screen.dart';
import 'package:radiologieapp/presentation/screens/register_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_search_screen.dart';
import 'package:radiologieapp/presentation/widgets/choice_button.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Steps { step1, step2 }

enum UserType { paramedical, medical, none }

enum ParamedicalType { manipulateur, secretaire, none }

class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key});

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  late final PageController _pageController;
  Steps _currentStep = Steps.step1;
  UserType _userType = UserType.none;
  EspaceType _espaceType = EspaceType.none;
  ParamedicalType _paramedicalType = ParamedicalType.none;

  void _openEspace() {
    final accountTypeNotifier = ref.watch(accountTypeNotifierProvider.notifier);
    final espaceNotifier = ref.watch(espaceNotifierProvider.notifier);

    if (_userType == UserType.medical) {
      accountTypeNotifier.changeToMedical();
    } else if (_paramedicalType == ParamedicalType.manipulateur) {
      accountTypeNotifier.changeToManipulateur();
    } else if (_paramedicalType == ParamedicalType.secretaire) {
      accountTypeNotifier.changeToSecretaire();
    } else {
      return;
    }
    if (_espaceType == EspaceType.remplacement) {
      espaceNotifier.changeToRemplacement();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => LoginScreen(
                  TypeMedical: TypeMedical,
                  specilaite: specilaite,
                )),
      );
    } else if (_espaceType == EspaceType.cabinet) {
      espaceNotifier.changeToCabinet();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => LoginScreen(
                  TypeMedical: TypeMedical,
                  specilaite: specilaite,
                )),
      );
    }
  }

  String TypeMedical = '';
  String specilaite = '';

  @override
  void initState() {
    _pageController = PageController(initialPage: _currentStep.index);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              const Image(
                image: AssetImage(
                    'assets/images/brand/output-onlinepngtools (35).png'),
                width: 240,
              ),
              const SizedBox(height: 100),
              const Text(
                'Choisissez votre espace',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryWhite,
                  fontSize: FontSizes.lg,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _espaceTypeBtn(
                    title: 'Je cherche un Remplaçement',
                    icon: Remix.nurse_fill,
                    onPressed: () {
                      setState(() {
                        _espaceType = EspaceType.remplacement;
                        TypeMedical = "Remplaçants";
                      });
                      showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        builder: (context) {
                          return StatefulBuilder(
                            builder: (context, setState) {
                              return _buildUserTypeBottomSheet(
                                state: setState,
                              );
                            },
                          );
                        },
                      ).then((value) {
                        setState(() {
                          _espaceType = EspaceType.none;
                          _userType = UserType.none;
                          _paramedicalType = ParamedicalType.none;
                        });
                      });
                    },
                  ),
                  const SizedBox(width: 16),
                  _espaceTypeBtn(
                    title: 'Je propose un Remplacement',
                    icon: Remix.building_4_fill,
                    onPressed: () {
                      setState(() {
                        _espaceType = EspaceType.cabinet;
                        TypeMedical = "Remplacés";
                      });
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LoginScreen(
                                  TypeMedical: TypeMedical,
                                  specilaite: specilaite,
                                )),
                      );
                      /*  showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        builder: (context) {
                          return StatefulBuilder(
                            builder: (context, setState) {
                              return _buildUserTypeBottomSheet(
                                state: setState,
                              );
                            },
                          );
                        },
                      ).then((value) {
                        setState(() {
                          _espaceType = EspaceType.none;
                          _userType = UserType.none;
                          _paramedicalType = ParamedicalType.none;
                        });
                      });*/
                    },
                  ),
                ],
              ),
              SizedBox(
                height: 20,
              ),
              const Spacer(),
              OutlineButton(
                borderColor: AppColors.primaryWhite,
                text: 'Inscription',
                textColor: AppColors.primaryWhite,
                width: 250,
                padding: const EdgeInsets.all(8),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterScreen()),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: BtnStyle.primaryBtn(backgroundColor: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => RemplacantSearchScreen()),
                  );
                },
                child: const Text(
                  'Continuer en tant qu\'invité',
                  style: TextStyle(
                    //  decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryGreen,
                    fontSize: FontSizes.base,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTypeBottomSheet({
    required StateSetter state,
  }) {
    return ModalSheetWrapper(
      title: 'Choisissez entre les options',
      height: 370,
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (value) {
                setState(() {
                  _currentStep = Steps.values[value];
                });
                state(() {});
              },
              children: [
                _buildStepOne(state),
                _buildStepTwo(state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateAccountBtn() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Vous avez déjà un compte ? ',
          style: TextStyle(
            fontSize: FontSizes.sm,
            color: Colors.black54,
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            /* Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );*/
            // context.pushNamed('login');
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Paddings.base),
            child: const Text(
              'Se connecter',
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

  Widget _buildStepTwo(StateSetter state) {
    return Column(
      children: [
        _buildHeader(
          size: FontSizes.xl2,
          title: 'Choisissez votre métier',
          subtitle: 'Choisissez le type de compte que vous souhaitez créer.',
        ),
        SizedBox(height: Spacing.extra),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Paddings.base),
          child: ChoiceButton(
            title: 'Manipulateur en Radiologie',
            icon: Remix.user_6_fill,
            isSelected: _paramedicalType == ParamedicalType.manipulateur,
            onTapped: () {
              setState(() {
                _paramedicalType = ParamedicalType.manipulateur;
              });
              specilaite = "Manipulateur_Radiologie";

              _openEspace();
              state(() {});
            },
          ),
        ),
        SizedBox(height: Spacing.base),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Paddings.base),
          child: ChoiceButton(
            color: AppColors.primaryGreen,
            icon: Remix.user_add_fill,
            title: 'Secrétaire Médicale',
            isSelected: _paramedicalType == ParamedicalType.secretaire,
            onTapped: () {
              setState(() {
                _paramedicalType = ParamedicalType.secretaire;
              });
              specilaite = "Secrétaire_Médicale";

              _openEspace();
              state(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepOne(StateSetter state) {
    return Column(
      children: [
        _buildHeader(
          size: FontSizes.xl2,
          title: 'Je suis un(e)',
          subtitle: 'Choisissez le type de compte que vous souhaitez créer.',
        ),
        SizedBox(height: Spacing.extra),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Paddings.base),
          child: ChoiceButton(
            title: 'Paramédical',
            icon: Remix.award_fill,
            isSelected: _userType == UserType.paramedical,
            onTapped: () {
              setState(() {
                _userType = UserType.paramedical;
                _currentStep = Steps.step2;
              });
              state(() {});
              _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              );
            },
          ),
        ),
        SizedBox(height: Spacing.base),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Paddings.base),
          child: ChoiceButton(
            color: AppColors.primaryGreen,
            icon: Remix.medal_fill,
            title: 'Médical',
            isSelected: _userType == UserType.medical,
            onTapped: () {
              setState(() {
                _userType = UserType.medical;
                specilaite = "Médecin_Radiologie";
              });
              _openEspace();
              state(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({
    required String title,
    required String subtitle,
    double size = FontSizes.xl4,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      child: Column(
        children: [
          DefaultTitle(
            title: title,
            titleSize: size,
            padding: EdgeInsets.zero,
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _espaceTypeBtn({
    required String title,
    required IconData icon,
    VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        width: 140,
        height: 140,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primaryWhite,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                icon,
                color: AppColors.primaryWhite,
                size: 48,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryWhite,
                fontSize: FontSizes.base,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
