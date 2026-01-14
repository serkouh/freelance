import 'dart:convert';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/state/providers/reservations_provider.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class ReservationInfoCard extends StatefulWidget {
  final Reservation reservation;
  final bool expanded;
  final String? serviceName;
  final String? sallonName;
  final bool showTodayChip;
  const ReservationInfoCard({
    super.key,
    required this.reservation,
    this.expanded = false,
    this.showTodayChip = true,
    this.serviceName,
    this.sallonName,
  });

  @override
  State<ReservationInfoCard> createState() => _ReservationInfoCardState();
}

class _ReservationInfoCardState extends State<ReservationInfoCard> {
  bool collapse = false;
  // String? newStatus;

  // late SharedPreferences _prefs;
  // String selectedLanguage = '';
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //   });
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     print("i m selected");
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  static Widget buildTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: MainColor, // Change the color to match your theme
      ),
    );
  }

  Widget dropdownWidget(BuildContext context, String dropdownValue,
      void Function(String?)? onChanged) {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.42,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text("Status".tr(context)),
          value: dropdownValue.toLowerCase(),
          onChanged: onChanged,
          style: TextStyle(
            color: Colors.white, // Text color
            fontSize: 14.0, // Text size
          ),
          icon: Icon(
            Icons.arrow_drop_down, // Change icon to dropdown arrow
            color: Colors.black,
          ),
          iconSize: 20,
          isDense: true,
          elevation: 8,
          dropdownColor: Colors.grey[100],
          borderRadius: BorderRadius.circular(15),
          items: <String>['reçu', 'accepté', 'traité', 'annulé']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: Text(
                  FuncHelpers.capitalizeString(value).tr(context),
                  style: TextStyle(
                    color: Colors.black, // Dropdown item text color
                    fontSize: 14.0, // Dropdown item text size
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<String?> showChangeStatusDialog(
      BuildContext context, String id, void Function(String) onChanged) async {
    String inStatus = widget.reservation.bookingStatus;
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter onsetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  buildTitle(('Status').tr(context)),
                  SizedBox(height: 15),
                  dropdownWidget(
                    context,
                    inStatus,
                    (value) {
                      onsetState(() {
                        if (value != null) {
                          inStatus = value;
                        }
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(('Annuler').tr(context)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(inStatus);
                // ChangeStatus(inStatus, id);
              },
              child: Text(('Enregistrer').tr(context)),
            ),
          ],
        );
      },
    );
  }

  // Future<void> ChangeStatus(String status, String id) async {
  // SharedPreferences prefs = await SharedPreferences.getInstance();

  // String? authToken = "Bearer " + prefs.getString('authToken').toString();

  //   Map<String, String> headers = {
  //     'Authorization': authToken,
  //   };
  //   print(id);
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$apiurl/api/changeBookingstatus'),
  //       headers: headers,
  //       body: {"status": status, "booking_id": id},
  //     );
  //     print(response.body);
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       ElegantNotification.success(
  //         animationDuration: const Duration(milliseconds: 600),
  //         width: 360,
  //         position: Alignment.bottomCenter,
  //         animation: AnimationType.fromBottom,
  //         title: const Text('Success'),
  //         description: const Text('Status bien changer'),
  //         onDismiss: () {},
  //       ).show(context);

  //       print("POST request successful");
  //       print("Response: ${json.decode(response.body)['message']}");
  //       // _fetchAndStoreBookingDetails();
  //     } else {
  //       ElegantNotification.error(
  //         animationDuration: const Duration(milliseconds: 600),
  //         width: 360,
  //         position: Alignment.bottomCenter,
  //         animation: AnimationType.fromBottom,
  //         title: const Text('Error'),
  //         description: Text(response.body),
  //         onDismiss: () {},
  //       ).show(context);
  //       print("POST request failed with status: ${response.statusCode}");
  //       print("Response: ${response.body}");
  //     }
  //   } catch (error) {
  //     ElegantNotification.error(
  //       animationDuration: const Duration(milliseconds: 600),
  //       width: 360,
  //       position: Alignment.bottomCenter,
  //       animation: AnimationType.fromBottom,
  //       title: const Text('Error'),
  //       description: Text(error.toString()),
  //       onDismiss: () {},
  //     ).show(context);
  //     print('Error: $error');
  //   }
  // }

  Future<Map?> getReservationServiceData() async {
    if (widget.reservation.serviceId != null) {
      http.Response response = await SPAHttpClient()
          .get('/getServiceById/' + widget.reservation.serviceId!);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'image': data['service']['image'],
        };
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // newStatus = widget.reservation.bookingStatus;
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   setState(() {
  //     newStatus = widget.reservation.bookingStatus;
  //   });
  // }

  bool isBookedForToday(DateTime? date) {
    if (widget.showTodayChip == false) return false;
    if (date != null) {
      DateTime today = DateTime.now();
      final bool isToday = (today.year == date.year &&
          today.month == date.month &&
          today.day == date.day);
      return isToday;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isOwner = Prefs.getUserRole().toLowerCase() == 'spa owner';
    return Card(
        elevation: 0,
        // color: Colors.amber,
        // margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.circular(16),
        // ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  runAlignment: WrapAlignment.start,
                  spacing: 5.0,
                  runSpacing: 5.0,
                  children: [
                    if (isBookedForToday(
                        DateTime.tryParse(widget.reservation.starts_at!)))
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 4.0),
                        margin: EdgeInsets.only(left: 5.0),
                        decoration: BoxDecoration(
                          color: MainColor,
                          borderRadius: BorderRadius.all(Radius.circular(60)),
                        ),
                        child: Text(
                          ("Aujourd'hui").tr(context),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.0,
                          ),
                        ),
                      ),
                    if (widget.reservation.folderNum != null)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          final String text = widget.reservation.folderNum!;
                          Clipboard.setData(ClipboardData(text: text))
                              .then((_) {
                            ElegantNotification.info(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              position: Alignment.bottomCenter,
                              animation: AnimationType.fromBottom,
                              showProgressIndicator: false,
                              description: Text(
                                  "Numéro de réservation copié avec succès"
                                      .tr(context, listen: false)),
                              onDismiss: () {},
                            ).show(context);
                          }).catchError(
                            (error) {
                              DevLogger.log(error);
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: MainColor.withOpacity(0.05),
                            border: Border.all(color: MainColor),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Numéro de réservation".tr(context),
                                style: TextStyle(
                                  color: MainColor.withOpacity(0.7),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                widget.reservation.folderNum!,
                                style: TextStyle(
                                  color: MainColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!widget.expanded) SizedBox(width: 3),
                              if (!widget.expanded)
                                Icon(
                                  Icons.copy_rounded,
                                  color: MainColor.withOpacity(0.7),
                                  size: 14,
                                )
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            IntrinsicHeight(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (!widget.expanded)
                      FutureBuilder<Map?>(
                        future: getReservationServiceData(),
                        builder: (BuildContext context, snap) {
                          final bool _hasData =
                              snap.hasData ? snap.data != null : false;
                          return Container(
                            decoration: BoxDecoration(
                              color: Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.all(
                                Radius.circular(20),
                              ),
                              border: Border(
                                top: BorderSide(color: MainColor),
                                left: BorderSide(color: MainColor),
                                right: BorderSide(color: MainColor),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20)),
                              child: Container(
                                height: 190,
                                decoration: BoxDecoration(
                                  color: Color(0xFFF5F5F5),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Expanded(
                                      child: _hasData
                                          ? CachedNetworkImage(
                                              imageUrl: (snap.data!['image'] !=
                                                          null &&
                                                      snap.data!['image']
                                                          .isNotEmpty)
                                                  ? snap.data!['image']
                                                  : 'https://cdn-icons-png.flaticon.com/512/8023/8023931.png',
                                              width: 70,
                                              color: (snap.data!['image'] !=
                                                          null &&
                                                      snap.data!['image']
                                                          .isNotEmpty)
                                                  ? null
                                                  : MainColor,
                                              fit: (snap.data!['image'] !=
                                                          null &&
                                                      snap.data!['image']
                                                          .isNotEmpty)
                                                  ? BoxFit.cover
                                                  : BoxFit.contain,
                                            )
                                          : Icon(
                                              Icons.image_rounded,
                                              weight: 50,
                                              color: Colors.white,
                                            ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        width: 70,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: MainColor,
                                        ),
                                        child: Builder(builder: (context) {
                                          DateTime now = DateTime.parse(
                                              widget.reservation.starts_at ??
                                                  '');
                                          String formattedTime =
                                              DateFormat('HH:mm').format(now);
                                          int dayNumber = now.day;
                                          String monthName = FuncHelpers
                                              .capitalizeString(DateFormat(
                                                      'MMM',
                                                      context
                                                          .read<
                                                              SelectedLangProvider>()
                                                          .selectedLocale)
                                                  .format(now));
                                          return RichText(
                                            textAlign: TextAlign.center,
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                    text: "$formattedTime\n"),
                                                TextSpan(
                                                  text:
                                                      "${dayNumber.toString()}\n",
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'MontserratExtraBold',
                                                    fontSize: 23,
                                                  ),
                                                ),
                                                TextSpan(text: "${monthName}"),
                                              ],
                                              style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1),
                                            ),
                                          );
                                        }),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    if (!widget.expanded) const SizedBox(width: 10.0),
                    Expanded(
                      child: Container(
                        // color: Colors.red,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // if (widget.reservation.folderNum != null) buildReservationItem(Icons.numbers_rounded, ('Numéro').tr(context), widget.reservation.folderNum!),
                                buildReservationItem(
                                    Icons.room_service,
                                    ('Service').tr(context),
                                    widget.serviceName ??
                                        widget.reservation.folder_number),
                                buildReservationItem(
                                    Icons.account_balance,
                                    ('Salon').tr(context),
                                    widget.sallonName ??
                                        widget.reservation.name),
                                buildReservationItem(
                                    Icons.payments,
                                    ('Prix').tr(context),
                                    widget.reservation.price + " DH" ?? '0 DH'),
                              ],
                            ),
                            Theme(
                              data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                              child: ListTileTheme(
                                contentPadding: EdgeInsets.all(0),
                                dense: true,
                                horizontalTitleGap: 0.0,
                                minLeadingWidth: 0,
                                minVerticalPadding: 0.0,
                                child: ExpansionTile(
                                  initiallyExpanded: true,
                                  childrenPadding: EdgeInsets.zero,
                                  tilePadding: EdgeInsets.zero,
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Information de client".tr(context),
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          // fontFamily: 'MontserratExtraBold',
                                          color: MainColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                  children: <Widget>[
                                    Container(
                                      decoration: BoxDecoration(
                                        color:
                                            Color.fromARGB(172, 235, 235, 235),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      // margin: EdgeInsets.only(top: 10.0),
                                      padding: EdgeInsets.symmetric(
                                          vertical: 6.0, horizontal: 8.0),
                                      child: Column(
                                        children: [
                                          buildReservationItem(
                                              Icons.people,
                                              ('Nom').tr(context),
                                              widget.reservation
                                                  .phone_numberStaff,
                                              withGap: false),
                                          SizedBox(height: 4.0),
                                          buildReservationItem(
                                              Icons.phone,
                                              ('Téléphone').tr(context),
                                              widget
                                                  .reservation.reservationNumber
                                                  .toString(),
                                              withGap: false),
                                          SizedBox(height: 4.0),
                                          buildReservationItem(
                                              Icons.location_on,
                                              ('Adresse').tr(context),
                                              widget.reservation.adress,
                                              withGap: false),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Tooltip(
                      message: widget.reservation.nameStaff,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 300),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: MainColor, shape: BoxShape.circle),
                              padding: EdgeInsets.all(3.0),
                              child: Icon(
                                Icons.person,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 5.0),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                        text: widget.reservation.nameStaff),
                                    // if (widget.reservation.staffId == Prefs.getUserId())
                                    //   TextSpan(
                                    //     text: " (Moi)",
                                    //     style: TextStyle(
                                    //       fontWeight: FontWeight.normal,
                                    //     ),
                                    //   ),
                                  ],
                                ),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  overflow: TextOverflow.ellipsis,
                                  fontWeight: FontWeight.bold,
                                  color: MainColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!widget.expanded)
                    GestureDetector(
                      onTap: () async {
                        final status = await showChangeStatusDialog(
                          context,
                          widget.reservation.id,
                          (value) {
                            DevLogger.log(value);
                          },
                        );
                        if (status != null && status.isNotEmpty) {
                          bool isChanged = await context
                              .read<ReservationsProvider>()
                              .ChangeReservationStatus(
                                  status, widget.reservation.id);
                          if (isChanged) {
                            ElegantNotification.success(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              position: Alignment.bottomCenter,
                              animation: AnimationType.fromBottom,
                              title: Text('Success'.tr(context)),
                              description:
                                  Text('Status bien changer'.tr(context)),
                              onDismiss: () {},
                            ).show(context);
                            // setState(() {
                            //   newStatus = status;
                            // });
                          } else {
                            ElegantNotification.error(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              position: Alignment.bottomCenter,
                              animation: AnimationType.fromBottom,
                              title: Text('Error'.tr(context)),
                              // description: Text(response.body),
                              description: Text("Error".tr(context)),
                              onDismiss: () {},
                            ).show(context);
                          }
                        }
                      },
                      child: Chip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: [
                          {'reçu': Colors.blue[900]},
                          {'accepté': Colors.green[900]},
                          {'traité': Colors.yellow[700]},
                          {'annulé': Colors.red}
                        ]
                            .firstWhere(
                                (status) =>
                                    widget.reservation.bookingStatus
                                        .toLowerCase() ==
                                    status.keys.first.toLowerCase(),
                                orElse: () => {'all': Colors.grey})
                            .values
                            .first,
                        label: Row(
                          children: [
                            Text(
                              // (newStatus ?? widget.reservation.bookingStatus),
                              FuncHelpers.capitalizeString(
                                      widget.reservation.bookingStatus)
                                  .tr(context)
                                  .toLowerCase(),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 5.0),
                              child: Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 5),
          ],
        )

        // ExpansionTile(
        //   trailing: const SizedBox.shrink(),
        //   leading: const SizedBox.shrink(),
        //   controlAffinity: ListTileControlAffinity.leading,
        //   // trailing: Container(
        //   //   color: Colors.blue,
        //   //   child: Column(
        //   //     children: [
        //   //       Chip(
        //   //         // padding: EdgeInsets.zero,
        //   //         label: Text("sdsds"),
        //   //       ),
        //   //     ],
        //   //   ),
        //   // ),
        //   tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        //   // trailing: Column(
        //   //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   //   children: [
        //   //     Icon(Icons.abc),
        //   //     Icon(Icons.abc),
        //   //   ],
        //   // ),
        //   title: ,
        //   children: <Widget>[
        //     Padding(
        //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        //       child: Text(
        //         'Additional Details',
        //         style: TextStyle(
        //           color: Colors.grey[800],
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
        );

    // GestureDetector(
    //   onTap: () {
    //     setState(() {
    //       collapse = !collapse;
    //     });
    //   },
    //   child: Container(
    //     margin: const EdgeInsets.only(bottom: 16),
    //     padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 16),
    //     decoration: BoxDecoration(
    //       color: Colors.white,
    //       borderRadius: BorderRadius.circular(10),
    //       border: Border.all(
    //         color: MainColor,
    //         width: 1,
    //       ),
    //       boxShadow: [
    //         BoxShadow(
    //           color: Colors.grey.withOpacity(0.5),
    //           spreadRadius: 2,
    //           blurRadius: 5,
    //           offset: const Offset(0, 3),
    //         ),
    //       ],
    //     ),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         buildReservationItem(Icons.account_balance, translate('Salon'), widget.reservation.name),
    //         buildReservationItem(Icons.room_service, translate('Nom de service'), widget.reservation.folder_number),
    //         buildReservationItem(Icons.person, translate('Personnel'), widget.reservation.nameStaff),
    //         // if (showAdditionalInfoList[index]) // Show additional info if open
    //         if (collapse) ...[
    //           buildReservationItem(Icons.people, translate('Nom client'), widget.reservation.phone_numberStaff),
    //           buildReservationItem(Icons.confirmation_number, translate('Numéro de téléphone'), widget.reservation.reservationNumber.toString()),
    //           buildReservationItem(Icons.assignment_turned_in, translate('Status'), widget.reservation.bookingStatus),
    //           buildReservationItem(Icons.location_on, translate('Adresse de réservation'), widget.reservation.adress),
    //           buildReservationItem(Icons.calendar_today, translate('Date de réservation'), widget.reservation.date),
    //         ],
    //         Row(
    //           children: [
    //             Spacer(),
    //             collapse
    //                 ? Container(
    //                     height: 30,
    //                     child: ElevatedButton.icon(
    //                       onPressed: () {
    //                         showChangeStatusDialog(context, widget.reservation.id, widget.reservation.bookingStatus, (value) {
    //                           setState(() {
    //                             // showAdditionalInfoList[index] = !showAdditionalInfoList[index];

    //                             collapse = !collapse;
    //                           });
    //                         });
    //                       },
    //                       icon: Icon(Icons.edit, size: 15),
    //                       label: Text(
    //                         translate('Modifier'),
    //                         style: TextStyle(fontSize: 14),
    //                       ),
    //                       style: ElevatedButton.styleFrom(
    //                         backgroundColor: MainColor,
    //                         shape: RoundedRectangleBorder(
    //                           borderRadius: BorderRadius.circular(10), // Adjust the border radius
    //                         ),
    //                       ),
    //                     ))
    //                 : Container(
    //                     height: 30,
    //                     child: ElevatedButton.icon(
    //                       onPressed: () {
    //                         setState(() {
    //                           // Toggle the open/close state for the tapped item
    //                           // showAdditionalInfoList[index] = !showAdditionalInfoList[index];

    //                           collapse = !collapse;
    //                         });
    //                       },
    //                       icon: Icon(Icons.visibility, size: 15),
    //                       label: Text(
    //                         translate('Details'),
    //                         style: TextStyle(fontSize: 14),
    //                       ),
    //                       style: ElevatedButton.styleFrom(
    //                         backgroundColor: Color.fromARGB(255, 41, 113, 43),
    //                         shape: RoundedRectangleBorder(
    //                           borderRadius: BorderRadius.circular(10), // Adjust the border radius
    //                         ),
    //                       ),
    //                     ),
    //                   )
    //           ],
    //         )
    //       ],
    //     ),
    //   ),
    // );
  }

  Widget buildReservationItem(IconData icon, String label, String text,
      {bool withGap = true}) {
    if (text == null || text.toString() == 'null' || text.isEmpty) {
      return SizedBox.shrink();
    }

    // Common styling properties
    TextStyle labelStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.black87,
      fontSize: 13,
    );
    TextStyle textStyle = TextStyle(
      fontWeight: FontWeight.normal,
      color: Colors.black87,
      overflow: TextOverflow.ellipsis,
      fontSize: 13,
    );

    return Padding(
      padding:
          withGap ? const EdgeInsets.symmetric(vertical: 4) : EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: MainColor,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label + ": ",
                  textAlign: TextAlign.left,
                  style: labelStyle,
                ),
                Expanded(
                  child: Text(
                    text,
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
