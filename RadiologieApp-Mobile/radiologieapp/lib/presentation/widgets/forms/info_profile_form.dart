import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/forms/input_date_picker.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

enum ProfileType { manipulator, secretary, medecin, none }

class RemplacantInfoProfileForm extends StatefulWidget {
  const RemplacantInfoProfileForm({
    super.key,
    required this.Nom,
    required this.URSSAF,
    required this.examen,
    required this.prenom,
    required this.Date,
    required this.specialite,
    required this.manipulatorModalite,
    required this.manipulatorRadiologie,
    required this.manipulatorADLI,
    required this.manipulatorRPPS,
    required this.secretaryModalite,
    required this.secretaryLogiciels,
    required this.medecinModalite,
    required this.medecinRadilogie,
    required this.medecinRPPS,
  });
  final Function(String) URSSAF;
  final Function(String) examen;
  final Function(String) Nom;
  final Function(String) prenom;
  final Function(String) Date;
  final Function(String) specialite;
  final Function(String) manipulatorModalite;
  final Function(String) manipulatorRadiologie;
  final Function(String) manipulatorADLI;
  final Function(String) manipulatorRPPS;
  final Function(String) secretaryModalite;
  final Function(String) secretaryLogiciels;
  final Function(String) medecinModalite;
  final Function(String) medecinRadilogie;
  final Function(String) medecinRPPS;
  @override
  State<RemplacantInfoProfileForm> createState() =>
      _RemplacantInfoProfileFormState();
}

class _RemplacantInfoProfileFormState extends State<RemplacantInfoProfileForm> {
  String _selectedSpecialty = '';
  bool _isNbrRPPS = true;
  ProfileType _profileType = ProfileType.none;
  TextEditingController contdescription = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFieldUI(
          GetValue: (value) {
            widget.Nom(value);
          },
          hintText: 'Nom',
          icon: Remix.user_line,
        ),
        SizedBox(height: Spacing.base),
        TextFieldUI(
          GetValue: (value) {
            widget.prenom(value);
          },
          hintText: 'Prenom',
          icon: Remix.user_line,
        ),
        SizedBox(height: Spacing.base),

        InputDatePicker(
          hintText: 'Date de naissance',
          initialDate: DateTime(2000),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          onDateSelected: (date) {
            print(date);
            widget.Date(date.toString().substring(0, 10));
          },
        ),
        SizedBox(height: Spacing.base),

        /// specialty
        DropdownButtonFormField<String>(
          hint: const Text('Spécialité'),
          decoration: InputStyles.primaryInputDecoration(
            hintText: '',
          ).copyWith(
            prefixIcon: const Icon(Remix.stethoscope_line),
          ),
          items: const [
            DropdownMenuItem(
              value: 'Manipulateur_Radiologie',
              child: Text('Manipulateur en radiologie'),
            ),
            DropdownMenuItem(
              value: 'Secrétaire_Médicale',
              child: Text('Secrétaire médicale'),
            ),
            DropdownMenuItem(
              value: 'Médecin_Radiologie',
              child: Text('Medecin Radiologie'),
            ),
          ],
          onChanged: (value) {
            widget.specialite(value.toString());

            setState(() {
              _selectedSpecialty = value!;
              if (_selectedSpecialty == 'Manipulateur_Radiologie') {
                _profileType = ProfileType.manipulator;
              } else if (_selectedSpecialty == 'Secrétaire_Médicale') {
                _profileType = ProfileType.secretary;
              } else if (_selectedSpecialty == 'Médecin_Radiologie') {
                _profileType = ProfileType.medecin;
              }
            });
          },
        ),
        SizedBox(height: Spacing.base),

        if (_profileType == ProfileType.manipulator) ...[
          DropdownButtonFormField<String>(
            hint: const Text('Modalités pratiquées (facultatif)'),
            decoration: InputStyles.primaryInputDecoration(
              hintText: '',
            ).copyWith(
              prefixIcon: const Icon(Remix.pages_line),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Radiographies standarts ',
                child: Text('Radiographies standarts '),
              ),
              DropdownMenuItem(
                value: 'Mammographie',
                child: Text('Mammographie'),
              ),
              DropdownMenuItem(
                value: 'Scanner',
                child: Text('Scanner'),
              ),
              DropdownMenuItem(
                value: 'IRM',
                child: Text('IRM'),
              ),
              DropdownMenuItem(
                value: 'Echographie',
                child: Text('Echographie'),
              ),
              DropdownMenuItem(
                value: 'Doppler',
                child: Text('Doppler'),
              ),
              DropdownMenuItem(
                value: 'Radiologie interventionnelle',
                child: Text('Radiologie interventionnelle'),
              ),
            ],
            onChanged: (value) {
              print("++++++++");
              //print(value);
              widget.manipulatorModalite(value.toString());

              setState(() {
                _selectedSpecialty = value!;
              });
            },
          ),
          SizedBox(height: Spacing.base),

          if (_selectedSpecialty == 'Radiologie interventionnelle') ...[
            DropdownButtonFormField<String>(
              hint: const Text('Choisir modalité pratiquée'),
              decoration: InputStyles.primaryInputDecoration(
                hintText: '',
              ).copyWith(
                prefixIcon: const Icon(Remix.stethoscope_line),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'biopsies',
                  child: Text('Biopsies'),
                ),
                DropdownMenuItem(
                  value: 'infiltration',
                  child: Text('Infiltration'),
                ),
                DropdownMenuItem(
                  value: 'cytoponction',
                  child: Text('Cytoponction'),
                ),
                DropdownMenuItem(
                  value: 'PRP',
                  child: Text('PRP'),
                ),
              ],
              onChanged: (value) {
                widget.manipulatorRadiologie(value.toString());

                setState(() {
                  _selectedSpecialty = value!;
                });
              },
            ),
            SizedBox(height: Spacing.base),
          ],

          /// N° RPPS or ADELI
          Row(
            children: [
              const Text('Avez-vous le ancien ADELI ?'),
              SizedBox(width: Spacing.base),
              Row(
                children: [
                  Radio<bool>(
                    value: true,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _isNbrRPPS,
                    onChanged: (value) {
                      setState(() {
                        _isNbrRPPS = value!;
                      });
                    },
                  ),
                  const Text('Non'),
                  Radio<bool>(
                    value: false,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _isNbrRPPS,
                    onChanged: (value) {
                      setState(() {
                        _isNbrRPPS = value!;
                      });
                    },
                  ),
                  const Text('Oui'),
                ],
              ),
            ],
          ),
          SizedBox(height: Spacing.base),

          /// N° RPPS
          TextFieldUI(
            GetValue: (value) {
              print("//////////////////////////////////////");
              print(value);
              widget.manipulatorRPPS(value.toString());
            },
            keyboardType: TextInputType.number,
            hintText: _isNbrRPPS ? 'N° RPPS' : 'N° ADELI',
            icon: Remix.id_card_line,
          ),
          SizedBox(height: Spacing.base),
        ],

        if (_profileType == ProfileType.secretary) ...[
          TextFieldUI(
            GetValue: (value) {
              widget.manipulatorModalite(value);
            },
            hintText: 'Modalités (facultatif)',
            icon: Remix.id_card_line,
          ),
          SizedBox(height: Spacing.base),
          TextFieldUI(
            GetValue: (value) {
              widget.secretaryLogiciels(value);
            },
            hintText: 'Logiciels connus (facultatif)',
            icon: Remix.mini_program_line,
          ),
          SizedBox(height: Spacing.base),
        ],

        if (_profileType == ProfileType.medecin) ...[
          MedicalInfoProfileForm(
            initalmedecinModalite2: "",
            initalURSSF: "",
            initalmedecinModalite: "",
            initalmedecinRPPS: "",
            initalmedecinRadilogie: "",
            medecinModalite: (value) {
              widget.medecinModalite(value);
            },
            medecinRadilogie: (value) {
              widget.medecinModalite(value);
            },
            medecinRPPS: (value) {
              widget.manipulatorRPPS(value);
            },
            URSSF: (value) {
              widget.URSSAF(value);
            },
          ),
        ],
        SizedBox(height: Spacing.base),

        TextFormField(
          controller: contdescription,
          decoration: InputStyles.primaryInputDecoration(
            hintText: 'Examen non effetute',
          ),
          maxLines: 3,
          onChanged: (value) {
            widget.examen(value);
          },
        ),
      ],
    );
  }
}

class MedicalInfoProfileForm extends StatefulWidget {
  const MedicalInfoProfileForm({
    super.key,
    required this.URSSF,
    required this.medecinModalite,
    required this.medecinRadilogie,
    required this.medecinRPPS,
    required this.initalURSSF,
    required this.initalmedecinModalite,
    required this.initalmedecinModalite2,
    required this.initalmedecinRadilogie,
    required this.initalmedecinRPPS,
  });

  final Function(String) URSSF;
  final Function(String) medecinModalite;
  final Function(String) medecinRadilogie;
  final Function(String) medecinRPPS;
  final String initalURSSF;
  final String initalmedecinModalite;
  final String initalmedecinModalite2;
  final String initalmedecinRadilogie;
  final String initalmedecinRPPS;

  @override
  State<MedicalInfoProfileForm> createState() => _MedicalInfoProfileFormState();
}

class _MedicalInfoProfileFormState extends State<MedicalInfoProfileForm> {
  bool _isNbrRPPSAvailable = true;
  String _selectedSpecialty = '';
  final TextEditingController initialURSSFController = TextEditingController();
  final TextEditingController initialMedecinModaliteController =
      TextEditingController();
  final TextEditingController initialMedecinRadiologieController =
      TextEditingController();
  final TextEditingController initialMedecinRPPSController =
      TextEditingController();
  @override
  void initState() {
    super.initState();

    // Set initial values
    _selectedSpecialty = widget.initalmedecinModalite;
    _isNbrRPPSAvailable = widget.initalmedecinRPPS.isNotEmpty;

    initialURSSFController.text = widget.initalURSSF;
    initialMedecinModaliteController.text = widget.initalmedecinModalite;
    initialMedecinRadiologieController.text = widget.initalmedecinRadilogie;
    initialMedecinRPPSController.text = widget.initalmedecinRPPS;

    print("----------------------------------------------------------------");
    print(initialMedecinModaliteController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /* TextFieldUI(
          controller: initialURSSFController,
          GetValue: (value) {
            widget.URSSF(value.toString());
          },
          keyboardType: TextInputType.number,
          hintText: 'N° URSSAF',
          icon: Remix.bank_card_fill,
        ),
        SizedBox(height: Spacing.base),*/
        DropdownButtonFormField<String>(
          hint: const Text('Modalités pratiquées (facultatif)'),
          decoration: InputDecoration(
            hintText: '',
            prefixIcon: const Icon(Remix.pages_line),
          ),
          value: initialMedecinModaliteController.text.isNotEmpty
              ? initialMedecinModaliteController.text
              : null,
          items: const [
            DropdownMenuItem(
              value: 'Radiographies standarts ',
              child: Text('Radiographies standarts '),
            ),
            DropdownMenuItem(
              value: 'Mammographie',
              child: Text('Mammographie'),
            ),
            DropdownMenuItem(
              value: 'Scanner',
              child: Text('Scanner'),
            ),
            DropdownMenuItem(
              value: 'IRM',
              child: Text('IRM'),
            ),
            DropdownMenuItem(
              value: 'Echographie',
              child: Text('Echographie'),
            ),
            DropdownMenuItem(
              value: 'Doppler',
              child: Text('Doppler'),
            ),
            DropdownMenuItem(
              value: 'Radiologie interventionnelle',
              child: Text('Radiologie interventionnelle'),
            ),
          ],
          onChanged: (value) {
            print("********************");
            print(value);
            widget.medecinModalite(value.toString());
            setState(() {
              _selectedSpecialty = value!;
            });
          },
        ),
        SizedBox(height: Spacing.base),
        if (_selectedSpecialty == 'Radiologie interventionnelle') ...[
          DropdownButtonFormField<String>(
            hint: const Text('Choisir modalité pratiquée'),
            decoration: InputDecoration(
              hintText: '',
              prefixIcon: const Icon(Remix.stethoscope_line),
            ),
            value: widget.initalmedecinRadilogie.isNotEmpty
                ? widget.initalmedecinRadilogie
                : null,
            items: const [
              DropdownMenuItem(
                value: 'biopsies',
                child: Text('Biopsies'),
              ),
              DropdownMenuItem(
                value: 'infiltration',
                child: Text('Infiltration'),
              ),
              DropdownMenuItem(
                value: 'cytoponction',
                child: Text('Cytoponction'),
              ),
              DropdownMenuItem(
                value: 'PRP',
                child: Text('PRP'),
              ),
            ],
            onChanged: (value) {
              widget.medecinRadilogie(value.toString());
              setState(() {
                _selectedSpecialty = value!;
              });
            },
          ),
          SizedBox(height: Spacing.base),
        ],
        Row(
          children: [
            const Text('Avez-vous un N° RPPS ?'),
            SizedBox(width: Spacing.base),
            Row(
              children: [
                Radio<bool>(
                  value: true,
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
                  groupValue: _isNbrRPPSAvailable,
                  onChanged: (value) {
                    setState(() {
                      _isNbrRPPSAvailable = value!;
                    });
                  },
                ),
                const Text('Oui'),
                Radio<bool>(
                  value: false,
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
                  groupValue: _isNbrRPPSAvailable,
                  onChanged: (value) {
                    setState(() {
                      _isNbrRPPSAvailable = value!;
                      initialMedecinRPPSController.clear();
                      widget.medecinRPPS("");
                    });
                  },
                ),
                const Text('Non'),
              ],
            ),
          ],
        ),
        SizedBox(height: Spacing.base),
        if (_isNbrRPPSAvailable)
          TextFieldUI(
            controller: initialMedecinRPPSController,
            GetValue: (value) {
              widget.medecinRPPS(value.toString());
            },
            keyboardType: TextInputType.number,
            hintText: 'N° RPPS',
            icon: Remix.id_card_line,
          ),
        SizedBox(height: Spacing.base),
      ],
    );
  }
}

/// cabinet form
///
// •	Nom du Responsable : obligatoire
// •	Prénom : obligatoire
// •	Téléphone : obligatoire
// •	Nom de la structure : obligatoire
// Préciser si c’est une clinique, un centre ou un cabinet en cliquant sur des cases
// •	Mail : obligatoire
// •	Abonnement et paiement réglés à l’application : pour les contrats signés et les options payées
// •	Possibilités de création de plusieurs sites (noms à créer par eux-mêmes) :
// 1.	Principal : adresse et nom
// Création d’annonces
// 2.	Secondaires : adresse et nom
// Création d’annonces
// •	Documents :
// 1.	Contrats : peut enregistrer ses propres modèles ou avoir accès aux modèles proposés par l’application pour les utiliser ultérieurement
// 2.	Contrats signés
// 3.	RIB
// 4.	Autorisation de prélèvement
// 5.	Factures suite aux contrats signés via l’application ou aux options demandées pour les Petites Annonces
enum StructureType { clinique, cabinet, centre }

class CenterInfoProfileForm extends StatefulWidget {
  const CenterInfoProfileForm({
    super.key,
    required this.Nom,
    required this.Date,
    required this.structure,
    required this.Typestructure,
    required this.specialite,
    required this.manipulatorModalite,
    required this.manipulatorRadiologie,
    required this.manipulatorADLI,
    required this.manipulatorRPPS,
    required this.secretaryModalite,
    required this.secretaryLogiciels,
    required this.medecinModalite,
    required this.medecinRadilogie,
    required this.medecinRPPS,
    required this.URSSF,
    required this.URSSFtext,
    required this.MEDCIN,
    required this.Siret,
  });
  final Function(String) Nom;
  final Function(String) Date;
  final Function(String) structure;
  final Function(String) Typestructure;
  final Function(String) specialite;
  final Function(String) manipulatorModalite;
  final Function(String) manipulatorRadiologie;
  final Function(String) manipulatorADLI;
  final Function(String) manipulatorRPPS;
  final Function(String) secretaryModalite;
  final Function(String) secretaryLogiciels;
  final Function(String) medecinModalite;
  final Function(String) medecinRadilogie;
  final Function(String) medecinRPPS;
  final Function(String) URSSF;
  final Function(String) URSSFtext;
  final Function(String) MEDCIN;
  final Function(String) Siret;

  @override
  State<CenterInfoProfileForm> createState() => _CenterInfoProfileFormState();
}

class _CenterInfoProfileFormState extends State<CenterInfoProfileForm> {
  String _selectedSpecialty = '';
  bool _isNbrRPPS = true;
  bool _medcin = true;
  ProfileType _profileType = ProfileType.none;
  StructureType _structureType = StructureType.clinique;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// Full name
        TextFieldUI(
          GetValue: (value) {
            widget.Nom(value);
          },
          hintText: 'Nom du Responsable',
          icon: Remix.user_line,
        ),
        SizedBox(height: Spacing.base),

        /// First name
        TextFieldUI(
          GetValue: (value) {
            widget.medecinRPPS(value);
          },
          hintText: 'Prénom',
          icon: Remix.user_line,
        ),
        SizedBox(height: Spacing.base),

        /// Structure name
        /* TextFieldUI(
          GetValue: (value) {
            widget.structure(value);
          },
          hintText: 'Nom de la structure',
          icon: Remix.building_2_line,
        ),
        SizedBox(height: Spacing.base),*/

        /// Structure type
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: Spacing.base),
          const Text('Vous êtes :'),
          SizedBox(width: Spacing.base),
          Row(
            children: [
              Row(
                children: [
                  Radio<bool>(
                    value: true,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _medcin,
                    onChanged: (value) {
                      setState(() {
                        _medcin = value!;
                      });
                      widget.MEDCIN("Médecin");
                    },
                  ),
                  const Text('Médecin '),
                  Radio<bool>(
                    value: false,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _medcin,
                    onChanged: (value) {
                      setState(() {
                        _medcin = value!;
                      });
                      widget.MEDCIN("Société");
                    },
                  ),
                  const Text('Société'),
                ],
              ),
            ],
          ),
          SizedBox(height: Spacing.base),
          if (!_medcin) const Text('Type de structure :'),
          if (!_medcin)
            Row(
              children: [
                Radio<StructureType>(
                  value: StructureType.clinique,
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
                  groupValue: _structureType,
                  onChanged: (value) {
                    setState(() {
                      widget.Typestructure("Clinique");
                      widget.structure("Clinique");
                      _structureType = value as StructureType;
                    });
                  },
                ),
                const Text('Clinique'),
                Radio<StructureType>(
                  value: StructureType.cabinet,
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
                  groupValue: _structureType,
                  onChanged: (value) {
                    widget.structure("Cabinet");

                    widget.Typestructure("Cabinet");

                    setState(() {
                      _structureType = value as StructureType;
                    });
                  },
                ),
                const Text('Cabinet'),
                Radio<StructureType>(
                  value: StructureType.centre,
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
                  groupValue: _structureType,
                  onChanged: (value) {
                    widget.structure("Centre");
                    widget.Typestructure("Centre");

                    setState(() {
                      _structureType = value as StructureType;
                    });
                  },
                ),
                const Text('Centre'),
              ],
            ),
          if (!_medcin)
            TextFieldUI(
              keyboardType: TextInputType.number,
              GetValue: (value) {
                widget.Siret(value);
              },
              hintText: 'SIRET',
              icon: Remix.user_line,
            ),
          if (_medcin) SizedBox(height: Spacing.base),
          if (_medcin)
            TextFieldUI(
              GetValue: (value) {
                widget.manipulatorRPPS(value.toString());
              },
              hintText: 'RPPS',
              icon: Remix.id_card_line,
            ),
          SizedBox(height: Spacing.base),

          /// N° RPPS
          TextFieldUI(
            keyboardType: TextInputType.text,
            GetValue: (value) {
              widget.URSSFtext(value.toString());
            },
            hintText: 'URSSAF',
            icon: Remix.file_4_line,
          ),
          SizedBox(height: Spacing.base),
          TextFieldUI(
            GetValue: (value) {
              widget.URSSF(value.toString());
            },
            keyboardType: TextInputType.number,
            hintText: 'N° URSSAF',
            icon: Remix.id_card_line,
          ),
          SizedBox(height: Spacing.base),
        ]),
        /*  DropdownButtonFormField<String>(
          hint: const Text('Spécialité'),
          decoration: InputStyles.primaryInputDecoration(
            hintText: '',
          ).copyWith(
            prefixIcon: const Icon(Remix.stethoscope_line),
          ),
          items: const [
            DropdownMenuItem(
              value: 'manipulateur en radiologie',
              child: Text('Manipulateur en radiologie'),
            ),
            DropdownMenuItem(
              value: 'secretaire medicale',
              child: Text('Secrétaire médicale'),
            ),
            DropdownMenuItem(
              value: 'Medecin Radiologie',
              child: Text('Medecin Radiologie'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedSpecialty = value!;
              if (_selectedSpecialty == 'manipulateur en radiologie') {
                _profileType = ProfileType.manipulator;
              } else if (_selectedSpecialty == 'secretaire medicale') {
                _profileType = ProfileType.secretary;
              } else if (_selectedSpecialty == 'Medecin Radiologie') {
                _profileType = ProfileType.medecin;
              }
            });
          },
        ),
        SizedBox(height: Spacing.base),

        if (_profileType == ProfileType.manipulator) ...[
          DropdownButtonFormField<String>(
            hint: const Text('Modalités pratiquées (facultatif)'),
            decoration: InputStyles.primaryInputDecoration(
              hintText: '',
            ).copyWith(
              prefixIcon: const Icon(Remix.pages_line),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Radiographies standarts ',
                child: Text('Radiographies standarts '),
              ),
              DropdownMenuItem(
                value: 'Mammographie',
                child: Text('Mammographie'),
              ),
              DropdownMenuItem(
                value: 'Scanner',
                child: Text('Scanner'),
              ),
              DropdownMenuItem(
                value: 'IRM',
                child: Text('IRM'),
              ),
              DropdownMenuItem(
                value: 'Echographie',
                child: Text('Echographie'),
              ),
              DropdownMenuItem(
                value: 'Doppler',
                child: Text('Doppler'),
              ),
              DropdownMenuItem(
                value: 'Radiologie interventionnelle',
                child: Text('Radiologie interventionnelle'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedSpecialty = value!;
              });
            },
          ),
          SizedBox(height: Spacing.base),

          if (_selectedSpecialty == 'Radiologie interventionnelle') ...[
            DropdownButtonFormField<String>(
              hint: const Text('Choisir modalité pratiquée'),
              decoration: InputStyles.primaryInputDecoration(
                hintText: '',
              ).copyWith(
                prefixIcon: const Icon(Remix.stethoscope_line),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'biopsies',
                  child: Text('Biopsies'),
                ),
                DropdownMenuItem(
                  value: 'infiltration',
                  child: Text('Infiltration'),
                ),
                DropdownMenuItem(
                  value: 'cytoponction',
                  child: Text('Cytoponction'),
                ),
                DropdownMenuItem(
                  value: 'PRP',
                  child: Text('PRP'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSpecialty = value!;
                });
              },
            ),
            SizedBox(height: Spacing.base),
          ],

          /// N° RPPS or ADELI
          Row(
            children: [
              const Text('Avez-vous le ancien ADELI ?'),
              SizedBox(width: Spacing.base),
              Row(
                children: [
                  Radio<bool>(
                    value: true,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _isNbrRPPS,
                    onChanged: (value) {
                      setState(() {
                        _isNbrRPPS = value!;
                      });
                    },
                  ),
                  const Text('Non'),
                  Radio<bool>(
                    value: false,
                    fillColor:
                        MaterialStateProperty.all(AppColors.primaryGreen),
                    groupValue: _isNbrRPPS,
                    onChanged: (value) {
                      setState(() {
                        _isNbrRPPS = value!;
                      });
                    },
                  ),
                  const Text('Oui'),
                ],
              ),
            ],
          ),
          SizedBox(height: Spacing.base),

          /// N° RPPS
          TextFieldUI(
            GetValue: (value) {},
            keyboardType: TextInputType.number,
            hintText: _isNbrRPPS ? 'N° RPPS' : 'N° ADELI',
            icon: Remix.id_card_line,
          ),
          SizedBox(height: Spacing.base),
        ],

        if (_profileType == ProfileType.secretary) ...[
          TextFieldUI(
            GetValue: (value) {},
            hintText: 'Modalités (facultatif)',
            icon: Remix.id_card_line,
          ),
          SizedBox(height: Spacing.base),
          TextFieldUI(
            GetValue: (value) {},
            hintText: 'Logiciels connus (facultatif)',
            icon: Remix.mini_program_line,
          ),
          SizedBox(height: Spacing.base),
        ],

        if (_profileType == ProfileType.medecin) ...[
          MedicalInfoProfileForm(medecinModalite: (value) {
            widget.medecinModalite(value);
          }, medecinRadilogie: (value) {
            widget.medecinModalite(value);
          }, medecinRPPS: (value) {
            widget.medecinModalite(value);
          }),
        ],*/
      ],
    );
  }
}
