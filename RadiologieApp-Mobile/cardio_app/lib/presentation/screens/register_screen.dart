import 'package:radiologieapp/backend/AuthController.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/btn_styles.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/Documnets.dart/demandeurDoc.dart';
import 'package:radiologieapp/presentation/Documnets.dart/maipulateurdocument.dart';
import 'package:radiologieapp/presentation/Documnets.dart/medecinDocuments.dart';
import 'package:radiologieapp/presentation/Documnets.dart/secraitaire.dart';
import 'package:radiologieapp/presentation/screens/cabinet/cabinet_annonces_screen.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/remplacant/remplacant_search_screen.dart';
import 'package:radiologieapp/presentation/widgets/choice_button.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/forms/corrdonates_form.dart';
import 'package:radiologieapp/presentation/widgets/forms/info_profile_form.dart';
import 'package:radiologieapp/presentation/widgets/forms/register_form.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar2.dart';
import 'package:radiologieapp/presentation/widgets/ui/check_box_ui.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

enum RegisterType { remplacement, remplacant, none }

enum Steps { step1, step2, step3 }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  RegisterType _registerType = RegisterType.none;
  Color _selectedColor = AppColors.primaryGreen;
  late final PageController _pageController;
  Steps _currentStep = Steps.step1;
  String RetypePassword = '';
  String password = '';
  String email = '';
  String TypeMedical = '';
  String nom = "";
  String Prenom = "";
  String date = "";
  String structure = "";
  String specialite = "";
  String manipulatorModalite = "";
  String manipulatorRadiologie = "";
  String manipulatorADLI = "";
  String manipulatorRPPS = "";
  String secretaryLogiciels = "";
  String medecinModalite = "";
  String medecinRadiologie = "";
  String medecinRPPS = "";
  String Telephone = "";
  String Dress = "";
  String Ville = "";
  String Typestructure = "";
  String CodePostal = "";
  String URSSAF = "";
  String URSSAFtext = "";
  String MedcinScocite = "";
  String Siret = "";
  String Exemen = "";
  @override
  void initState() {
    _pageController = PageController(initialPage: _currentStep.index);
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          if (_currentStep == Steps.step3) {
            setState(() {
              _currentStep = Steps.step2;
            });
          }
          if (_currentStep == Steps.step2) {
            setState(() {
              _currentStep = Steps.step1;
            });
          }
          if (_currentStep == Steps.step1) {
            _currentStep = Steps.step1;

            TypeMedical = '';
            nom = "";
            Prenom = "";
            date = "";
            structure = "";
            specialite = "";
            manipulatorModalite = "";
            manipulatorRadiologie = "";
            manipulatorADLI = "";
            manipulatorRPPS = "";
            secretaryLogiciels = "";
            medecinModalite = "";
            medecinRadiologie = "";
            medecinRPPS = "";
            Telephone = "";
            Dress = "";
            Ville = "";
            Typestructure = "";
            CodePostal = "";
            URSSAF = "";
            URSSAFtext = "";
            MedcinScocite = "";
            Siret = "";
            Exemen = "";
            Navigator.of(context).pop();
          }

          return false;
        },
        child: Scaffold(
          appBar: _buildAppBar(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(
                  title: 'Créez votre compte Radiologie',
                  subtitle:
                      'Veuillez remplir les champs ci-dessous pour créer votre compte',
                ),
                SizedBox(height: Spacing.extra),
                _buildRegisterForm(),
              ],
            ),
          ),
        ));
  }

  Widget _buildRegisterForm() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Paddings.base),
      child: Column(
        children: [
          // email & password & confirm password
          RegisterForm(
            emailUpdate: (value) {
              setState(() {
                email = value;
              });
            },
            passwordUpdate: (value) {
              setState(() {
                password = value;
              });
            },
            passwordConfirmation: (value) {
              setState(() {
                RetypePassword = value;
              });
            },
            onSuccess: (email, password) {
              showModalBottomSheet(
                isScrollControlled: true,
                context: context,
                builder: (context) {
                  return StatefulBuilder(builder: (context, setState) {
                    return _buildRequestMoreInfoBottomSheet(
                      Email: email,
                      password: password,
                      state: setState,
                    );
                  });
                },
              ).then((value) {
                /// on sheet close we
                /// reset the _currentStep
                setState(() {
                  _currentStep = Steps.step1;
                });
              });
            },
          ),

          _buildORDivider(),

          /// continue with google
          // _loginWithGoogleBtn(),

          SizedBox(height: Spacing.base),

          /// connexion invité
          _buildGuestConnectionBtn(),

          SizedBox(height: Spacing.base),

          /// create account
          _buildCreateAccountBtn(),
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
            MaterialPageRoute(
              builder: (context) => RemplacantSearchScreen(),
            ),
          );
          // context.pushNamed('home');
        },
        style: BtnStyle.secondaryBtn(),
        child: const Text('Continuer en tant qu\'invité'),
      ),
    );
  }

  Widget _buildRequestMoreInfoBottomSheet({
    required Function(VoidCallback) state,
    required String Email,
    required String password,
  }) {
    return WillPopScope(
        onWillPop: () async {
          if (_currentStep == Steps.step3) {
            setState(() {
              _currentStep = Steps.step2;
            });
            _pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.ease,
            );
            nom = "";
            Prenom = "";
            date = "";
            structure = "";
            specialite = "";
            manipulatorModalite = "";
            manipulatorRadiologie = "";
            manipulatorADLI = "";
            manipulatorRPPS = "";
            secretaryLogiciels = "";
            medecinModalite = "";
            medecinRadiologie = "";
            medecinRPPS = "";
          } else if (_currentStep == Steps.step2) {
            setState(() {
              _currentStep = Steps.step1;
            });
            nom = "";
            Prenom = "";
            date = "";
            structure = "";
            specialite = "";
            manipulatorModalite = "";
            manipulatorRadiologie = "";
            manipulatorADLI = "";
            manipulatorRPPS = "";
            secretaryLogiciels = "";
            medecinModalite = "";
            medecinRadiologie = "";
            medecinRPPS = "";
            _pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.ease,
            );
          } else if (_currentStep == Steps.step1) {
            _currentStep = Steps.step1;

            TypeMedical = '';
            nom = "";
            Prenom = "";
            date = "";
            structure = "";
            specialite = "";
            manipulatorModalite = "";
            manipulatorRadiologie = "";
            manipulatorADLI = "";
            manipulatorRPPS = "";
            secretaryLogiciels = "";
            medecinModalite = "";
            medecinRadiologie = "";
            medecinRPPS = "";
            Telephone = "";
            Dress = "";
            Ville = "";
            Typestructure = "";
            CodePostal = "";
            URSSAF = "";
            URSSAFtext = "";
            MedcinScocite = "";
            Siret = "";
            Exemen = "";
            Navigator.of(context).pop();
          }

          return false;
        },
        child: ModalSheetWrapper(
          title: 'Avant de continuer',
          height: MediaQuery.sizeOf(context).height * 0.8,
          back: () {
            if (_currentStep == Steps.step3) {
              setState(() {
                _currentStep = Steps.step2;
              });
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              );
              nom = "";
              Prenom = "";
              date = "";
              structure = "";
              specialite = "";
              manipulatorModalite = "";
              manipulatorRadiologie = "";
              manipulatorADLI = "";
              manipulatorRPPS = "";
              secretaryLogiciels = "";
              medecinModalite = "";
              medecinRadiologie = "";
              medecinRPPS = "";
            } else if (_currentStep == Steps.step2) {
              setState(() {
                _currentStep = Steps.step1;
              });
              nom = "";
              Prenom = "";
              date = "";
              structure = "";
              specialite = "";
              manipulatorModalite = "";
              manipulatorRadiologie = "";
              manipulatorADLI = "";
              manipulatorRPPS = "";
              secretaryLogiciels = "";
              medecinModalite = "";
              medecinRadiologie = "";
              medecinRPPS = "";
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              );
            } else if (_currentStep == Steps.step1) {
              _currentStep = Steps.step1;

              TypeMedical = '';
              nom = "";
              Prenom = "";
              date = "";
              structure = "";
              specialite = "";
              manipulatorModalite = "";
              manipulatorRadiologie = "";
              manipulatorADLI = "";
              manipulatorRPPS = "";
              secretaryLogiciels = "";
              medecinModalite = "";
              medecinRadiologie = "";
              medecinRPPS = "";
              Telephone = "";
              Dress = "";
              Ville = "";
              Typestructure = "";
              CodePostal = "";
              URSSAF = "";
              URSSAFtext = "";
              MedcinScocite = "";
              Siret = "";
              Exemen = "";
              Navigator.of(context).pop();
            }

            return false;
          },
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
                    _buildStepOne(state: state),
                    _buildStepTwo(),
                    _buildStepThree(),
                  ],
                ),
              ),
              _buildNextStepBtn(),
            ],
          ),
        ));
  }

  Widget _buildStepThree() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(
            size: FontSizes.xl2,
            title: 'Voilà, c\'est presque fini !',
            subtitle:
                'Vos coordonnées sont nécessaires pour vous mettre en relation avec les autres utilisateurs.',
          ),
          SizedBox(height: Spacing.extra),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Paddings.base),
            child: CorrdonatesForm(
              Telephone: (value) {
                setTelephone(value);
              },
              CodePostal: (value) {
                setCodePostal(value);
              },
              Dress: (value) {
                setDress(value);
              },
              Ville: (value) {
                setVille(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTwo() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(
            size: FontSizes.xl2,
            title: 'À propos de vous',
            subtitle:
                'Complétez votre profil pour accéder à toutes les fonctionnalités de l\'application.',
          ),
          SizedBox(height: Spacing.extra),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Paddings.base),
            child: _registerType != RegisterType.remplacant
                ? RemplacantInfoProfileForm(
                    examen: (value) {
                      setExemen(value);
                    },
                    URSSAF: (value) {
                      setURSSAF(value);
                    },
                    Date: (value) {
                      setDate(value);
                    },
                    prenom: (value) {
                      setpresnom(value);
                    },
                    Nom: (value) {
                      setName(value);
                    },
                    manipulatorADLI: (value) {
                      setManipulatorADLI(value);
                    },
                    manipulatorModalite: (value) {
                      setManipulatorModalite(value);
                    },
                    manipulatorRPPS: (value) {
                      setManipulatorRPPS(value);
                    },
                    manipulatorRadiologie: (value) {
                      setManipulatorRadiologie(value);
                    },
                    medecinModalite: (value) {
                      setMedecinModalite(value);
                    },
                    medecinRPPS: (value) {
                      setMedecinRPPS(value);
                    },
                    medecinRadilogie: (value) {
                      setMedecinRadiologie(value);
                    },
                    secretaryLogiciels: (value) {
                      setSecretaryLogiciels(value);
                    },
                    secretaryModalite: (value) {
                      setSecretaryModalite(value);
                    },
                    specialite: (value) {
                      setSpecialite(value);
                    },
                  )
                : CenterInfoProfileForm(
                    URSSFtext: (value) {
                      setURSSAFtext(value);
                    },
                    MEDCIN: (value) {
                      setMedcinScocite(value);
                    },
                    Siret: (value) {
                      setSiret(value);
                    },
                    URSSF: (value) {
                      setURSSAF(value);
                    },
                    Date: (value) {
                      setDate(value);
                    },
                    Typestructure: (value) {
                      setTypestructure(value);
                    },
                    structure: (value) {
                      setStructure(value);
                    },
                    Nom: (value) {
                      setName(value);
                    },
                    manipulatorADLI: (value) {
                      setManipulatorADLI(value);
                    },
                    manipulatorModalite: (value) {
                      setManipulatorModalite(value);
                    },
                    manipulatorRPPS: (value) {
                      setManipulatorRPPS(value);
                    },
                    manipulatorRadiologie: (value) {
                      setManipulatorRadiologie(value);
                    },
                    medecinModalite: (value) {
                      setMedecinModalite(value);
                    },
                    medecinRPPS: (value) {
                      setpresnom(value);
                    },
                    medecinRadilogie: (value) {
                      setMedecinRadiologie(value);
                    },
                    secretaryLogiciels: (value) {
                      setSecretaryLogiciels(value);
                    },
                    secretaryModalite: (value) {
                      setSecretaryModalite(value);
                    },
                    specialite: (value) {
                      setSpecialite(value);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepOne({required Function(VoidCallback) state}) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(
            size: FontSizes.xl2,
            title: 'Quel est votre principal besoin ?',
            subtitle:
                'Pas de souci, vous pouvez changer de profil à tout moment.',
          ),
          SizedBox(height: Spacing.extra),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Paddings.base),
            child: ChoiceButton(
              title: 'Je propose un Remplacement',
              icon: Remix.nurse_fill,
              isSelected: _registerType == RegisterType.remplacant,
              onTapped: () {
                setState(() {
                  _registerType = RegisterType.remplacant;
                  _selectedColor = AppColors.primaryGreen;
                  TypeMedical = "Remplacés";
                  specialite = "Médecin_Radiologie";
                });
                state(() {});
              },
            ),
          ),
          SizedBox(height: Spacing.base),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Paddings.base),
            child: ChoiceButton(
              color: AppColors.primaryBlue,
              icon: Remix.building_4_fill,
              title: 'Je cherche un Remplaçement',
              isSelected: _registerType == RegisterType.remplacement,
              onTapped: () {
                setState(() {
                  _registerType = RegisterType.remplacement;
                  _selectedColor = AppColors.primaryBlue;
                  TypeMedical = "Remplaçants";
                });
                state(() {});
              },
            ),
          ),
          SizedBox(height: Spacing.base),
          // accept terms & conditions
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Paddings.base),
            child: Column(
              children: [
                Row(
                  children: [
                    CheckBoxUI(
                      color: _selectedColor,
                    ),
                    SizedBox(width: Spacing.xsmall),
                    const Expanded(
                      child: Text(
                        'J\'accepte les Conditions Générales et la Politique de Confidentialité',
                        style: TextStyle(
                          fontSize: FontSizes.sm,
                          color: Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Spacing.base),
                Row(
                  children: [
                    CheckBoxUI(
                      color: _selectedColor,
                    ),
                    SizedBox(width: Spacing.xsmall),
                    const Text(
                      'Je souhaite recevoir des offres promotionnelles',
                      style: TextStyle(
                        fontSize: FontSizes.sm,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool loading = false;
  Widget _buildNextStepBtn() {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Paddings.base, vertical: Paddings.sm),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 1,
          ),
        ),
      ),
      child: DefaultButton(
        valid: _registerType != RegisterType.none,
        color: loading ? Colors.grey : _selectedColor,
        text: _currentStep == Steps.step3
            ? loading
                ? "..."
                : 'Terminer'
            : 'Continuer',
        onPressed: () async {
          if (_currentStep == Steps.step3) {
            if (Telephone.isEmpty) {
              print('Erreur: Champ Telephone est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ Telephone est vide", context);
              return;
            }

            // printData();
            setState(() {
              loading = true;
            });
            print(URSSAF);
            print(URSSAFtext);
            String result = await AuthController().SignUp(
                URSSAFtext: URSSAFtext,
                Exemen: Exemen,
                MedcinScocite: MedcinScocite,
                Siret: Siret,
                URSSAF: URSSAF,
                Modalite: manipulatorModalite,
                RPPS: manipulatorRPPS,
                Logiciel: secretaryLogiciels,
                email: email,
                password: password,
                passwordConfirmation: RetypePassword,
                role: TypeMedical,
                nom: nom,
                prenom: Prenom,
                dateNaissance: date,
                specialite: specialite,
                telephone: Telephone,
                adresse: Dress,
                ville: Ville,
                codePostal: CodePostal,
                structure: Typestructure);

            if (result == "ok") {
              if (TypeMedical == "Remplaçants") {
                localdata data = localdata();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => CabinetMainWrapper3(
                            index: 4,
                          )),
                  (route) => false,
                );

                if (specialite == "Médecin_Radiologie") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => Documentmedcin(
                              login: true,
                            )),
                  );
                }
                if (specialite == "Manipulateur_Radiologie") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => Documentmanipulateur(
                              login: true,
                            )),
                  );
                }
                if (specialite == "Secrétaire_Médicale") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => Documentsecraitaire(
                              login: true,
                            )),
                  );
                }
              } else {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => CabinetMainWrapper2(
                            index: 4,
                          )),
                  (route) => false,
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => Documentdemandeur(
                            login: true,
                          )),
                );
              }
            } else {
              GeneralController().ErrorNotif("Erreur", result, context);
            }
            setState(() {
              loading = false;
            });
          }
          if (_currentStep == Steps.step1) {
            if (TypeMedical == '') {
              GeneralController()
                  .ErrorNotif("Erreur", "choisir un Type medical", context);
              return;
            }
          }
          if (_currentStep == Steps.step2) {
            if (nom == '') {
              print('Erreur: Champ nom est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ nom est vide", context);
              return;
            }

            if (Prenom == '') {
              print('Erreur: Champ Prenom est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ Prenom est vide", context);
              return;
            }
            print(TypeMedical);
            print(date + " rrrrrrrrrrrrrrrr");
            if (TypeMedical == "Remplaçants" && date == '') {
              print(TypeMedical);
              print(date + " rrrrrrrrrrrrrrrr");
              print('Erreur: Champ Date est vide ' + date);
              GeneralController()
                  .ErrorNotif("Erreur", " Champ Date est vide", context);
              return;
            }
            if (TypeMedical == "Remplaçants" && specialite == '') {
              print('Erreur: Champ specialite est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ specialite est vide", context);
              return;
            }
            print(specialite);
            //////////////////////////////////////////////////////////////////////
            if (TypeMedical == "Remplaçants" &&
                specialite == 'Manipulateur_Radiologie' &&
                manipulatorModalite == '') {
              print('Erreur: Champ modalite est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ modalite est vide", context);
              return;
            }
            if (TypeMedical == "Remplaçants" &&
                specialite == 'Manipulateur_Radiologie' &&
                manipulatorRPPS == '') {
              print('Erreur: Champ RPPS ou ADELTI est vide');
              GeneralController().ErrorNotif(
                  "Erreur", " Champ RPPS ou ADELTI est vide", context);
              return;
            }
            //////////////////////////////////////////////////////////////////////
            if (TypeMedical == "Remplaçants" &&
                specialite == 'Secrétaire_Médicale' &&
                manipulatorModalite == '') {
              print('Erreur: Champ modalite est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ modalite est vide", context);
              return;
            }
            if (TypeMedical == "Remplaçants" &&
                specialite == 'Secrétaire_Médicale' &&
                secretaryLogiciels == '') {
              print('Erreur: Champ logiciel est vide');
              GeneralController()
                  .ErrorNotif("Erreur", " Champ logiciel est vide", context);
              return;
            }

            if (TypeMedical != "Remplaçants" && Siret == '') {
              print(TypeMedical);
              print('Erreur: Champ siret est vide ' + Siret);
              GeneralController()
                  .ErrorNotif("Erreur", " Champ siret est vide", context);
              return;
            }
            if (TypeMedical != "Remplaçants" && URSSAFtext == '') {
              print(TypeMedical);
              print(URSSAFtext + " rrrrrrrrrrrrrrrr");
              print('Erreur: Champ Urssaf est vide ' + URSSAFtext);
              GeneralController()
                  .ErrorNotif("Erreur", " Champ Urssaf est vide", context);
              return;
            }
            if (TypeMedical != "Remplaçants" && URSSAF == '') {
              print(TypeMedical);
              print(URSSAF + " rrrrrrrrrrrrrrrr");
              print('Erreur: Champ N URSSAF est vide ' + URSSAF);
              GeneralController().ErrorNotif(
                  "Erreur", " Champ Numero URSSAF est vide", context);
              return;
            }
          }
          if (_currentStep == Steps.step3) {}
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.ease,
          );
        },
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LobbyScreen()),
            );
            //context.pushNamed('login');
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

  Widget _loginWithGoogleBtn() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {
          // TODO: login with google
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

  void setURSSAF(String value) {
    print("new URSSAF: " + value);
    setState(() {
      URSSAF = value;
    });
  }

  void setURSSAFtext(String value) {
    print("new URSSAFtext: " + value);
    setState(() {
      URSSAFtext = value;
    });
  }

  void setMedcinScocite(String value) {
    print("new MedcinScocite: " + value);
    setState(() {
      MedcinScocite = value;
    });
  }

  void setSiret(String value) {
    print("new Siret: " + value);
    setState(() {
      Siret = value;
    });
  }

  void setExemen(String value) {
    print("new Exemen: " + value);
    setState(() {
      Exemen = value;
    });
  }

  void setName(String value) {
    print("new name: " + value);
    setState(() {
      nom = value;
    });
  }

  void setDate(String value) {
    setState(() {
      date = value;
    });
  }

  void setStructure(String value) {
    setState(() {
      structure = value;
    });
  }

  void setSpecialite(String value) {
    setState(() {
      specialite = value;
    });
  }

  void setManipulatorModalite(String value) {
    print("manipulatorModalite " + value);

    setState(() {
      manipulatorModalite = value;
    });
  }

  void setManipulatorRadiologie(String value) {
    setState(() {
      manipulatorRadiologie = value;
    });
  }

  void setManipulatorADLI(String value) {
    setState(() {
      manipulatorADLI = value;
    });
  }

  void setManipulatorRPPS(String value) {
    print("RPS IS NW +" + manipulatorRPPS);
    setState(() {
      manipulatorRPPS = value;
    });
  }

  void setSecretaryModalite(String value) {
    setState(() {
      manipulatorModalite = value;
    });
  }

  void setSecretaryLogiciels(String value) {
    setState(() {
      secretaryLogiciels = value;
    });
  }

  void setMedecinModalite(String value) {
    setState(() {
      medecinModalite = value;
    });
  }

  void setTelephone(String value) {
    setState(() {
      Telephone = value;
    });
  }

  void setDress(String value) {
    setState(() {
      Dress = value;
    });
  }

  void setVille(String value) {
    setState(() {
      Ville = value;
    });
  }

  void setCodePostal(String value) {
    setState(() {
      CodePostal = value;
    });
  }

  void setpresnom(String value) {
    setState(() {
      Prenom = value;
    });
  }

  void setMedecinRadiologie(String value) {
    setState(() {
      medecinRadiologie = value;
    });
  }

  void setMedecinRPPS(String value) {
    print("RPS IS NW +" + manipulatorRPPS);

    setState(() {
      manipulatorRPPS = value;
    });
  }

  void setTypestructure(String value) {
    setState(() {
      Typestructure = value;
    });
  }

  void printData() {
    print('Email: $email');
    print('RetypePassword: $RetypePassword');
    print('TypeMedical: $TypeMedical');
    print('nom: $nom');
    print('date: $date');
    print('structure: $structure');
    print('specialite: $specialite');
    print('manipulatorModalite: $manipulatorModalite');
    print('manipulatorRadiologie: $manipulatorRadiologie');
    print('manipulatorADLI: $manipulatorADLI');
    print('manipulatorRPPS: $manipulatorRPPS');
    print('secretaryModalite: $manipulatorModalite');
    print('secretaryLogiciels: $secretaryLogiciels');
    print('medecinModalite: $medecinModalite');
    print('medecinRadiologie: $medecinRadiologie');
    print('medecinRPPS: $medecinRPPS');
    print('Telephone : $Telephone ');
    print('Ville : $Ville ');
    print('Adress : $Dress ');
    print('Code postal: $CodePostal ');
  }
}
