import 'dart:convert';

import 'package:google_places_flutter/model/prediction.dart';
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/core/data/modalites_lists.dart';
import 'package:radiologieapp/presentation/providers/account_type_provider.dart';
import 'package:radiologieapp/presentation/widgets/calendar.dart';
import 'package:radiologieapp/presentation/widgets/list_tile_checkbox.dart';
import 'package:radiologieapp/presentation/widgets/price_range_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RemplacantFilterScreen extends ConsumerStatefulWidget {
  const RemplacantFilterScreen({
    Key? key,
    required this.someFunction,
  }) : super(key: key);

  final void Function(List<Job> filtredjob) someFunction;

  @override
  ConsumerState<RemplacantFilterScreen> createState() =>
      _RemplacantFilterScreenState();
}

class _RemplacantFilterScreenState
    extends ConsumerState<RemplacantFilterScreen> {
  List<String> selectedChoices = [];

  Future<void> fetchJobs() async {
    final body = jsonEncode({
      "startDate": startdate,
      "endDate": enddate,
      "Salary": _value,
      "Region": city,
      "Modalite": selectedChoices
    });
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';
      String route = token != '' ? "FilterOffre" : "FilterGuestMode";
      print(body);
      final response = await http.post(
        Uri.parse('$apiurl/Offre/$route'),
        headers: {
          'Content-Type': 'application/json',
          if (token != '') 'Authorization': 'Bearer $token',
        },
        body: body,
      );

      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];

        List<Job> jobs = jobsData.map((job) => Job.fromJson(job)).toList();
        widget.someFunction(jobs);
        Navigator.of(context).pop();

        //print('Jobs fetched: ${jobs.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      GeneralController().ErrorNotif("Error", e.toString(), context);
    }
  }

  Map<String, int> cities = {};
  Future<Map<String, int>> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('$apiurl/Regions/Region'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> citiesData = json.decode(response.body)['data'];

        Map<String, int> citiesMap = {};

        citiesData.forEach((city) {
          final int id = city['id'];
          final String name = city['name'];
          citiesMap[name] = id;
        });

        cities = citiesMap;
        citiesMap.forEach((key, value) {
          print('City: $key, ID: $value');
        });
        setState(() {});
        return citiesMap;
      } else {
        throw Exception('Failed to load cities');
      }
    } catch (e) {
      print('Error fetching cities: $e');
      return {}; // Return an empty map or handle error accordingly
    }
  }

  void updateSelectedChoices(String title, bool isSelected) {
    setState(() {
      if (isSelected) {
        selectedChoices.add(title);
      } else {
        selectedChoices.remove(title);
      }
    });
    print(selectedChoices);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCities();
  }

  double _value = 100.0;
  TextEditingController controller = new TextEditingController();
  String startdate = '';
  String enddate = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryLightGray,
      appBar: _appBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  _rangeCalendar(),
                  const SizedBox(height: 12),
                  _selectLocation(),
                  const SizedBox(height: 12),
                  _modalitesType(),
                  const SizedBox(height: 12),
                  _renumeration(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          _bottomActions(),
        ],
      ),
    );
  }

  Widget _renumeration() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          builder: (context) {
            return StatefulBuilder(builder: (BuildContext context, setState) {
              return _renumerationBottomSheet(setState);
            });
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
          vertical: 24,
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Rémunération',
              style: TextStyle(
                fontSize: FontSizes.sm,
                color: Colors.black54,
              ),
            ),
            Text(
              'Supérieur à ${_value.toInt()}€ / jour',
              style: const TextStyle(
                fontSize: FontSizes.base,
                color: AppColors.primaryBlack,
              ),
            ),
          ],
        ),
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
                            Text(
                              '${_value.toInt()}€ / jour',
                              style: const TextStyle(
                                fontSize: FontSizes.base,
                                color: AppColors.primaryBlack,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: Spacing.large),
                        // price range selector
                        PriceRangeSelector(
                          value: _value,
                          onChanged: (value) {
                            setState(() {
                              _value = value;
                            });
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

  Widget _modalitesType() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          builder: (context) {
            return _modalitesTypeBottomSheet();
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
          vertical: 24,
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
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Modalités',
              style: TextStyle(
                fontSize: FontSizes.sm,
                color: Colors.black54,
              ),
            ),
            Text(
              'Tous',
              style: TextStyle(
                fontSize: FontSizes.base,
                color: AppColors.primaryBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modalitesTypeBottomSheet() {
    final accountTypeProvider = ref.watch(accountTypeNotifierProvider);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Paddings.base,
                        ),
                        child: const Text(
                          'Quel modalité recherchez-vous ?',
                          style: TextStyle(
                            fontSize: FontSizes.lg,
                            color: AppColors.primaryBlack,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: Spacing.base),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: accountTypeProvider == AccountType.medical
                            ? modalitesMedicales.length
                            : modalitesSecreteOrManipulateurs.length,
                        itemBuilder: (context, index) {
                          final listData =
                              accountTypeProvider == AccountType.medical
                                  ? modalitesMedicales
                                  : modalitesSecreteOrManipulateurs;
                          return CheckBoxRow(
                            title: listData[index],
                            icon: Remix.stethoscope_line,
                            isSelected: selectedChoices.contains(
                                listData[index]), // Pass selected state
                            onChanged: (isSelected) {
                              updateSelectedChoices(listData[index],
                                  isSelected); // Update selected choices
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectLocation() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          builder: (context) {
            return _selectLocationBottomSheet();
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
          vertical: 24,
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Zone géographique',
              style: TextStyle(
                fontSize: FontSizes.sm,
                color: Colors.black54,
              ),
            ),
            Text(
              city != '' ? city : "unchoisi",
              style: TextStyle(
                fontSize: FontSizes.base,
                color: AppColors.primaryBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String city = '';
  String idcity = '';
  Widget _selectLocationBottomSheet() {
    List<Widget> cityWidgets = [];

    cities.forEach((cityName, cityId) {
      cityWidgets.add(
        _recentSearchItem(
          text: cityName,
          onTap: () {
            setState(() {
              city = cityName;
              idcity = cityId.toString();
            });
            Navigator.of(context).pop();

            print('Selected city: $cityName, ID: $cityId');
          },
        ),
      );
    });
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
                /* Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Paddings.base,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quel lieu recherchez-vous ?',
                        style: TextStyle(
                          fontSize: FontSizes.lg,
                          color: AppColors.primaryBlack,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: Spacing.base),
                      /*TextField(
                        decoration: InputStyles.primaryInputDecoration(
                          hintText: 'Rechercher un ville',
                        ),
                      ),*/
                      GooglePlaceAutoCompleteTextField(
                        googleAPIKey: "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
                        textEditingController: controller,
                        debounceTime: 800,
                        itemClick: (Prediction prediction) {
                          controller.text = prediction.description.toString();
                        },
                        inputDecoration: InputDecoration(
                          hintText: "Rechercher un ville",
                          hintStyle: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey.shade600,
                          ),
                          contentPadding: EdgeInsets.only(
                            left: 12.0,
                            right: 12.0,
                            top: 12.0,
                            bottom: 12.0,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.blue,
                            ),
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0)),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Divider(
                  color: AppColors.primaryGray,
                  thickness: 1,
                  height: Spacing.doubleExtraLarge,
                ),*/
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Paddings.base,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choisir votre region',
                          style: TextStyle(
                            fontSize: FontSizes.lg,
                            color: AppColors.primaryBlack,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Spacing.large),
                        ...cityWidgets
                        /*_recentSearchItem(
                          text: 'Paris, France',
                          onTap: () {},
                        ),
                        _recentSearchItem(
                          text: 'Lyon, France',
                          onTap: () {},
                        ),
                        _recentSearchItem(
                          text: 'Marseille, France',
                          onTap: () {},
                        ),
                        _recentSearchItem(
                          text: 'Toulouse, France',
                          onTap: () {},
                        ),*/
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

  Widget _recentSearchItem({
    required String text,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(
        Icons.location_city,
        color: Colors.black54,
      ),
      title: Text(
        text,
        style: const TextStyle(
          fontSize: FontSizes.base,
          color: AppColors.primaryBlack,
        ),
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
                  '24 août - 30 août',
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
            }, startdate: (value) {
              setState(() {
                startdate = value;
              });
            }),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions() {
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
              text: 'Réinitialiser',
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 10),
          // btn
          Expanded(
            child: DefaultButton(
              text: 'Rechercher',
              onPressed: () {
                fetchJobs();
              },
            ),
          ),
        ],
      ),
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
    );
  }
}

class CheckBoxRow extends StatefulWidget {
  const CheckBoxRow({
    Key? key,
    required this.title,
    required this.icon,
    this.isSelected = false,
    required this.onChanged,
  }) : super(key: key);

  final String title;
  final IconData icon;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  @override
  _CheckBoxRowState createState() => _CheckBoxRowState();
}

class _CheckBoxRowState extends State<CheckBoxRow> {
  late bool _isSelected;

  @override
  void initState() {
    super.initState();
    _isSelected = widget.isSelected;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryGray,
            child: Icon(
              widget.icon,
              color: AppColors.primaryBlack,
            ),
          ),
          const SizedBox(width: 8.0),
          Text(widget.title),
          const Spacer(),
          Checkbox(
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            activeColor: AppColors.primaryBlue,
            checkColor: AppColors.primaryWhite,
            side: const BorderSide(
              color: Colors.black54,
              width: 2,
            ),
            value: _isSelected,
            onChanged: (value) {
              setState(() {
                _isSelected = value ?? false;
              });
              widget.onChanged(value ?? false);
            },
          ),
        ],
      ),
    );
  }
}
