import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/reservations.dart';
import 'package:mojanah/screens/trajets_details_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrajetsScreen extends StatefulWidget {
  const TrajetsScreen({Key? key}) : super(key: key);

  @override
  _TrajetsScreenState createState() => _TrajetsScreenState();
}

class _TrajetsScreenState extends State<TrajetsScreen> {
  List<Reservation> _futureReservations = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getreservations();
  }

  getreservations() async {
    _futureReservations = await getHistoriqueReservationByUserId();
    setState(() {
      _futureReservations
          .removeWhere((reservation) => reservation.status == "en attend");
      //  _futureReservations = _futureReservations.reversed.toList();
    });
  }

  Future<List<Reservation>> getHistoriqueReservationByUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    final String apiUrl = '$apiurl/getHistoriqueReservationByUserId';
    final Map<String, dynamic> requestData = {'user_id': userId};

    final http.Response response = await http.post(
      Uri.parse(apiUrl),
      body: json.encode(requestData),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
    );
    setState(() {
      loading = false;
    });
    print(
        "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
    print(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body)['Reservations'];
      return jsonData.map((json) => Reservation.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(title: translate('Mes trajets'), color: Colors.white),
      body: _futureReservations.isNotEmpty
          ? Container(
              color: Colors.white,
              child: GroupedListView<Reservation, String>(
                elements: _futureReservations,
                groupBy: (reservation) => reservation.arrivalDate.split(' ')[0],
                groupComparator: (group1, group2) => group2.compareTo(group1),
                groupSeparatorBuilder: (String groupByValue) => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: trajetsDate(groupByValue),
                ),
                separator: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(
                    height: 0,
                    thickness: 1,
                    color: Colors.grey.shade200,
                  ),
                ),
                itemBuilder: (context, reservation) {
                  return Column(
                    children: <Widget>[
                      trajetsItemCard(reservation, context),
                    ],
                  );
                },
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: double.infinity),
                    Image.asset(
                      'assets/images/icons/Screenshot 2024-04-05 122247-Photoroom.png-Photoroom.png',
                      width: 150,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      translate('Aucun trajet trouvé'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
    );
  }

  Widget trajetsItemCard(Reservation reservation, BuildContext context) {
    return MaterialButton(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TrajetsDetailsScreen(reservation: reservation),
          ),
        );
      },
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Icon(
            Icons.directions_car_rounded,
            color: iconcolor(reservation.status),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reservation.referenceNumber,
              style: const TextStyle(
                fontSize: FontSizes.large,
                fontWeight:
                    FontWeight.bold, // Set fontWeight to normal for text
                color: Colors.black,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                Text(
                  translate("Depart: "),
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.grey.shade800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Expanded(
                    child: Text(
                  reservation.departPlace,
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.grey.shade800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
              ],
            ),
            Row(
              children: [
                Text(
                  translate("Arrive: "),
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.grey.shade800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Expanded(
                    child: Text(
                  reservation.arrivalPlace,
                  style: TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.grey.shade800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${double.parse(reservation.SubPrice == '0' ? reservation.price.toString() : reservation.SubPrice).toStringAsFixed(2)} Dh',
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            Text(
              translate(reservation.status),
              style: TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Text trajetsDate(String groupByValue) {
    return Text(groupByValue,
        style: const TextStyle(
            fontSize: FontSizes.large, fontWeight: FontWeight.bold),
        overflow: TextOverflow.ellipsis);
  }

  Color iconcolor(String status) {
    if (status.contains("terminer")) {
      return AppColors.primaryGreenDark;
    } else if (status.contains("annuler")) {
      return const Color.fromARGB(255, 168, 34, 25);
    } else if (status.contains("en cours")) {
      return const Color.fromARGB(255, 174, 159, 25);
    } else if (status.contains("en attendant")) {
      return const Color.fromARGB(255, 228, 140, 8);
    } else {
      return Colors.black54;
    }
  }
}
