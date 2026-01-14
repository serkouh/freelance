import 'dart:convert';
import 'dart:io';

import 'package:radiologieapp/backend/AuthController.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/core/data/modalites_lists.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/widgets/forms/info_profile_form.dart';
import 'package:radiologieapp/presentation/widgets/forms/input_date_picker.dart';
import 'package:radiologieapp/presentation/widgets/forms/update_profile_form.dart';
import 'package:flutter/material.dart';
import 'package:radiologieapp/presentation/widgets/ui/phone_input.dart';
import 'package:radiologieapp/presentation/widgets/ui/text_field_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final List<String> _modalites1 = [
    'Radiographies standarts',
    'Mammographie',
    'Scanner',
    'IRM',
    'Echographie',
    'Doppler',
    'Radiologie interventionnelle',
  ];
  final List<String> _modalites2 = [
    'biopsies',
    'infiltration',
    'cytoponction',
    'PRP',
  ];
  ProfileType _profileType = ProfileType.none;
  bool _isNbrRPPS = true;
  TextEditingController _nomController = TextEditingController();
  TextEditingController _prenomController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _addressController = TextEditingController();
  TextEditingController _postalCodeController = TextEditingController();
  TextEditingController _rpsController = TextEditingController();
  TextEditingController _modaliteController = TextEditingController();
  TextEditingController _logicielController = TextEditingController();
  String? _selectedSpecialty;
  String email = '';
  String TypeMedical = '';
  String nom = "";
  String Prenom = "";
  String date = "1999-01-01";
  String structure = "";
  String specialite = "";
  String manipulatorModalite = "";
  String manipulatorRadiologie = "";
  String manipulatorADLI = "";
  String manipulatorRPPS = "";
  String secretaryLogiciels = "";
  String image = "";
  String medecinModalite = "";
  String medecinRadiologie = "";
  String medecinRPPS = "";
  String Telephone = "";
  String Dress = "";
  String Ville = "";
  String Typestructure = "";
  String CodePostal = "";
  String rpps = "";
  String adli = "";
  String logiciel = "";
  String ursst = "";
  initlise() async {
    localdata data = localdata();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _selectedSpecialty = await data.getSpecialiteFromSharedPreferences();
    email = await data.getEmailFromSharedPreferences();
    //TypeMedical = await data.typ;
    nom = await data.getNameFromSharedPreferences();
    Prenom = await data.getPrenomFromSharedPreferences();
    date = await data.getDateNaissanceFromSharedPreferences();
    structure = await data.getStructureFromSharedPreferences();
    specialite = await data.getSpecialiteFromSharedPreferences();
    manipulatorModalite = await data.getModaliteFromSharedPreferences();
    manipulatorRadiologie = await data.getModaliteFromSharedPreferences();
    manipulatorADLI = await data.getAdeliFromSharedPreferences();
    manipulatorRPPS = await data.getRppsFromSharedPreferences();
    secretaryLogiciels = await data.getLogicielFromSharedPreferences();
    image = await data.getImageFromSharedPreferences();
    // medecinRadiologie = prefs.getString("medecinRadiologie") ?? '';
    // medecinRPPS = prefs.getString("medecinRPPS") ?? '';
    Telephone = await data.getPhoneFromSharedPreferences();
    Dress = await data.getAddressFromSharedPreferences();
    Ville = await data.getVilleFromSharedPreferences();
    // Typestructure = prefs.getString("Typestructure") ?? '';
    CodePostal = await data.getcodepostalFromSharedPreferences();
    rpps = await data.getRppsFromSharedPreferences();
    adli = await data.getAdeliFromSharedPreferences();
    logiciel = await data.getLogicielFromSharedPreferences();
    ursst = await data.getUrsaafFromSharedPreferences();
    _modaliteController.text = manipulatorModalite;
    _logicielController.text = logiciel;
    _emailController.text = email;
    _phoneController.text = Telephone;
    _addressController.text = Ville;
    _postalCodeController.text = CodePostal;
    _nomController.text = nom;
    _prenomController.text = Prenom;
    if (_isNbrRPPS) {
      _rpsController.text = rpps;
    } else {
      _rpsController.text = adli;
    }
    setState(() {
      if (_selectedSpecialty == 'Manipulateur_Radiologie') {
        _profileType = ProfileType.manipulator;
      } else if (_selectedSpecialty == 'Secrétaire_Médicale') {
        _profileType = ProfileType.secretary;
      } else if (_selectedSpecialty == 'Médecin_Radiologie') {
        _profileType = ProfileType.medecin;
      }
    });
    print("------------------------------------------------------");
    print(_selectedSpecialty);
    print(manipulatorModalite);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initlise();
  }

  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.symmetric(
                  vertical: Paddings.base,
                ),
                child: Column(
                  children: [
                    _buildEditImageProfile(),
                    Divider(
                      color: AppColors.primaryGray,
                      height: Spacing.doubleExtraLarge,
                    ),
                    _buildEditProfileForm(),
                  ],
                ),
              ),
            ),
          ),
          _buildSubmitBtn(),
        ],
      ),
    );
  }

  Widget _buildSubmitBtn() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryWhite,
        border: const Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlack.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Spacing.large,
      ),
      child: DefaultButton(
        text: 'Enregistrer',
        onPressed: () {
          uPDATE();
        },
      ),
    );
  }

  Widget _buildEditProfileForm() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "Nom complet",
                style: const TextStyle(
                  fontSize: FontSizes.base,
                  color: Colors.black87,
                ),
              ),
              Spacer()
            ],
          ),
          SizedBox(height: Spacing.xsmall),
          TextFieldUI(
            controller: _nomController,
            GetValue: (value) {
              setState(() {
                nom = value;
              });
            },
            hintText: 'Nom',
            icon: Remix.user_line,
          ),
          SizedBox(height: Spacing.base),
          TextFieldUI(
            controller: _prenomController,
            GetValue: (value) {
              setState(() {
                Prenom = value;
              });
            },
            hintText: 'Prenom',
            icon: Remix.user_line,
          ),
          SizedBox(height: Spacing.base),
          /*  UpdateProfileForm(
            adress: Dress,
            email: email,
            phone: Telephone,
            postal: CodePostal,
            onSaveEmail: (value) {
              setState(() {
                email = value.toString();
              });
            },
            onSaveNom: (value) {
              setState(() {
                nom = value.toString();
              });
            },
            onSaveAddress: (value) {
              setState(() {
                Dress = value.toString();
              });
            },
            onSavePhone: (value) {
              setState(() {
                Telephone = value.toString();
              });
            },
            onSavePostalCode: (value) {
              setState(() {
                CodePostal = value.toString();
              });
            },
          ),*/
          _buildEditProfileField(
            cont: _emailController,
            label: 'Email',
            value: 'EX: example@domain.com',
            icon: Remix.mail_line,
          ),
          _buildEditPhoneField(
            label: 'Téléphone',
          ),
          _buildEditProfileField(
            cont: _addressController,
            label: 'Ville',
            value: 'EX: 1234 Market St',
            icon: Remix.pin_distance_line,
          ),
          _buildEditProfileField(
            cont: _postalCodeController,
            label: 'Code postal',
            value: 'EX: 94102',
            icon: Remix.record_mail_line,
          ),
          ...registerUI(),
          SizedBox(height: Spacing.large),
        ],
      ),
    );
  }

  Widget _buildEditImageProfile() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Row(
        children: [
          _buildImageProfile(
            onPressed: () {
              _pickImage();
            },
          ),
          SizedBox(width: Spacing.large),

          /// full name and email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nom,
                  style: TextStyle(
                    fontSize: FontSizes.xl,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  Dress,
                  style: TextStyle(
                    fontSize: FontSizes.base,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: Spacing.xxsmall),
                OutlinedButtonUI(
                  width: 150,
                  fontSize: FontSizes.base,
                  borderColor: AppColors.primaryGray,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                20.0), // Add border radius
                          ),
                          content: const SizedBox(
                              height: 85,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.delete,
                                          color: AppColors.primaryBlue,
                                          size: 25), // Add delete icon
                                      SizedBox(width: 8),
                                      Text(
                                        "Supprimer le compte",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight
                                              .bold, // Make the text bold
                                          fontSize: 18, // Increase font size
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    "Êtes-vous sûr(e) de vouloir supprimer votre condidature ?",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ],
                              )),
                          actions: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context)
                                        .pop(); // Close the dialog
                                  },
                                  child: const Text('Annuler',
                                      style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    String result =
                                        await AuthController().DeleteUser();
                                    if (result == "ok") {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                LobbyScreen()),
                                      );
                                    } else {
                                      GeneralController().ErrorNotif(
                                          "Erreur", result, context);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: const Color.fromARGB(
                                        255,
                                        171,
                                        27,
                                        16), // Change text color to white
                                  ),
                                  child: const Text('Supprimer'),
                                ),
                              ],
                            )
                          ],
                        );
                      },
                    );
                  },
                  padding: EdgeInsets.symmetric(
                    vertical: Spacing.xsmall,
                  ),
                  text: 'Supprimer',
                )
              ],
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
      title: const Text('Modifier mon profil'),
    );
  }

  List<Widget> registerUI() {
    return [
      /// Date of birth
      InputDatePicker(
        hintText: 'Date de naissance',
        initialDate: DateTime.parse(date),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        onDateSelected: (dat) {
          setState(() {
            date = dat.toString().substring(0, 10);
          });
        },
      ),
      SizedBox(height: Spacing.base),

      /// specialty
      /*  DropdownButtonFormField<String>(
        hint: const Text('Spécialité'),
        decoration: InputStyles.primaryInputDecoration(
          hintText: '',
        ).copyWith(
          prefixIcon: const Icon(Remix.stethoscope_line),
        ),
        value: _selectedSpecialty,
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
      SizedBox(height: Spacing.base),*/

      if (_profileType == ProfileType.manipulator) ...[
        DropdownButtonFormField<String>(
          hint: const Text('Modalités pratiquées (facultatif)'),
          decoration: InputStyles.primaryInputDecoration(
            hintText: '',
          ).copyWith(
            prefixIcon: const Icon(Remix.pages_line),
          ),
          value: _modalites1.contains(manipulatorModalite)
              ? manipulatorModalite
              : null,
          items: const [
            DropdownMenuItem(
              value: 'Radiographies standarts',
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
              manipulatorModalite = value!;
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
            value: _modalites2.contains(manipulatorRadiologie)
                ? manipulatorRadiologie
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
              setState(() {
                manipulatorRadiologie = value!;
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
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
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
                  fillColor: MaterialStateProperty.all(AppColors.primaryGreen),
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
            manipulatorRPPS = value;
            print("///////////////");
            print(manipulatorRPPS);
          },
          controller: _rpsController,
          keyboardType: TextInputType.number,
          hintText: _isNbrRPPS ? 'N° RPPS' : 'N° ADELI',
          icon: Remix.id_card_line,
        ),
        SizedBox(height: Spacing.base),
      ],

      if (_profileType == ProfileType.secretary) ...[
        TextFieldUI(
          controller: _modaliteController,
          GetValue: (value) {},
          hintText: 'Modalités (facultatif)',
          icon: Remix.id_card_line,
        ),
        SizedBox(height: Spacing.base),
        TextFieldUI(
          controller: _logicielController,
          GetValue: (value) {},
          hintText: 'Logiciels connus (facultatif)',
          icon: Remix.mini_program_line,
        ),
        SizedBox(height: Spacing.base),
      ],

      if (_profileType == ProfileType.medecin) ...[
        MedicalInfoProfileForm(
          initalmedecinModalite2: "",
          initalmedecinRadilogie: medecinModalite,
          initalmedecinModalite: manipulatorModalite,
          initalmedecinRPPS: rpps,
          initalURSSF: ursst,
          medecinModalite: (value) {
            manipulatorModalite = value;
          },
          medecinRadilogie: (value) {
            manipulatorModalite = value;
          },
          medecinRPPS: (value) {
            print(value);
            rpps = value;
          },
          URSSF: (value) {},
        ),
      ],
    ];
  }

  Widget _buildImageProfile({
    required VoidCallback onPressed,
  }) {
    return Stack(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            margin: EdgeInsets.only(bottom: 16.0),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.transparent,
              backgroundImage: _imageFile != null
                  ? FileImage(File(_imageFile!.path)) as ImageProvider<Object>
                  : NetworkImage(image != ""
                          ? image
                          : "https://icons.veryicon.com/png/o/internet--web/prejudice/user-128.png")
                      as ImageProvider<Object>,
              child: _imageFile == null
                  ? Icon(
                      Icons.camera_alt,
                      color: Colors.transparent,
                    )
                  : Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(
                            _imageFile!.path,
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        if (_imageFile == null)
          Positioned(
            bottom: 0,
            right: 0,
            top: 0,
            left: 0,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryBlack.withOpacity(0.4),
              ),
              child: IconButton(
                icon: const Icon(
                  Remix.edit_2_line,
                  color: AppColors.primaryWhite,
                  size: FontSizes.xl4,
                ),
                onPressed: onPressed,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> uPDATE() async {
    String base64Image = '';
    if (_imageFile != null) {
      List<int> imageBytes = await _imageFile!.readAsBytes();
      base64Image = "data:image/jpeg;base64," + base64Encode(imageBytes);
    }
    String result = await AuthController().UpdateProfile(
      Phone: Telephone,
      Modalite: manipulatorModalite,
      RPPS: rpps,
      Logiciel: secretaryLogiciels,
      IBAN: "",
      SIRET: "",
      image: base64Image,
      email: _emailController.text,
      role: TypeMedical,
      nom: nom,
      prenom: Prenom,
      dateNaissance: date,
      specialite: specialite,
      telephone: Telephone,
      adresse: Dress,
      ville: _addressController.text,
      codePostal: _postalCodeController.text,
    );

    if (result == "ok") {
      GeneralController().sucessNotif(
          "sucess", "mise a jour de profile bien acomplis", context);
    } else {
      GeneralController().ErrorNotif("Erreur", result, context);
    }
  }

  Widget _buildEditPhoneField({required String label}) {
    return Container(
      margin: EdgeInsets.only(bottom: Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Spacing.xsmall),
          PhoneInput(
            onChange: (value) {
              setState(() {
                Telephone = value;
              });
            },
            value: _phoneController,
          ),
        ],
      ),
    );
  }

  Widget _buildEditProfileField(
      {required String label,
      required String value,
      required IconData icon,
      int totalLines = 1,
      required TextEditingController cont}) {
    return Container(
      margin: EdgeInsets.only(bottom: Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Spacing.xsmall),
          TextField(
            controller: cont,
            maxLines: totalLines,
            decoration: InputStyles.primaryInputDecoration(
              hintText: value,
            ).copyWith(
              prefixIcon: Icon(icon),
            ),
          ),
        ],
      ),
    );
  }
}
