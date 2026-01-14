import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spaowner2/src/models/subscription_pack.dart';
import 'package:spaowner2/src/services/db/prefs.dart';
import 'package:spaowner2/src/state/providers/subscription/subscription_provider.dart';
import 'package:spaowner2/src/utils/extensions/str_translation.dart';
import 'package:http/http.dart' as http;
import 'package:spaowner2/src/utils/logger.dart';
import 'package:spaowner2/src/view/screens/Dashboard/dashboard.dart';
import 'package:spaowner2/translation/drawer_tr.dart';

class SubscriptionPacksScreen extends StatelessWidget {
  final List<SubscriptionPack>? packs;
  // final Function(SubscriptionPack) onPackSelected;
  SubscriptionPacksScreen({super.key, this.packs});

  final ValueNotifier<bool> _isAnnualPanSelected = ValueNotifier<bool>(true);

  Future<bool> _onPackSelected(SubscriptionPack pack, bool isAnnual) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var url = Uri.parse('https://app.spabooking.pro/api/storeSubscription');
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': "Bearer ${prefs.getString('authToken')}",
      };

      final body = {
        "user_id": prefs.getString("id"),
        "type_subscription": isAnnual ? "anunel" : "mensuel",
        "subscription": pack.label,
        "subscription_mode_id": pack.id,
      };

      var response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        DevLogger.log(response.body);
        await prefs.setString('subscription', pack.label);
        // await prefs.setInt('maxSalon', pack.maxSalon);
        // await prefs.setInt('maxStaff', pack.maxStaff);
        // await prefs.setInt('maxService', pack.maxService);
        await Prefs.storeSubscriptionPack(pack);
        return true;
      } else {
        DevLogger.log('Failed to fetch data: ${response.reasonPhrase}');
      }
    } catch (e) {
      DevLogger.log('Error fetching data: $e');
    }
    return false;
  }

  Future<List<SubscriptionPack>> _getSubscriptionPacks() async {
    List<SubscriptionPack> subscriptionPacks = [];
    try {
      final response = await http.get(Uri.parse('https://app.spabooking.pro/api/getSubscriptions'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);

        for (var item in jsonData) {
          subscriptionPacks.add(SubscriptionPack.fromJson(item));
        }
      } else {
        throw Exception('Failed to load subscription packs: ${response.statusCode}');
      }
    } catch (e) {
      DevLogger.log('Failed to load subscription packs: $e');
    }
    return subscriptionPacks;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        // appBar: AppBar(
        //   title: Text("Select a pack"),
        //   backgroundColor: MainColor,
        //   leading: Container(),
        // ),

        body: FutureBuilder<List<SubscriptionPack>>(
          future: () async {
            if (packs != null) {
              return packs!;
            } else {
              final freshPacks = await _getSubscriptionPacks();
              DevLogger.log(freshPacks);
              return freshPacks;
            }
          }(),
          builder: (context, snap) {
            DevLogger.log("Has loading: ${snap.hasData}");
            DevLogger.log("Has error: ${snap.hasError}");
            if (!snap.hasData || snap.hasError) {
              return Center(
                child: JumpingDots(
                  color: MainColor,
                  radius: 10,
                  numberOfDots: 3,
                  animationDuration: Duration(milliseconds: 200),
                ),
              );
            } else {
              final List<SubscriptionPack> packsFromSnap = snap.data!;
              return ValueListenableBuilder(
                  valueListenable: _isAnnualPanSelected,
                  builder: (context, isAnnual, _) {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 40),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "Une tarification pour rendre votre travail efficace".tr(context),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.displayLarge!.copyWith(color: MainColor),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "Nous offrons une satisfaction à 100% et une garantie de remboursement".tr(context),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 20),
                          ToggleButtons(
                            borderRadius: BorderRadius.circular(12.0),
                            isSelected: [isAnnual, !isAnnual],
                            onPressed: (index) {
                              DevLogger.log(index);
                              _isAnnualPanSelected.value = !_isAnnualPanSelected.value;
                            },
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Annual'),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Monthly'),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          ...packsFromSnap.map(
                            (pack) {
                              return SubscriptionCard(
                                label: pack.label,
                                price: isAnnual ? pack.price : pack.priceMonthly,
                                maxSalon: pack.maxSalon,
                                maxStaff: pack.maxStaff,
                                maxService: pack.maxService,
                                onPressed: () async {
                                  bool isPackSelected = await _onPackSelected(pack, isAnnual);
                                  if (isPackSelected) {
                                    await context.read<SubscriptionProvider>().init();
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(builder: (context) => dashboard()),
                                      (route) => false,
                                    );
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(height: 40),
                        ],
                      ),
                    );
                  });
            }
          },
        ),
      ),
    );
  }
}

class SubscriptionCard extends StatefulWidget {
  final String label;
  final String price;
  final int maxSalon;
  final int maxStaff;
  final int maxService;
  final Function onPressed;

  SubscriptionCard({
    required this.label,
    required this.price,
    required this.maxSalon,
    required this.maxStaff,
    required this.maxService,
    required this.onPressed,
  });

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  bool isLoading = false;

  onSubButtonPressed() async {
    setState(() {
      isLoading = true;
    });
    await widget.onPressed();
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 50.0, vertical: 10.0),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${widget.price}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMaxCreationItem('Salon', widget.maxSalon),
                _buildMaxCreationItem('Staff', widget.maxStaff),
                _buildMaxCreationItem('Service', widget.maxService),
              ],
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: isLoading ? null : onSubButtonPressed,
              child: Text(
                isLoading ? 'Chargement...'.tr(context) : 'Choisissez le forfait'.tr(context),
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaxCreationItem(String label, int max) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16),
        ),
        Text(
          max.toString(),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
