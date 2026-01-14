import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/abonnement.dart';
import 'package:radiologieapp/backend/etablissement.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/core/data/modalites_lists.dart';
import 'package:radiologieapp/presentation/screens/cabinet/add_etablissement_screen.dart';
import 'package:radiologieapp/presentation/widgets/day_hours_selection_box.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/list_tile_checkbox.dart';
import 'package:radiologieapp/presentation/widgets/price_range_selector.dart';
import 'package:radiologieapp/presentation/widgets/simple_cols.dart';
import 'package:radiologieapp/presentation/widgets/simple_map_location.dart';
import 'package:multi_dropdown/multiselect_dropdown.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/calendar.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/rounded_container.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:remixicon/remixicon.dart';
import 'package:http/http.dart' as http;
import 'package:multi_image_picker_plus/multi_image_picker_plus.dart';
import 'package:another_transformer_page_view/another_transformer_page_view.dart'; // Import the new package

enum AnnounceStep { stepOne, stepTwo, stepThree }

class AddAnounceScreen extends StatefulWidget {
  const AddAnounceScreen({super.key});

  @override
  State<AddAnounceScreen> createState() => _AddAnounceScreenState();
}

class _AddAnounceScreenState extends State<AddAnounceScreen> {
  final GlobalKey<_StepTwoHoursSelectionState> _stepTwoHoursSelectionKey =
      GlobalKey<_StepTwoHoursSelectionState>();

  // Example method to trigger rebuild
  void _rebuildStepTwoHoursSelection() {
    _stepTwoHoursSelectionKey.currentState?.rebuildWidget();
  }

  final GlobalKey<_StepTwoHoursSelectionState> _threerebuild =
      GlobalKey<_StepTwoHoursSelectionState>();

  void _rebuildthree() {
    _threerebuild.currentState?.rebuildWidget();
  }

  AnnounceStep _currentStep = AnnounceStep.stepOne;
  Etablissement? etablissement;
  Abonnement? abonnementselected;

  String specialite = '';
  String typeRecherche = '';
  List<String> modalite = [];
  String titre = '';
  String description = '';
  String remunaration = '';
  String startdate = '';
  String enddate = '';
  String starthour = '';
  String endhour = '';
  List<DateTime> days = [];
  List<TimeOfDay?> startTimes = [];
  List<TimeOfDay?> endTimes = [];
  List<XFile>? imageFileList = [];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  PageController _pageController = PageController();
  int _currentPageIndex = 0;
  final int _totalPages = 3; // Number of pages

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _currentPageIndex,
              children: [
                StepOneOfferDetails(
                  setabonnement: (value) {
                    setabonnemet(value);
                  },
                  key: ValueKey<int>(0),
                  setimages: (value) {
                    setimages(value);
                  },
                  setContra: (value) {
                    setContra(value);
                  },
                  setDescription: (value) {
                    setDescription(value);
                  },
                  setEndDate: (value) {
                    setEndDate(value);
                  },
                  setEndHour: (value) {
                    setEndHour(value);
                  },
                  setEtablissement: (value) {
                    setEtablissement(value);
                  },
                  setModalite: (value) {
                    setModalite(value);
                  },
                  setRemunaration: (value) {
                    setRemunaration(value);
                  },
                  setStartDate: (value) {
                    setStartDate(value);
                  },
                  setStartHour: (value) {
                    setStartHour(value);
                  },
                  setTitre: (value) {
                    setTitre(value);
                  },
                  setTypeRecherche: (value) {
                    setTypeRecherche(value);
                  },
                ),
                StepTwoHoursSelection(
                  key: _stepTwoHoursSelectionKey,
                  update: (day, start, end) {
                    settiming(day, start, end);
                  },
                  startDate: startdate != ''
                      ? DateTime.parse(startdate)
                      : DateTime.parse("1999-01-01"),
                  endDate: enddate != ''
                      ? DateTime.parse(enddate)
                      : DateTime.parse("1999-01-01"),
                ),
                StepTreeRecap(
                  key: _threerebuild,
                  days: days,
                  endTimes: endTimes,
                  startTimes: startTimes,
                  contra: specialite,
                  description: description,
                  enddate: enddate,
                  endhour: endhour,
                  etablissement: etablissement,
                  modalite: modalite,
                  remunaration: remunaration,
                  startdate: startdate,
                  starthour: starthour,
                  titre: titre,
                  typeRecherche: typeRecherche,
                  setimages: imageFileList,
                ),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  void _goToNextStep() {
    if (_currentPageIndex < _totalPages - 1) {
      setState(() {
        _currentPageIndex++;
      });
    }
  }

  void _goToPreviousStep() {
    if (_currentPageIndex > 0) {
      setState(() {
        _currentPageIndex--;
        if (_currentPageIndex == 2) {
          _currentStep = AnnounceStep.stepTwo;
        } else {
          _currentStep = AnnounceStep.stepOne;
        }
      });
    }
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
              text: _currentStep == AnnounceStep.stepOne
                  ? 'Annuler'
                  : 'Précédent',
              onPressed: () {
                if (_currentStep != AnnounceStep.stepOne) {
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
              text: _currentStep == AnnounceStep.stepOne
                  ? 'Étape suivante'
                  : _currentStep == AnnounceStep.stepTwo
                      ? 'Récapitulatif'
                      : 'Publier',
              onPressed: () {
                if (_currentStep == AnnounceStep.stepOne) {
                  if (etablissement == null) {
                    GeneralController().ErrorNotif(
                        "Erreur", "etablissement est vide.", context);
                    return;
                  }
                  if (specialite.isEmpty) {
                    GeneralController()
                        .ErrorNotif("Erreur", "La contrat est vide.", context);
                    return;
                  }
                  if (typeRecherche.isEmpty) {
                    GeneralController().ErrorNotif(
                        "Erreur", "Le type de recherche est vide.", context);
                    return;
                  }
                  if (modalite.isEmpty) {
                    GeneralController()
                        .ErrorNotif("Erreur", "La modalité est vide.", context);
                    return;
                  }
                  if (titre.isEmpty) {
                    GeneralController()
                        .ErrorNotif("Erreur", "Le titre est vide.", context);
                    return;
                  }
                  if (description.isEmpty) {
                    GeneralController().ErrorNotif(
                        "Erreur", "La description est vide.", context);
                    return;
                  }

                  if (startdate.isEmpty) {
                    GeneralController().ErrorNotif(
                        "Erreur", "La date de début est vide.", context);
                    return;
                  }
                  if (enddate.isEmpty) {
                    GeneralController().ErrorNotif(
                        "Erreur", "La date de fin est vide.", context);
                    return;
                  }
                  _goToNextStep();
                  _rebuildStepTwoHoursSelection();
                  _currentStep = AnnounceStep.stepTwo;
                }
                if (_currentStep == AnnounceStep.stepTwo) {
                  if (startTimes.contains(null) || endTimes.contains(null)) {
                    GeneralController()
                        .ErrorNotif("Erreur", "Remplir tout les date", context);
                    return;
                  } else {
                    _goToNextStep();
                    _currentStep = AnnounceStep.stepThree;
                    _rebuildthree();
                  }
                } else {
                  // TODO: submit form
                  context.goNamed('cabinet_annonces');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Color.fromARGB(255, 236, 250, 251),
      leading: IconButton(
        icon: const Icon(
          Remix.arrow_left_line,
          color: Colors.black,
          size: FontSizes.xl4,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      title: Text(
        _currentStep == AnnounceStep.stepOne
            ? 'Definir votre annonce'
            : _currentStep == AnnounceStep.stepTwo
                ? 'Valider les créneaux'
                : 'Récapitulatif',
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
            '${_currentStep.index + 1} / 3',
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: AppColors.primaryBlack,
            ),
          ),
        ),
      ],
    );
  }

  void setEtablissement(Etablissement? value) {
    setState(() {
      etablissement = value;
    });
  }

  void setabonnemet(Abonnement? value) {
    setState(() {
      abonnementselected = value;
    });
  }

  void setContra(String value) {
    setState(() {
      specialite = value;
    });
  }

  void setimages(List<XFile>? value) {
    setState(() {
      imageFileList = value;
    });
  }

  void setTypeRecherche(String value) {
    setState(() {
      typeRecherche = value;
    });
  }

  void setModalite(List<String> value) {
    setState(() {
      modalite = value;
    });
  }

  void setTitre(String value) {
    setState(() {
      titre = value;
    });
  }

  void setDescription(String value) {
    setState(() {
      description = value;
    });
  }

  void setRemunaration(String value) {
    setState(() {
      remunaration = value;
    });
  }

  void setStartDate(String value) {
    setState(() {
      startdate = value;
    });

    print("++++++++++++++--------------");
    print(startdate);
  }

  void setEndDate(String value) {
    setState(() {
      enddate = value;
    });

    print("++++++++++++++");
    print(enddate);
  }

  void setStartHour(String value) {
    setState(() {
      starthour = value;
    });
  }

  void setEndHour(String value) {
    setState(() {
      endhour = value;
    });
  }

  void settiming(
    List<DateTime> dates,
    List<TimeOfDay?> start,
    List<TimeOfDay?> end,
  ) {
    print(dates);
    print(start);
    print(end);
    setState(() {
      days = dates;
      startTimes = start;
      endTimes = end;
    });
  }

  List<Map<String, String>> createHorairesList() {
    List<Map<String, String>> horaires = [];

    for (int i = 0; i < days.length; i++) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(days[i]);
      String formattedStartTime = startTimes[i]!.format(context);
      String formattedEndTime = endTimes[i]!.format(context);
      horaires.add({
        "date": formattedDate,
        "HeureDebut": formattedStartTime,
        "HeureFin": formattedEndTime
      });
    }

    return horaires;
  }

  Addoffer() async {
    try {
      final body = jsonEncode({
        "images": [],
        "title": titre,
        "modalite": modalite,
        "Specialite": specialite,
        "description": description,
        //"location": "Valhala",
        //"TypeContratId":1,
        "horaire": createHorairesList(),
        "AbonnementId": 1,
        "EtablissementId": etablissement!.id.toString(),
        "salary": 5800.55,
        "startDate": "2023-12-2",
        "endDate": "2023-12-15",
        "postedBy": 1
      });

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });
      final response = await http.post(
        Uri.parse("$apiurl/Auth/Register"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['status'].toString() == "true") {
        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }
}

class StepTreeRecap extends StatefulWidget {
  final Etablissement? etablissement;
  final String contra;
  final String typeRecherche;
  final List<String> modalite;
  final String titre;
  final String description;
  final String remunaration;
  final String startdate;
  final String enddate;
  final String starthour;
  final String endhour;
  List<DateTime> days = [];
  List<TimeOfDay?> startTimes = [];
  List<TimeOfDay?> endTimes = [];
  List<XFile>? setimages;

  StepTreeRecap({
    Key? key,
    required this.etablissement,
    required this.contra,
    required this.typeRecherche,
    required this.modalite,
    required this.titre,
    required this.description,
    required this.remunaration,
    required this.startdate,
    required this.enddate,
    required this.starthour,
    required this.days,
    required this.startTimes,
    required this.endTimes,
    required this.endhour,
    required this.setimages,
  }) : super(key: key);

  @override
  _StepTreeRecapState createState() => _StepTreeRecapState();
}

class _StepTreeRecapState extends State<StepTreeRecap> {
  void rebuildWidgetthree() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    print('Etablissement: ${widget.etablissement}');
    print('Contra: ${widget.contra}');
    print('Type Recherche: ${widget.typeRecherche}');
    print('Modalite: ${widget.modalite}');
    print('Titre: ${widget.titre}');
    print('Description: ${widget.description}');
    print('Remunaration: ${widget.remunaration}');
    print('Start Date: ${widget.startdate}');
    print('End Date: ${widget.enddate}');
    print('Start Hour: ${widget.starthour}');
    print('End Hour: ${widget.endhour}');
    print('Days: ${widget.days}');
    print('Start Times: ${widget.startTimes}');
    print('End Times: ${widget.endTimes}');
    print('Images: ${widget.setimages}');
    return Container(
      color: AppColors.primaryWhite,
      child: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.symmetric(
            vertical: Paddings.base,
          ),
          child: Column(
            children: [
              _buildRecapInfo(),
              Divider(
                color: AppColors.primaryGray,
                height: Spacing.extraLarge,
              ),
              _etablissementDetails(),
              // Divider(
              //   color: AppColors.primaryGray,
              //   height: Spacing.extraLarge,
              // ),
              // _buildLogicielDetails(),
              Divider(
                color: AppColors.primaryGray,
                height: Spacing.extraLarge,
              ),
              _buildSpecialite(),
              Divider(
                color: AppColors.primaryGray,
                height: Spacing.extraLarge,
              ),
              _buildLocation(),
              Divider(
                color: AppColors.primaryGray,
                height: Spacing.extraLarge,
              ),
              _buildHoraires(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialite() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Type de contrat',
            padding: EdgeInsets.zero,
          ),
          SizedBox(height: 8),
          Text(
            widget.contra,
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _etablissementDetails() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Etablissement',
            padding: EdgeInsets.zero,
          ),
          SizedBox(height: 8),
          Text(
            widget.etablissement!.nom.toString(),
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Localisation',
            padding: EdgeInsets.zero,
          ),
          Text(
            widget.etablissement!.adresse,
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
          SizedBox(height: Spacing.base),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(
              color: AppColors.primaryWhite,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            width: double.infinity,
            height: 170,
            child: SimpleMapLocation(
              location: LatLng(widget.etablissement!.latitude,
                  widget.etablissement!.lontitude),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoraires() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Horaires',
            style: TextStyle(
              fontSize: FontSizes.xl,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Column(
            children: [
              for (int i = 0; i < widget.days.length; i++)
                SimpleCols(
                  items: [
                    widget.days[i].toString().substring(0, 10),
                    widget.startTimes[i].toString().substring(10, 15) +
                        ' / ' +
                        widget.endTimes[i].toString().substring(10, 15),
                  ],
                ),
            ],
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLogicielDetails() {
    return Container(
      padding: EdgeInsets.all(Paddings.base),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTitle(
            title: 'Logiciel cabinet',
            padding: EdgeInsets.zero,
          ),
          SizedBox(height: 8),
          Text(
            'Medimust',
            style: TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecapInfo() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      child: Column(
        children: [
          DefaultTitle(
            padding: EdgeInsets.zero,
            title: 'Récapitulatif de votre annonce',
          ),
          SizedBox(height: Spacing.base),
          _buildRecapRow(
            title: 'Salaire par jour',
            value: widget.remunaration + " €",
          ),
          /* _buildRecapRow(
            title: 'Rétrocession moyenne par jour',
            value: '€202.45',
          ),
          _buildRecapRow(
            title: 'Commission moyenne par jour',
            value: '€13.00',
          ),*/
        ],
      ),
    );
  }

  Widget _buildRecapRow({
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: Paddings.xs),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: FontSizes.sm,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: FontSizes.base,
              color: AppColors.primaryBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StepTwoHoursSelection extends StatefulWidget {
  DateTime startDate;
  DateTime endDate;
  void Function(
    List<DateTime>,
    List<TimeOfDay?>,
    List<TimeOfDay?>,
  ) update;
  StepTwoHoursSelection({
    Key? key,
    required this.startDate,
    required this.endDate,
    required this.update,
  }) : super(key: key);

  @override
  _StepTwoHoursSelectionState createState() => _StepTwoHoursSelectionState();
}

class _StepTwoHoursSelectionState extends State<StepTwoHoursSelection> {
  List<DateTime> days = [];
  List<TimeOfDay?> startTimes = [];
  List<TimeOfDay?> endTimes = [];
  void rebuildWidget() {
    setState(() {
      print("--------------------------------");
      print(widget.startDate);
      print(widget.endDate);

      days = List.generate(
        widget.endDate.difference(widget.startDate).inDays + 1,
        (index) => widget.startDate.add(Duration(days: index)),
      );
      startTimes = List.generate(days.length, (index) => null);
      endTimes = List.generate(days.length, (index) => null);

      Future.delayed(Duration(seconds: 2), () {
        widget.update(
            days, startTimes, endTimes); // Ensure `widget` is available
      });
    });
  }

  @override
  void initState() {
    super.initState();
    print("--------------------------------");
    print(widget.startDate);
    print(widget.endDate);

    days = List.generate(
      widget.endDate.difference(widget.startDate).inDays + 1,
      (index) => widget.startDate.add(Duration(days: index)),
    );
    startTimes = List.generate(days.length, (index) => null);
    endTimes = List.generate(days.length, (index) => null);

    Future.delayed(Duration(seconds: 2), () {
      widget.update(days, startTimes, endTimes); // Ensure `widget` is available
    });
  }

  void printTimes() {
    for (int i = 0; i < days.length; i++) {
      String startTimeText = startTimes[i]?.format(context) ?? 'Not set';
      String endTimeText = endTimes[i]?.format(context) ?? 'Not set';

      print(
          '${DateFormat.yMMMd().format(days[i])} - Start: $startTimeText, End: $endTimeText');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
        child: Column(
          children: [
            ...days.map((day) {
              int index = days.indexOf(day);
              return DayTimeSelection(
                key: ValueKey(day),
                day: day,
                onStartTimeSelected: (time) {
                  setState(() {
                    startTimes[index] = time;
                  });
                  widget.update(days, startTimes, endTimes);
                },
                onEndTimeSelected: (time) {
                  setState(() {
                    endTimes[index] = time;
                  });
                  widget.update(days, startTimes, endTimes);
                },
              );
            }).toList(),
            /*  ElevatedButton(
              onPressed: printTimes,
              child: Text('Print Times'),
            ),*/
          ],
        ),
      ),
    );
  }
}

class DayTimeSelection extends StatefulWidget {
  final DateTime day;
  final ValueChanged<TimeOfDay> onStartTimeSelected;
  final ValueChanged<TimeOfDay> onEndTimeSelected;

  const DayTimeSelection({
    Key? key,
    required this.day,
    required this.onStartTimeSelected,
    required this.onEndTimeSelected,
  }) : super(key: key);

  @override
  _DayTimeSelectionState createState() => _DayTimeSelectionState();
}

class _DayTimeSelectionState extends State<DayTimeSelection> {
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final initialTime = TimeOfDay.now();
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            timePickerTheme: TimePickerThemeData(
              dialBackgroundColor: Colors.green[50],
              dialTextColor: Colors.green[800],
              hourMinuteColor: MaterialStateColor.resolveWith((states) =>
                  states.contains(MaterialState.selected)
                      ? Colors.green[800]!
                      : Colors.green[100]!),
              hourMinuteTextColor: MaterialStateColor.resolveWith((states) =>
                  states.contains(MaterialState.selected)
                      ? Colors.white
                      : Colors.green[800]!),
            ),
            useMaterial3: false,
            colorScheme: ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              surface: Colors.green[50]!,
              onSurface: Colors.green[800]!,
            ),
          ),
          child: child!,
        );
      },
    );
    if (selectedTime != null) {
      setState(() {
        if (isStartTime) {
          _startTime = selectedTime;
          widget.onStartTimeSelected(selectedTime);
        } else {
          _endTime = selectedTime;
          widget.onEndTimeSelected(selectedTime);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.0),
      padding: EdgeInsets.all(8), // Optional, add padding inside the container
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 4,
            offset: Offset(0, 2), // Changes the shadow position
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat.yMMMd().format(widget.day),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8.0),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTime(context, true),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primaryGreen),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(
                        child: Text(
                          _startTime != null
                              ? _startTime!.format(context)
                              : 'Select Start Time',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.primaryGreen),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTime(context, false),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primaryGreen),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(
                        child: Text(
                          _endTime != null
                              ? _endTime!.format(context)
                              : 'Select End Time',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.primaryGreen),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StepOneOfferDetails extends StatefulWidget {
  final Function(Etablissement?) setEtablissement;
  final Function(Abonnement?) setabonnement;
  final Function(String) setContra;
  final Function(String) setTypeRecherche;
  final Function(List<String>) setModalite;
  final Function(String) setTitre;
  final Function(String) setDescription;
  final Function(String) setRemunaration;
  final Function(String) setStartDate;
  final Function(String) setEndDate;
  final Function(String) setStartHour;
  final Function(String) setEndHour;
  final Function(List<XFile>?) setimages;

  const StepOneOfferDetails({
    Key? key,
    required this.setEtablissement,
    required this.setabonnement,
    required this.setContra,
    required this.setimages,
    required this.setTypeRecherche,
    required this.setModalite,
    required this.setTitre,
    required this.setDescription,
    required this.setRemunaration,
    required this.setStartDate,
    required this.setEndDate,
    required this.setStartHour,
    required this.setEndHour,
  }) : super(key: key);

  @override
  State<StepOneOfferDetails> createState() => _StepOneOfferDetailsState();
}

class _StepOneOfferDetailsState extends State<StepOneOfferDetails>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  TextEditingController conttext = TextEditingController();
  TextEditingController contdescription = TextEditingController();

  double _value = 100;
  bool _useDefaultContract = true;
  bool _isParJour = true;
  List<Etablissement> _etablissements = [];
  List<ContractType> _contractTypes = [];
  List<Abonnement> _AbonementTypes = [];
  Abonnement? abonnementselected;
  String? specialite;
  Etablissement? selectedetablissement;
  String typeRecherche = '';
  List<String> modalite = [];
  String titre = '';
  String description = '';
  String remunaration = '';
  String startdate = '';
  String enddate = '';
  String starthour = '';
  String endhour = '';
  Future<void> fetchJobs() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Offre/getEtablissements'));

      if (response.statusCode == 200) {
        final List<dynamic> etablissementsData =
            json.decode(response.body)['Etablissements'];
        setState(() {
          _etablissements = etablissementsData
              .map((etablissement) => Etablissement.fromJson(etablissement))
              .toList();
        });
        print('Etablissements fetched: ${_etablissements.length}');
      } else {
        throw Exception('Failed to load etablissements');
      }
    } catch (e) {
      print('Error fetching etablissements: $e');
    }
  }

  Future<void> fetchContra() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Offre/getContractTypes'));

      if (response.statusCode == 200) {
        final List<dynamic> etablissementsData =
            json.decode(response.body)['contractTypes'];
        setState(() {
          _contractTypes = etablissementsData
              .map((etablissement) => ContractType.fromJson(etablissement))
              .toList();
        });
        print('Etablissements fetched: ${_etablissements.length}');
      } else {
        throw Exception('Failed to load etablissements');
      }
    } catch (e) {
      print('Error fetching etablissements: $e');
    }
  }

  Future<void> fetchabonement() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Offre/getAbonnements'));

      if (response.statusCode == 200) {
        final List<dynamic> etablissementsData =
            json.decode(response.body)['Abonnements'];
        setState(() {
          _AbonementTypes = etablissementsData
              .map((etablissement) => Abonnement.fromJson(etablissement))
              .toList();
        });
        print('Etablissements fetched: ${_etablissements.length}');
      } else {
        throw Exception('Failed to load etablissements');
      }
    } catch (e) {
      print('Error fetching etablissements: $e');
    }
  }

  List<XFile>? imageFileList = [];

  void selectImages() async {
    final ImagePicker imagePicker = ImagePicker();
    imageFileList = await imagePicker.pickMultiImage();

    if (imageFileList != null) {
      for (var imageFile in imageFileList!) {
        List<int> imageBytes = await imageFile.readAsBytes();
        String base64Image = base64Encode(imageBytes);
      }
    }

    setState(() {
      imageFileList;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchJobs();
    fetchContra();
    fetchabonement();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: Paddings.base,
        ),
        child: Column(
          children: [
            /// Etablissement selection
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildEtablissement(context);
                  },
                );
              },
              child: _boxRow(
                title: 'Votre etablissement',
                value: selectedetablissement?.nom ?? 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildEtablissement(context);
                  },
                );
              },
              child: _boxRow(
                title: 'Votre etablissement',
                value: selectedetablissement?.nom ?? 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),

            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return StatefulBuilder(builder: (context, setSheetState) {
                      return _buildSelectContactSheet(
                          context: context, setSheetState: setSheetState);
                    });
                  },
                );
              },
              child: _boxRow(
                title: 'Type de contrat',
                value: specialite ?? 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),

            /// Urgence selection
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildSelecUrgenceSheet(context);
                  },
                );
              },
              child: _boxRow(
                title: 'Type de recherche',
                value: typeRecherche != '' ? typeRecherche : 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildSelectModaliteSheet();
                  },
                );
              },
              child: _boxRow(
                title: 'Choisir une modalités',
                value:
                    modalite.isEmpty ? 'Unchoisi' : "${modalite.length} choisi",
              ),
            ),
            SizedBox(height: Spacing.base),
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildAjouterTitreSheet(context);
                  },
                );
              },
              child: _boxRow(
                title: 'Ajouter un titre',
                value: titre != '' ? titre : 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return _buildAjouterDescriptionSheet(context);
                  },
                );
              },
              child: _boxRow(
                title: 'Ajouter une description',
                value: description != '' ? description : 'Unchoisi',
              ),
            ),
            SizedBox(height: Spacing.base),
            RoundedContainer(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return StatefulBuilder(
                      builder: (context, setSheetState) {
                        return _renumerationBottomSheet(setSheetState);
                      },
                    );
                  },
                );
              },
              child: _boxRow(
                title: 'Rémunération',
                value: _value.toString() + " euro",
              ),
            ),
            SizedBox(height: Spacing.base), _buildImagePicker(),
            SizedBox(height: Spacing.base),
            _rangeCalendar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectContactSheet({
    required BuildContext context,
    required StateSetter setSheetState,
  }) {
    return ModalSheetWrapper(
      title: 'Sélectionner un contract',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Paddings.base),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    hint: const Text('Sélectionner un type'),
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: '',
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: "Médecin_Radiologie",
                        child: Text('Médecin_Radiologie'),
                      ),
                      DropdownMenuItem<String>(
                        value: "Secrétaire_Médicale",
                        child: Text('Secrétaire_Médicale'),
                      ),
                      DropdownMenuItem<String>(
                        value: "Manipulateur_Radiologie",
                        child: Text('Manipulateur_Radiologie'),
                      ),
                    ],
                    onChanged: (String? value) {
                      setState(() {
                        specialite = value;
                      });
                      widget.setContra(specialite ?? '');
                    },
                  ),

                  // use default contract ot upload your own
                  SizedBox(height: Spacing.base),
                  Row(
                    children: [
                      const Text(
                        'Utiliser un contrat par défaut',
                        style: TextStyle(
                          fontSize: FontSizes.base,
                          color: Colors.black54,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        activeColor: AppColors.primaryBlue,
                        value: _useDefaultContract,
                        onChanged: (value) {
                          setState(() {
                            _useDefaultContract = value;
                          });
                          setSheetState(() {});
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: Spacing.base),
                  if (!_useDefaultContract)
                    OutlinedButtonUI(
                      text: 'Télécharger un contrat',
                      onPressed: () {},
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Confirmer',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAjouterDescriptionSheet(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Ajouter une description',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Paddings.base),
              child: Column(
                children: [
                  TextFormField(
                    controller: contdescription,
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: 'Description de l\'annonce',
                    ),
                    maxLines: 5,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Confirmer',
              onPressed: () {
                description = contdescription.text;
                widget.setDescription(contdescription.text);
                Navigator.of(context).pop();
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAjouterTitreSheet(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Ajouter un titre',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Paddings.base),
              child: Column(
                children: [
                  TextFormField(
                    controller: conttext,
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: 'Titre de l\'annonce',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Confirmer',
              onPressed: () {
                titre = conttext.text;
                widget.setTitre(conttext.text);
                Navigator.of(context).pop();
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _renumerationBottomSheet(StateSetter setSheetState) {
    return Container(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              vertical: Paddings.large,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Paddings.base,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quel rémunération recherchez-vous ?',
                          style: TextStyle(
                            fontSize: FontSizes.lg,
                            color: AppColors.primaryBlack,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Spacing.xsmall),
                        Row(
                          children: [
                            const Text(
                              'À partir de',
                              style: TextStyle(
                                fontSize: FontSizes.base,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(width: 4),
                            // price range selector
                            GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: () {
                                // show popup
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: const Text('Type de rémunération'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ListTile(
                                            title: const Text('Jour'),
                                            onTap: () {
                                              setState(() {
                                                _isParJour = true;
                                              });
                                              setSheetState(() {});
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                          ListTile(
                                            title: const Text('Demi-journée'),
                                            onTap: () {
                                              setState(() {
                                                _isParJour = false;
                                              });
                                              setSheetState(() {});
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    '${_value.toInt()}€ / ${_isParJour ? 'jour' : 'demi-journée'}',
                                    style: const TextStyle(
                                      fontSize: FontSizes.base,
                                      color: AppColors.primaryBlack,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  // arrow down
                                  const Icon(
                                    Remix.arrow_down_s_line,
                                    size: FontSizes.xl,
                                    color: AppColors.primaryBlack,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: Spacing.large),
                        // price range selector
                        PriceRangeSelector(
                          color: AppColors.primaryBlue,
                          value: _value,
                          onChanged: (value) {
                            setState(() {
                              _value = value;
                            });
                            widget.setRemunaration(_value.toStringAsFixed(0));
                            setSheetState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectModaliteSheet() {
    final MultiSelectController<String> _controller = MultiSelectController();

    return ModalSheetWrapper(
      title: 'Sélectionner les modalités',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.symmetric(
                vertical: 8.0), // Add vertical padding
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // MultiSelectDropDown
                MultiSelectDropDown(
                  animateSuffixIcon: true,
                  controller: _controller,
                  onOptionSelected: (selectedOptions) {
                    modalite = [];
                    for (ValueItem<String> v in selectedOptions) {
                      modalite.add(v.label);
                    }
                    widget.setModalite(modalite);
                    setState(() {});
                  },
                  options: annoncesModalites.map((String contra) {
                    return ValueItem(
                      value: contra,
                      label: contra,
                    );
                  }).toList(),
                  maxItems: 100,
                  selectionType: SelectionType.multi,
                  chipConfig: const ChipConfig(
                      wrapType: WrapType.wrap,
                      backgroundColor: AppColors.primaryGreen),
                  dropdownHeight: 300,
                  optionTextStyle: const TextStyle(
                    fontSize: 16,
                    color: Colors.black, // Customize text color
                  ),
                  selectedOptionIcon: const Icon(
                    Icons.check_circle,
                    color:
                        AppColors.primaryGreen, // Customize selected icon color
                  ),
                ),

                const SizedBox(
                    height:
                        8.0), // Spacing between dropdown and selected options
                // Display selected options
              ],
            ),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Confirmer',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelecUrgenceSheet(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Comment qualifieriez-vous votre recherche ?',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Paddings.base),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    hint: const Text('Sélectionner un type'),
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: '',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Annonce Urgente',
                        child: Text('Annonce Urgente'),
                      ),
                      DropdownMenuItem(
                        value: 'Remonter l’annonce',
                        child: Text('Remonter l’annonce '),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        typeRecherche = value ?? '';
                        widget.setTypeRecherche(value ?? "");
                      });
                    },
                  ),

                  /// Note
                  SizedBox(height: Spacing.base),
                  const Text(
                    'Seuls les profils premium peuvent accéder aux annonces urgentes',
                    style: TextStyle(
                      fontSize: FontSizes.sm,
                      color: Colors.black54,
                    ),
                  ),

                  /// more info
                  SizedBox(height: Spacing.base),
                  const Text(
                    'Les annonces urgentes et remontées sont boostées et apparaissent en priorité dans les résultats de recherche, pour €10.00 par mois vous pouvez accéder à toutes les annonces urgentes et remontées.',
                    style: TextStyle(
                      fontSize: FontSizes.sm,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Confirmer',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtablissement(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Sélectionner un établissement',
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  DropdownButtonFormField<Etablissement>(
                    hint: const Text('Sélectionner un établissement'),
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: '',
                    ),
                    items: _etablissements.map((Etablissement etablissement) {
                      return DropdownMenuItem<Etablissement>(
                        value: etablissement,
                        child: Text(etablissement.nom),
                      );
                    }).toList(),
                    onChanged: (Etablissement? value) {
                      setState(() {
                        selectedetablissement = value;
                      });
                      widget.setEtablissement(selectedetablissement);
                    },
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: DefaultButton(
              color: Colors.blue,
              text: 'Confirmer',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildabonnement(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Sélectionner un abonnement',
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  DropdownButtonFormField<Abonnement>(
                    hint: const Text('Sélectionner un abonnement'),
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: '',
                    ),
                    items: _AbonementTypes.map((Abonnement etablissement) {
                      return DropdownMenuItem<Abonnement>(
                        value: abonnementselected,
                        child: Text(etablissement.name),
                      );
                    }).toList(),
                    onChanged: (Abonnement? value) {
                      setState(() {
                        abonnementselected = value;
                      });
                      widget.setabonnement(abonnementselected);
                    },
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: DefaultButton(
              color: Colors.blue,
              text: 'Confirmer',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectEtablissementSheet(BuildContext context) {
    return ModalSheetWrapper(
      title: 'Sélectionner un établissement',
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _etablissements.length,
              itemBuilder: (context, index) {
                return ListTileCheckbox(
                  title: _etablissements[index],
                  icon: Remix.building_2_line,
                  onTap: (value) {
                    widget.setEtablissement(value);

                    selectedetablissement = value;
                    for (int o = 0; o < _etablissements.length; o++) {
                      if (o == index) {
                        _etablissements[index].selected = true;
                      } else {
                        _etablissements[index].selected = false;
                      }
                    }
                    setState(() {});
                  },
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.base,
            ),
            child: Column(
              children: [
                DefaultButton(
                  color: AppColors.primaryBlue,
                  text: 'Confirmer',
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                SizedBox(height: Spacing.base),
                // add new btn
                GhostButton(
                  text: 'Créer un établissement',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => AddEtablissementScreen()),
                    );
                    //context.pushNamed('cabinet_add_etablissement');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rangeCalendar() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Paddings.base,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryWhite,
        borderRadius: BorderRadius.all(Radius.circular(16)),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primaryGray,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
              vertical: Paddings.large,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Période de recherche',
                  style: TextStyle(
                    fontSize: FontSizes.sm,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  'À définir',
                  style: TextStyle(
                    fontSize: FontSizes.base,
                    color: AppColors.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          const Divider(
            color: AppColors.primaryGray,
            height: 1,
          ),
          Padding(
            padding: EdgeInsets.all(Paddings.base),
            child: Calendar(enddate: (value) {
              setState(() {
                enddate = value;
              });
              widget.setEndDate(enddate);
            }, startdate: (value) {
              setState(() {
                startdate = value;
              });
              widget.setStartDate(startdate);
            }),
          ),
        ],
      ),
    );
  }

  Widget _boxRow({
    required String title,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: FontSizes.sm,
            color: Colors.black54,
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: FontSizes.base,
                color: AppColors.primaryBlack,
              ),
            ),
            SizedBox(width: Spacing.xxsmall),
            const Icon(
              Remix.arrow_down_s_line,
              size: FontSizes.xl,
              color: AppColors.primaryBlack,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        GestureDetector(
          onTap: selectImages,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey[200],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library, color: AppColors.primaryGreen),
                SizedBox(width: 10),
                Text(
                  'Sélectionner des images',
                  style: TextStyle(color: AppColors.primaryGreen),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),
        _buildSelectedImagesPreview(),
      ],
    );
  }

  Widget _buildSelectedImagesPreview() {
    if (imageFileList == null || imageFileList!.isEmpty) {
      return Container(); // No images selected yet
    }

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      physics: NeverScrollableScrollPhysics(),
      children: List.generate(imageFileList!.length, (index) {
        XFile imageFile = imageFileList![index];
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10), // Rounded corners
              child: Image.file(
                File(imageFile.path),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    imageFileList!.removeAt(index);
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
