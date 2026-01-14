import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/carModel.dart';
import 'package:mojanah/backend/handlers/payments.dart';
import 'package:mojanah/screens/addSolde.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

const BOTTOM_SHEET_HEIGHT = 134.0;

class SelectCarDraggableSheet extends StatefulWidget {
  SelectCarDraggableSheet(
      {super.key,
      required this.reservation,
      required DraggableScrollableController selectCarSheetController,
      required double percentage,
      required VoidCallback onCarSelected})
      : _percentage = percentage,
        _selectCarSheetController = selectCarSheetController,
        onCarSelected = onCarSelected;

  final DraggableScrollableController _selectCarSheetController;
  final double _percentage;
  ReservationHandler reservation;

  final VoidCallback onCarSelected;

  @override
  State<SelectCarDraggableSheet> createState() =>
      _SelectCarDraggableSheetState();
}

class _SelectCarDraggableSheetState extends State<SelectCarDraggableSheet> {
  bool _walletIsSelected = false;
  bool espece = false;
  bool card = false;
  bool loading = false;
  String solde = '0';
  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      solde = prefs.getString('solde') ?? '0';
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchSavedUserData();
    print(widget.reservation.getMethode());
    if (widget.reservation.getMethode() == '1') {
      card = true;
    } else if (widget.reservation.getMethode() == '3') {
      espece = true;
    } else if (widget.reservation.getMethode() == '2') {
      _walletIsSelected = true;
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
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        rideDraggableSheet(), // This is the draggable sheet
        positionedConfirmationSheet(context), // This is the confirmation sheet
      ],
    );
  }

  bool existsPaymentMethodWithId2(int paymentId) {
    for (PaymentMethod method in widget.reservation.paymentsMethodes) {
      if (method.id == paymentId) {
        return true;
      }
    }
    return false;
  }

  Positioned positionedConfirmationSheet(BuildContext context) {
    bool exist1 = existsPaymentMethodWithId2(1);
    bool exist2 = existsPaymentMethodWithId2(2);
    bool exist3 = existsPaymentMethodWithId2(3);
    return Positioned(
      bottom: (-widget._percentage * BOTTOM_SHEET_HEIGHT) > 0
          ? 0
          : (-widget._percentage * BOTTOM_SHEET_HEIGHT),
      left: 0,
      right: 0,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          children: [
            // payment method
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: !(exist2 || exist3 || exist1)
                        ? Colors.grey.withOpacity(0.1)
                        : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.credit_card,
                    color: !(exist2 || exist3 || exist1)
                        ? Colors.grey
                        : AppColors.primaryGreenDark,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    if ((exist2 || exist3 || exist1)) {
                      showModalBottomSheet(
                        context: context,
                        // isDismissible: false,
                        isScrollControlled: true,
                        builder: (BuildContext context) {
                          return // WillPopScope(
                              // onWillPop: () async => false,
                              StatefulBuilder(
                            builder:
                                (BuildContext context, StateSetter setStat) {
                              return Wrap(
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width,
                                    color: Colors.white,
                                    child: Column(
                                      children: [
                                        if (exist2)
                                          mojannahWallet(setStat, () {
                                            setState(() {});
                                          }),
                                        if (exist3)
                                          cashPayment(setStat, () {
                                            setState(() {});
                                          }),
                                        if (exist1)
                                          creditCard(setStat, () {
                                            setState(() {});
                                          }),

                                        // add card
                                        addCard(),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    } else {
                      Fluttertoast.showToast(
                        msg: "Payment non disponible",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        timeInSecForIosWeb: 1,
                        backgroundColor: Colors.black54,
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            getMethode(),
                            style: TextStyle(
                              fontSize: FontSizes.large,
                              fontWeight: FontWeight.w900,
                              color: Colors.grey.shade900,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primaryGreenDark,
                          ),
                        ],
                      ),
                      Text(
                        translate('Trajet estimé'),
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: () async {
                  if (loading == false) {
                    setState(() {
                      loading = true;
                    });
                    if (card) {
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      String? name = prefs.getString('name');
                      String? phone = prefs.getString('phone');
                      String? email = prefs.getString('email')?.trim();
                      final url = Uri.parse('$apiurl/cmiPayment');
                      print(
                          "baaaaaaaaaaaaaa3${widget.reservation.referenceNumber}");
                      String amount = widget
                                  .reservation.selected_car!.PriceSmall
                                  .toString() ==
                              '0'
                          ? widget.reservation.selected_car!.priceReservations
                              .toString()
                          : widget.reservation.selected_car!.PriceSmall
                              .toString();
                      final Map<String, dynamic> requestBody = {
                        'name': name,
                        'phone': phone,
                        'amount': amount,
                        'email': email,
                        'facture': generateRandomString(),
                      };

                      try {
                        // Make the POST request
                        final response = await http.post(
                          url,
                          headers: {
                            'Content-Type': 'application/json',
                          },
                          body: jsonEncode(requestBody),
                        );

                        // Check the response status code
                        if (response.statusCode == 200) {
                          // The request was successful, navigate to WebViewPage
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WebViewPage(
                                htmlContent: jsonDecode(
                                        jsonDecode(response.body)['link']
                                            .toString())['redirect_url']
                                    .toString(),
                                fuction: () async {
                                  Navigator.pop(context);
                                  String success = await widget.reservation
                                      .callDemandeClientPourReservation();
                                  if (success == '') {
                                    widget.onCarSelected();
                                  } else {
                                    showSnackbar(context, success);
                                  }
                                },
                              ),
                            ),
                          );
                          print(
                              'Payment request was successful: ${response.body}');
                        } else {
                          // The request failed
                          print(
                              'Failed to process payment: ${response.statusCode}');
                          print('Response body: ${response.body}');
                        }
                      } catch (error) {
                        // Handle any errors that occurred during the request
                        print('Error occurred: $error');
                      }
                    } else if (_walletIsSelected || espece) {
                      String success = await widget.reservation
                          .callDemandeClientPourReservation();
                      if (success == '') {
                        widget.onCarSelected();
                      } else {
                        showSnackbar(context, success);
                      }
                    } else {
                      String error = "Choisir une methode de paiement";
                      if (widget.reservation.selected_car == null) {
                        error = "Choisir une voiture";
                      }
                      print(
                          "----------------------------${widget.reservation.selected_car}");
                      showSnackbar(context, error);
                    }
                    Future.delayed(const Duration(seconds: 3), () {
                      setState(() {
                        loading = false;
                      });
                    });
                  }
                },
                style: BtnStyles.primaryBtn(),
                child: loading
                    ? const CircularProgressIndicator(
                        backgroundColor: Colors.white)
                    : Text(
                        translate("Confirmer le trajet"),
                        style: const TextStyle(
                          fontSize: FontSizes.large,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String generateRandomString() {
    const characters =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    final result = StringBuffer();
    for (int i = 0; i < 6; i++) {
      result.write(characters[random.nextInt(characters.length)]);
    }
    return result.toString();
  }

  String getMethode() {
    print("called");
    if (card) {
      return translate('Carte bancaire');
    } else if (_walletIsSelected) {
      return translate('Solde Mo Jannah');
    } else if (espece) {
      return translate('Espèces (Cash)');
    } else {
      return translate('Paiement non choisi');
    }
  }

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget creditCard(StateSetter setState, Function rebuild) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.3),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SvgPicture.asset(
              'assets/images/logos/mastercard.svg',
              width: 30,
            ),
          ),
        ),
        title: Text(
          'Carte bancaire',
          style: TextStyle(
            fontSize: FontSizes.large,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade800,
          ),
        ),
        trailing: Transform.scale(
          scale: 1.2,
          child: Radio(
            value: card,
            groupValue: true,
            onChanged: (bool? value) {
              setState(() {
                espece = false;
                _walletIsSelected = false;
                card = true;
                widget.reservation.methode = '1';
              });
              rebuild();
              Future.delayed(const Duration(microseconds: 300), () {
                Navigator.popUntil(
                    context, (Route<dynamic> route) => route.isFirst);
              });
            },
            activeColor: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Widget addCard() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /* Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddCardScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              height: 50,
              color: Colors.transparent,
              child: Row(
                children: [
                  Icon(
                    Icons.add,
                    color: AppColors.primaryGreenDark,
                  ),
                  SizedBox(width: 10),
                  Text(
                    translate('Add Card'),
                    style: TextStyle(
                      fontSize: FontSizes.large,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),*/
        /*Container(
            margin: EdgeInsets.only(right: 20, bottom: 20),
            child: SizedBox(
              width: 180,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (card || _walletIsSelected || espece) {
                    Navigator.pop(context);
                  } else {
                    Fluttertoast.showToast(
                      msg: "aucun mode de paiement n'est choisi",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                      timeInSecForIosWeb: 1,
                      backgroundColor: Colors.black54,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  }
                },
                style: ButtonStyle(
                  padding: MaterialStateProperty.all(
                    EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                  ),
                  backgroundColor: MaterialStateProperty.all(
                      (card || _walletIsSelected || espece)
                          ? AppColors.primaryGreenDark
                          : Colors.grey),
                  foregroundColor: MaterialStateProperty.all(
                    Colors.white,
                  ),
                  textStyle: MaterialStateProperty.all(
                    const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                icon: Icon(Icons.skip_next),
                label: Text(translate('Suivant')),
              ),
            )),*/
      ],
    );
  }

  Container cashPayment(StateSetter setState, Function rebuild) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.3),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.money,
            color: AppColors.primaryGreenDark,
            size: 30,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Espèces (Cash)'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              translate('Payer en espèces'),
              style: TextStyle(
                fontSize: FontSizes.small,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        trailing: Transform.scale(
          scale: 1.2,
          child: Radio(
            value: espece,
            groupValue: true,
            onChanged: (bool? value) {
              setState(() {
                espece = true;
                _walletIsSelected = false;
                card = false;
                widget.reservation.methode = '3';
              });
              rebuild();
              Future.delayed(const Duration(microseconds: 300), () {
                Navigator.popUntil(
                    context, (Route<dynamic> route) => route.isFirst);
              });
            },
            activeColor: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Container mojannahWallet(StateSetter setState, Function rebuild) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.3),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.account_balance_outlined,
            color: AppColors.primaryGreenDark,
            size: 30,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  translate('Solde Mo Jannah'),
                  style: TextStyle(
                    fontSize: FontSizes.large,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                  ),
                ),
                Text(
                  ' $solde MAD',
                  style: const TextStyle(
                    fontSize: FontSizes.large,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ],
            ),
            Text(
              translate('Utilisez d\'abord le crédit'),
              style: TextStyle(
                fontSize: FontSizes.small,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        trailing: Transform.scale(
          scale: 1.2,
          child: Radio(
            value: _walletIsSelected,
            groupValue: true,
            onChanged: (bool? value) {
              setState(() {
                espece = false;
                _walletIsSelected = true;
                card = false;
                widget.reservation.methode = '2';
              });
              rebuild();
              Future.delayed(const Duration(microseconds: 300), () {
                Navigator.popUntil(
                    context, (Route<dynamic> route) => route.isFirst);
              });
            },
            activeColor: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Widget mojannahWallet2(StateSetter setState, Function rebuild) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.7),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.account_balance_outlined,
            color: AppColors.primaryGreenDark,
            size: 30,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Solde Mo Jannah'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              translate('Utilisez d\'abord le crédit'),
              style: TextStyle(
                fontSize: FontSizes.small,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        trailing: Container(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'MAD $solde',
                style: const TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 5),
              Switch(
                value: _walletIsSelected,
                onChanged: (bool value) {
                  setState(() {
                    espece = false;
                    _walletIsSelected = true;
                    card = false;
                    widget.reservation.methode = '2';
                  });
                  rebuild();
                  Future.delayed(const Duration(microseconds: 300), () {
                    Navigator.popUntil(
                        context, (Route<dynamic> route) => route.isFirst);
                  });
                },
                activeColor: AppColors.primaryGreenDark,
                inactiveThumbColor: AppColors.primaryGreenDark.withOpacity(0.8),
                inactiveTrackColor: Colors.white,
                activeTrackColor: Colors.green.shade100,
                trackOutlineColor:
                    MaterialStateColor.resolveWith((Set<MaterialState> states) {
                  return Colors.transparent;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DraggableScrollableSheet rideDraggableSheet() {
    return DraggableScrollableSheet(
      controller: widget._selectCarSheetController,
      key: const ValueKey(3),
      initialChildSize: SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
      minChildSize: SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
      snapSizes: const [SHEET_HEIGHT + SHEET_CAR_DIFFERENCE, 1],
      snap: true,
      snapAnimationDuration: const Duration(milliseconds: 200),
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [
              // this is the drag handle
              const DragHandle(),
              const SizedBox(height: 10),
              // this is the search bar
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: rideListBox(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int selected = -1;
  SizedBox rideListBox() {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                translate("Détails du trajet"),
                style: TextStyle(
                  fontSize: FontSizes.x3Large,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey.shade900,
                ),
              ),
              const SizedBox(height: 10),
              // this is the list of cars types available
              Column(
                children: widget.reservation.allcards.map((item) {
                  int index = widget.reservation.allcards.indexOf(item);
                  bool isSelected = index == selected;
                  return carOption(isSelected, index, item);
                }).toList(),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget carOption(bool isSelected, int index, Car item) {
    return GestureDetector(
        onTap: () async {
          widget.reservation.selected_car = item;
          setState(() {
            selected = index;
          });
          widget._selectCarSheetController.animateTo(0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          await widget.reservation.GetAvailablePaymetns(item.priceReservations);
          setState(() {});
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGreenDark.withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  AppColors.primaryGreenDark.withOpacity(isSelected ? 1 : 0.1),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // this is the car icon
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image(
                  image: NetworkImage(item.imageUrl),
                ),
              ),
              const SizedBox(width: 10),
              // this is the car details
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: FontSizes.large,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade900,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (item.PriceSmall.toString() == '0')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "${item.priceReservations} Dh",
                      style: TextStyle(
                        fontSize: FontSizes.large,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ],
                ),
              if (item.PriceSmall.toString() != '0')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "${(double.parse(item.priceReservations)).toStringAsFixed(1)} Dh",
                      style: const TextStyle(
                        fontSize: FontSizes.large,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey,
                        decoration: TextDecoration
                            .lineThrough, // Adds a line through the text
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      "${(double.parse(item.PriceSmall.toString())).toStringAsFixed(1)} Dh",
                      style: TextStyle(
                        fontSize: FontSizes.large,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ));
  }
}
