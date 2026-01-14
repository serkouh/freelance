import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/chauffeurModel.dart';
import 'package:mojanah/screens/ThreeStepDialog.dart';

import 'package:mojanah/screens/home_screen.dart';
import 'package:mojanah/screens/trajets_details_screen.dart';
import 'package:mojanah/screens/trajets_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/c_divider.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:mojanah/widgets/emergencyButoon.dart';
import 'package:mojanah/widgets/menu_item.dart';
import 'package:mojanah/widgets/notif.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_rating/star_rating.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:http/http.dart' as http;

class DriverInfoDraggableSheet extends StatefulWidget {
  DriverInfoDraggableSheet(
      {super.key,
      required this.reservation,
      required DraggableScrollableController driverInfoSheetController})
      : _driverInfoSheetController = driverInfoSheetController;

  final DraggableScrollableController _driverInfoSheetController;
  ReservationHandler reservation;

  @override
  State<DriverInfoDraggableSheet> createState() =>
      _DriverInfoDraggableSheetState();
}

class _DriverInfoDraggableSheetState extends State<DriverInfoDraggableSheet> {
  late PusherChannelsFlutter pusherAnnuler;
  late PusherChannelsFlutter pusherTerminer;
  late PusherChannelsFlutter pusherAccepter;
  final Queue<DialogItem> _dialogQueue = Queue<DialogItem>();
  bool _isDialogShowing = false;
  bool showFindingDriver = true;
  Timer? _timer;
  bool show = false;
  Timer? _timer3;
  String time = '';
  bool cancel = true;
  @override
  void initState() {
    super.initState();
    _loadLanguage();
    Pusher_Notification();
    reservation_accepted();
    reservation_annuler();
    reservation_terminer();
    if (widget.reservation.allchauffeurs.isNotEmpty) {
      showFindingDriver = false;
    }
    startTimer();
    geting_distance();
  }

  Future<void> StartDriving() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    Map<String, dynamic> requestBody = {
      "title": "Your ride was canceled",
      "type": "rejected_reservation",
      "message": "Put your seat belt and enjoy your ride",
      "user_id": userId.toString(),
      "reservation_id": widget.reservation.reservation_id
    };

    String encodedBody = json.encode(requestBody);
    print("sssssssssssssssssssssssssssssssssssssssssssssssssss$requestBody");

    final response = await http.post(
      Uri.parse('$apiurl/sendNotification'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: encodedBody,
    );
    print(response.body);
    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<void> startTimer() async {
    await Future.delayed(const Duration(seconds: 80));
    if (showFindingDriver) {
      StartDriving();
      /* await Future.delayed(const Duration(seconds: 8));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(),
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TrajetsScreen(),
        ),
      );*/
    }
  }

  geting_distance() async {
    if (widget.reservation.allchauffeurs.isNotEmpty) {
      String temp = await widget.reservation.calculateTravelTime(
        apiKey: distanceApiKey,
        destination: LatLng(
          widget.reservation.address_depart!.latitude,
          widget.reservation.address_depart!.longitude,
        ),
        origin: LatLng(
          widget.reservation.allchauffeurs[0].latitude,
          widget.reservation.allchauffeurs[0].lontitude,
        ),
      );
      setState(() {
        time = temp;
      });
    }

    _timer3 = Timer.periodic(const Duration(seconds: 60), (timer) async {
      if (widget.reservation.allchauffeurs.isNotEmpty) {
        String temp = await widget.reservation.calculateTravelTime(
          apiKey: distanceApiKey,
          destination: LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          ),
          origin: LatLng(
            widget.reservation.allchauffeurs[0].latitude,
            widget.reservation.allchauffeurs[0].lontitude,
          ),
        );
        setState(() {
          time = temp;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer3?.cancel();
    super.dispose();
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

  final int starLength = 5;
  double _rating = 0;

  void _incrementHalfStar() {
    setState(() {
      _rating += 0.5;
      if (_rating > starLength) {
        _rating = starLength.toDouble();
      }
    });
  }

  void _decrementHalfStar() {
    setState(() {
      _rating -= 0.5;
      if (_rating < 0.0) {
        _rating = 0.0;
      }
    });
  }

////////////////////////////// Pusher Annuler //////////////////////////////
  Future reservation_annuler() async {
    pusherAnnuler = PusherChannelsFlutter.getInstance();

    void AnnuleronConnectionStateChange(
        dynamic currentState, dynamic previousState) {
      print("Connection Annuler: $currentState");
    }

    void AnnuleronError(String message, int? code, dynamic e) {
      print("onError Annuler: $message code: $code exception: $e");
    }

    Future<void> AnnuleronEvent(PusherEvent event) async {
      print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz Annuler Client");
      print("onEvent Annuler: ${event.data.toString()}");
      if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString()) != null &&
          jsonDecode(event.data.toString())['id'] != null &&
          jsonDecode(event.data.toString())['id'].toString() ==
              widget.reservation.reservation_id) {
        String result = await widget.reservation.fetchReservationstates();

        CancelDialog(context);
      } else if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString())['reservation'] != null &&
          jsonDecode(event.data.toString())['reservation']['id'] ==
              int.parse(widget.reservation.reservation_id)) {
        final prefs = await SharedPreferences.getInstance();
        print(
            "fffffffffffffffffffffffffff 1${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
        prefs.setString(
            'solde',
            jsonDecode(event.data.toString())['reservation']['user']['account']
                    ['solde']
                .toString());
        widget.reservation.timetraject =
            jsonDecode(event.data.toString())['reservation']['duration'];
        GetSolde();
        if (widget.reservation.allchauffeurs.isEmpty) {
          print("Pusher lunching");
          widget.reservation.allchauffeurs.add(Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "Annuler pusher"));
        } else {
          print("Pusher lunching 2");

          widget.reservation.allchauffeurs[0] = Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "Annuler pusher");
        }
        setState(() {
          showFindingDriver = false;
        });
        if (widget.reservation.now == false) {
          FoundChauffeur(context);
        }

        String temp = await widget.reservation.calculateTravelTime(
          apiKey: distanceApiKey,
          destination: LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          ),
          origin: LatLng(
            widget.reservation.allchauffeurs[0].latitude,
            widget.reservation.allchauffeurs[0].lontitude,
          ),
        );
        setState(() {
          time = temp;
        });
      }
    }

    void AnnuleronSubscriptionError(String message, dynamic e) {
      print("onSubscriptionError Annuler: $message Exception: $e");
    }

    void AnnuleronDecryptionFailure(String event, String reason) {
      print("onDecryptionFailure Annuler: $event reason: $reason");
    }

    void AnnuleronMemberAdded(String channelName, PusherMember member) {
      print("onMemberAdded Annuler:  $channelName user: $member");
    }

    void AnnuleronMemberRemoved(String channelName, PusherMember member) {
      print("onMemberRemoved Annuler: $channelName user: $member");
    }

    void AnnuleronSubscriptionCount(String channelName, int subscriptionCount) {
      print(
          "onSubscriptionCount Annuler: $channelName subscriptionCount: $subscriptionCount");
    }

    void AnnuleronSubscriptionSucceeded(String channelName, dynamic data) {
      print("onSubscriptionSucceeded Annuler: $channelName data: $data");
      final me = pusherAnnuler.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusherAnnuler.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: AnnuleronConnectionStateChange,
        onError: AnnuleronError,
        onSubscriptionSucceeded: AnnuleronSubscriptionSucceeded,
        onEvent: AnnuleronEvent,
        onSubscriptionError: AnnuleronSubscriptionError,
        onDecryptionFailure: AnnuleronDecryptionFailure,
        onMemberAdded: AnnuleronMemberAdded,
        onMemberRemoved: AnnuleronMemberRemoved,
        onSubscriptionCount: AnnuleronSubscriptionCount,
      );
      await pusherAnnuler.subscribe(channelName: 'reservation-annuler');
      await pusherAnnuler.connect();
    } catch (e) {
      print("error in initialization: $e");
    }
  }

  ////////////////////////////// Pusher Terminer //////////////////////////////

  Future reservation_terminer() async {
    pusherTerminer = PusherChannelsFlutter.getInstance();

    void TermineronConnectionStateChange(
        dynamic currentState, dynamic previousState) {
      print("Connection Terminer: $currentState");
    }

    void TermineronError(String message, int? code, dynamic e) {
      print("onError Terminer : $message code: $code exception: $e");
    }

    Future<void> TermineronEvent(PusherEvent event) async {
      print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz Terminer Client");
      print("onEvent Terminer: ${event.data.toString()}");
      print(jsonDecode(event.data.toString())['data']['event']);
      print("----------------------------------------------------");
      if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString())['data'] != null &&
          jsonDecode(event.data.toString())['data']['data'] != null &&
          jsonDecode(event.data.toString())['data']['data'].toString() ==
              widget.reservation.reservation_id) {
        if (jsonDecode(event.data.toString())['data']['event'].toString() ==
            'reservation-annuler') {
          print("mmmmmmmmmmmmmmmmmmmmmmmmmmm reservation-annuler");
          await widget.reservation.fetchReservationstates();

          final prefs = await SharedPreferences.getInstance();
          print(
              "fffffffffffffffffffffffffff 2${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
          prefs.setString(
              'solde',
              jsonDecode(event.data.toString())['data']['data']['user']
                      ['account']['solde']
                  .toString());
          CancelDialog(context);
          GetSolde();
        } else if (jsonDecode(event.data.toString())['data']['event']
                .toString() ==
            'reservation-accepted') {
          print("mmmmmmmmmmmmmmmmmmmmmmmmmmm reservation-accepted");
          final prefs = await SharedPreferences.getInstance();
          print(
              "fffffffffffffffffffffffffff 3${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
          prefs.setString(
              'solde',
              jsonDecode(event.data.toString())['data']['data']['user']
                      ['account']['solde']
                  .toString());
          widget.reservation.timetraject =
              jsonDecode(event.data.toString())['data']['data']['duration'];
          widget.reservation.referenceNumber =
              jsonDecode(event.data.toString())['data']['data']
                  ['reference_number'];
          print("Pusher lunching 4");
          GetSolde();
          widget.reservation.allchauffeurs.add(Chauffeur.fromJson(
              jsonDecode(event.data.toString())['data']['data']['chauffeur'],
              jsonDecode(event.data.toString())['data']['data']['vehicule'],
              "Terminer pusher"));
          print(
              "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 5");
          widget.reservation.cahufURL =
              widget.reservation.allchauffeurs[0].Image;
          setState(() {
            showFindingDriver = false;
          });
          if (widget.reservation.now == false) {
            FoundChauffeur(context);
          }

          String temp = await widget.reservation.calculateTravelTime(
            apiKey: distanceApiKey,
            destination: LatLng(
              widget.reservation.address_depart!.latitude,
              widget.reservation.address_depart!.longitude,
            ),
            origin: LatLng(
              widget.reservation.allchauffeurs[0].latitude,
              widget.reservation.allchauffeurs[0].lontitude,
            ),
          );
          setState(() {
            time = temp;
          });
        } else if (jsonDecode(event.data.toString())['data']['event']
                .toString() ==
            'reservation-terminer') {
          print("mmmmmmmmmmmmmmmmmmmmmmmmmmm reservation-terminer");

          if (show == false) {
            show = true;
            _showCongratulatoryOverlay(context);
          }
        } else if (jsonDecode(event.data.toString())['data']['event']
                .toString() ==
            'notification-send') {
          print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz 21");
          if (jsonDecode(event.data.toString())['data']['data']['type']
                      .toString() ==
                  "EnterZone" &&
              widget.reservation.isnear == true) {
          } else {
            if (jsonDecode(event.data.toString())['data']['data']['type']
                    .toString() ==
                "EnterZone") {
              widget.reservation.isnear = true;
            }
            _addDialogToQueue(
              context,
              jsonDecode(event.data.toString())['data']['data']['message']
                  .toString(),
              jsonDecode(event.data.toString())['data']['data']['title']
                  .toString(),
              jsonDecode(event.data.toString())['data']['data']['type']
                  .toString(),
            );
          }
        }
      } else if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString())['data'] != null &&
          jsonDecode(event.data.toString())['data']['data']['id'].toString() ==
              widget.reservation.reservation_id &&
          jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-accepted') {
        final prefs = await SharedPreferences.getInstance();
        print(
            "fffffffffffffffffffffffffff 4${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
        prefs.setString(
            'solde',
            jsonDecode(event.data.toString())['data']['data']['user']['account']
                    ['solde']
                .toString());
        widget.reservation.timetraject =
            jsonDecode(event.data.toString())['data']['data']['duration'];
        print("Pusher lunching 3");
        GetSolde();
        widget.reservation.allchauffeurs.add(Chauffeur.fromJson(
            jsonDecode(event.data.toString())['data']['data']['chauffeur'],
            jsonDecode(event.data.toString())['data']['data']['vehicule'],
            "Terminer pusher"));
        print(
            "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 4");
        setState(() {
          widget.reservation.cahufURL =
              widget.reservation.allchauffeurs[0].Image;

          showFindingDriver = false;
        });
        if (widget.reservation.now == false) {
          FoundChauffeur(context);
        }

        String temp = await widget.reservation.calculateTravelTime(
          apiKey: distanceApiKey,
          destination: LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          ),
          origin: LatLng(
            widget.reservation.allchauffeurs[0].latitude,
            widget.reservation.allchauffeurs[0].lontitude,
          ),
        );
        setState(() {
          time = temp;
        });
      } else if (jsonDecode(event.data.toString())['data']['event']
                  .toString() ==
              'reservation-annuler' &&
          jsonDecode(event.data.toString())['data']['data']['id'].toString() ==
              widget.reservation.reservation_id) {
        print("mmmmmmmmmmmmmmmmmmmmmmmmmmm reservation-annuler");

        await widget.reservation.fetchReservationstates();

        final prefs = await SharedPreferences.getInstance();
        print(
            "fffffffffffffffffffffffffff 5${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
        prefs.setString(
            'solde',
            jsonDecode(event.data.toString())['data']['data']['user']['account']
                    ['solde']
                .toString());
        CancelDialog(context);
        GetSolde();
      } else if (jsonDecode(event.data.toString())['data']['event']
              .toString() ==
          'notification-send') {
        print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz 22");
        if (jsonDecode(event.data.toString())['data']['data']['user_id']
                .toString() ==
            widget.reservation.allchauffeurs[0].id.toString()) {
          if (jsonDecode(event.data.toString())['data']['data']['type']
                      .toString() ==
                  "EnterZone" &&
              widget.reservation.isnear == true) {
          } else {
            if (jsonDecode(event.data.toString())['data']['data']['type']
                    .toString() ==
                "EnterZone") {
              widget.reservation.isnear = true;
            }
            _addDialogToQueue(
              context,
              jsonDecode(event.data.toString())['data']['data']['message']
                  .toString(),
              jsonDecode(event.data.toString())['data']['data']['title']
                  .toString(),
              jsonDecode(event.data.toString())['data']['data']['type']
                  .toString(),
            );
          }
        }
      } else if (jsonDecode(event.data.toString())['data']['event']
              .toString() ==
          'reservation-terminer') {
        print("mmmmmmmmmmmmmmmmmmmmmmmmmmm reservation-terminer");

        if (show == false) {
          show = true;
          _showCongratulatoryOverlay(context);
        }
      }
    }

    void TermineronSubscriptionError(String message, dynamic e) {
      print("onSubscriptionError Terminer: $message Exception: $e");
    }

    void TermineronDecryptionFailure(String event, String reason) {
      print("onDecryptionFailure Terminer: $event reason: $reason");
    }

    void TermineronMemberAdded(String channelName, PusherMember member) {
      print("onMemberAdded Terminer: $channelName user: $member");
    }

    void TermineronMemberRemoved(String channelName, PusherMember member) {
      print("onMemberRemoved Terminer: $channelName user: $member");
    }

    void TermineronSubscriptionCount(
        String channelName, int subscriptionCount) {
      print(
          "onSubscriptionCount Terminer: $channelName subscriptionCount: $subscriptionCount");
    }

    void TermineronSubscriptionSucceeded(String channelName, dynamic data) {
      print("onSubscriptionSucceeded Terminer: $channelName data: $data");
      final me = pusherTerminer.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusherTerminer.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: TermineronConnectionStateChange,
        onError: TermineronError,
        onSubscriptionSucceeded: TermineronSubscriptionSucceeded,
        onEvent: TermineronEvent,
        onSubscriptionError: TermineronSubscriptionError,
        onDecryptionFailure: TermineronDecryptionFailure,
        onMemberAdded: TermineronMemberAdded,
        onMemberRemoved: TermineronMemberRemoved,
        onSubscriptionCount: TermineronSubscriptionCount,
      );
      await pusherTerminer.subscribe(channelName: 'reservation-terminer');
      await pusherTerminer.connect();
    } catch (e) {
      print("error in initialization: $e");
    }
  }

  ////////////////////////////// Pusher Accepter //////////////////////////////

  Future reservation_accepted() async {
    pusherAccepter = PusherChannelsFlutter.getInstance();

    void AcceptedonConnectionStateChange(
        dynamic currentState, dynamic previousState) {
      print("Connection ACCEPTER: $currentState");
    }

    void AcceptedonError(String message, int? code, dynamic e) {
      print("onError ACCEPTER: $message code: $code exception: $e");
    }

    Future<void> AcceptedonEvent(PusherEvent event) async {
      print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz  ACCEPTER Client");
      print("onEvent: $event");
      if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString())['reservation'] != null &&
          jsonDecode(event.data.toString())['reservation']['id'] ==
              int.parse(widget.reservation.reservation_id)) {
        final prefs = await SharedPreferences.getInstance();
        print(
            "fffffffffffffffffffffffffff 6${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
        prefs.setString(
            'solde',
            jsonDecode(event.data.toString())['reservation']['user']['account']
                    ['solde']
                .toString());
        widget.reservation.timetraject =
            jsonDecode(event.data.toString())['reservation']['duration'];
        GetSolde();
        if (widget.reservation.allchauffeurs.isEmpty) {
          widget.reservation.allchauffeurs.add(Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "accepted pusher"));
          widget.reservation.cahufURL =
              widget.reservation.allchauffeurs[0].Image;
        } else {
          widget.reservation.allchauffeurs[0] = Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "accepted pusher");
          widget.reservation.cahufURL =
              widget.reservation.allchauffeurs[0].Image;
        }
        setState(() {
          showFindingDriver = false;
        });
        if (widget.reservation.now == false) {
          FoundChauffeur(context);
        }

        String temp = await widget.reservation.calculateTravelTime(
          apiKey: distanceApiKey,
          destination: LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          ),
          origin: LatLng(
            widget.reservation.allchauffeurs[0].latitude,
            widget.reservation.allchauffeurs[0].lontitude,
          ),
        );
        setState(() {
          time = temp;
        });
      }
    }

    void AcceptedonSubscriptionError(String message, dynamic e) {
      print("onSubscriptionError ACCEPTER:  $message Exception: $e");
    }

    void AcceptedonDecryptionFailure(String event, String reason) {
      print("onDecryptionFailure ACCEPTER: $event reason: $reason");
    }

    void AcceptedonMemberAdded(String channelName, PusherMember member) {
      print("onMemberAdded ACCEPTER: $channelName user: $member");
    }

    void AcceptedonMemberRemoved(String channelName, PusherMember member) {
      print("onMemberRemoved: $channelName user: $member");
    }

    void AcceptedonSubscriptionCount(
        String channelName, int subscriptionCount) {
      print(
          "onSubscriptionCount: $channelName subscriptionCount: $subscriptionCount");
    }

    void AcceptedonSubscriptionSucceeded(String channelName, dynamic data) {
      print("onSubscriptionSucceeded: $channelName data: $data");
      final me = pusherAccepter.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusherAccepter.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: AcceptedonConnectionStateChange,
        onError: AcceptedonError,
        onSubscriptionSucceeded: AcceptedonSubscriptionSucceeded,
        onEvent: AcceptedonEvent,
        onSubscriptionError: AcceptedonSubscriptionError,
        onDecryptionFailure: AcceptedonDecryptionFailure,
        onMemberAdded: AcceptedonMemberAdded,
        onMemberRemoved: AcceptedonMemberRemoved,
        onSubscriptionCount: AcceptedonSubscriptionCount,
      );
      await pusherAccepter.subscribe(channelName: 'reservation-accepted');
      await pusherAccepter.connect();
    } catch (e) {
      print("error in initialization: $e");
    }
  }

///////////////////////////////// Notification ///////////////////////////////////

  Future Pusher_Notification() async {
    pusherAnnuler = PusherChannelsFlutter.getInstance();

    void NotificationStateChange(dynamic currentState, dynamic previousState) {
      print("Connection Annuler: $currentState");
    }

    void NotificationError(String message, int? code, dynamic e) {
      print("onError Annuler: $message code: $code exception: $e");
    }

    Future<void> NotificationEvent(PusherEvent event) async {
      print("zzzzzzzzzzzzzzzzzzzzzzzzzzzz Annuler Client");
      print("onEvent Annuler: ${event.data.toString()}");
      if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString()) != null &&
          jsonDecode(event.data.toString())['id'] != null &&
          jsonDecode(event.data.toString())['id'].toString() ==
              widget.reservation.reservation_id) {
        String result = await widget.reservation.fetchReservationstates();

        CancelDialog(context);
      } else if (widget.reservation.reservation_id != '0' &&
          jsonDecode(event.data.toString())['reservation'] != null &&
          jsonDecode(event.data.toString())['reservation']['id'] ==
              int.parse(widget.reservation.reservation_id)) {
        final prefs = await SharedPreferences.getInstance();
        print(
            "fffffffffffffffffffffffffff 7${jsonDecode(event.data.toString())['data']['data']['user']['account']['solde']}");
        prefs.setString(
            'solde',
            jsonDecode(event.data.toString())['reservation']['user']['account']
                    ['solde']
                .toString());
        widget.reservation.timetraject =
            jsonDecode(event.data.toString())['reservation']['duration'];
        GetSolde();
        if (widget.reservation.allchauffeurs.isEmpty) {
          print("Pusher lunching");
          widget.reservation.allchauffeurs.add(Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "Annuler pusher"));
        } else {
          print("Pusher lunching 2");

          widget.reservation.allchauffeurs[0] = Chauffeur.fromJson(
              jsonDecode(event.data.toString())['reservation']['chauffeur'],
              jsonDecode(event.data.toString())['reservation']['vehicule'],
              "Annuler pusher");
        }
        setState(() {
          showFindingDriver = false;
        });
        if (widget.reservation.now == false) {
          FoundChauffeur(context);
        }

        String temp = await widget.reservation.calculateTravelTime(
          apiKey: distanceApiKey,
          destination: LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          ),
          origin: LatLng(
            widget.reservation.allchauffeurs[0].latitude,
            widget.reservation.allchauffeurs[0].lontitude,
          ),
        );
        setState(() {
          time = temp;
        });
      }
    }

    void NotificationonSubscriptionError(String message, dynamic e) {
      print("onSubscriptionError Annuler: $message Exception: $e");
    }

    void NotificationonDecryptionFailure(String event, String reason) {
      print("onDecryptionFailure Annuler: $event reason: $reason");
    }

    void NotificationonMemberAdded(String channelName, PusherMember member) {
      print("onMemberAdded Annuler:  $channelName user: $member");
    }

    void NotificationnMemberRemoved(String channelName, PusherMember member) {
      print("onMemberRemoved Annuler: $channelName user: $member");
    }

    void NotificationSubscriptionCount(
        String channelName, int subscriptionCount) {
      print(
          "onSubscriptionCount Annuler: $channelName subscriptionCount: $subscriptionCount");
    }

    void NotificationSubscriptionSucceeded(String channelName, dynamic data) {
      print("onSubscriptionSucceeded Annuler: $channelName data: $data");
      final me = pusherAnnuler.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusherAnnuler.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: NotificationStateChange,
        onError: NotificationError,
        onSubscriptionSucceeded: NotificationSubscriptionSucceeded,
        onEvent: NotificationEvent,
        onSubscriptionError: NotificationonSubscriptionError,
        onDecryptionFailure: NotificationonDecryptionFailure,
        onMemberAdded: NotificationonMemberAdded,
        onMemberRemoved: NotificationnMemberRemoved,
        onSubscriptionCount: NotificationSubscriptionCount,
      );
      await pusherAnnuler.subscribe(channelName: 'notification-send');
      await pusherAnnuler.connect();
    } catch (e) {
      print("error in initialization: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: widget._driverInfoSheetController,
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
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              const DragHandle(),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Container(
                    color: Colors.grey.shade100,
                    width: double.infinity,
                    child: Column(
                      children: [
                        showFindingDriver
                            ? findingDriverWidget()
                            : driverInfoWidget(
                                widget.reservation.allchauffeurs[0]),
                        departureAndDestinationWidget(),
                        const SizedBox(height: 10),
                        trajetInfoWidget(),
                        const SizedBox(height: 10),
                        manageRideWidget(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? selectedCancellationReason = 'Changement de plans';
  Widget driverInfoWidget(Chauffeur driver) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.reservation.step < 5)
            Text(
              "${translate('Arrivée dans ')} ${time == '' ? '...' : time}",
              style: const TextStyle(
                fontSize: 20, // Assuming FontSizes.x2Large is 20
                fontWeight: FontWeight.w800,
              ),
            ),
          if (widget.reservation.step >= 5)
            Text(
              translate('Enjoy your ride '),
              style: const TextStyle(
                fontSize: 20, // Assuming FontSizes.x2Large is 20
                fontWeight: FontWeight.w800,
              ),
            ),
          Row(
            children: [
              Text(
                "${driver.carType}, ${driver.model}, ${driver.Color}",
                style: const TextStyle(
                  fontSize: 16, // Assuming FontSizes.medium is 16
                  fontWeight: FontWeight.w400,
                  color: Colors.black54,
                ),
              ),
              // car plate number
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                margin: const EdgeInsets.only(left: 10),
                child: Text(
                  driver.matricule,
                  style: const TextStyle(
                    fontSize: 16, // Assuming FontSizes.medium is 16
                    fontWeight: FontWeight.w400,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
          driverInfo(driver),
          const SizedBox(height: 10),
          Center(
            child: Container(
              height: 40,
              width: 300,
              decoration: BoxDecoration(
                color:
                    AppColors.primaryGreenLight, // Light green background color
                borderRadius: BorderRadius.circular(50), // Rounded corners
              ),
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(
                      const Color.fromARGB(255, 220, 244, 237)),
                  foregroundColor: MaterialStateProperty.all(
                      AppColors.primaryGreenLight), // Dark green text color
                ),
                icon: const Icon(Icons.check_circle,
                    color: AppColors.primaryGreenDark), // Dark green icon
                label: Text(
                  translate('Reservation accepte'),
                  style: const TextStyle(
                      color:
                          AppColors.primaryGreenDark), // Dark green text color
                ),
              ),
            ),
          ),

          /*  SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                FermerResevation(context);
              },
              style: BtnStyles.primaryBtn(),
              icon: Icon(Icons.check),
              label: Text(
                  //  ? 'Chauffeur est arrive'
                  translate('Cloture la reservation')),
            ),
          ),*/
          const SizedBox(height: 10),
          const Divider(),
        ],
      ),
    );
  }

  void _showCongratulatoryOverlay(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (BuildContext context) {
        return Stack(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              color: const Color.fromRGBO(
                  128, 128, 128, 0.3), // Grey color with 30% opacity
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
              left: MediaQuery.of(context).size.width * 0.1,
              width: MediaQuery.of(context).size.width * 0.8,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    color: Colors.white,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CongratulatoryDialog(
                        reservation: widget.reservation,
                        removeOverlayCallback: () {
                          overlayEntry.remove();
                        },
                      ), // Your custom widget here
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(overlayEntry);
  }

  FoundChauffeur(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                ),
                const Icon(
                  Icons.check_circle_outline,
                  size: 50,
                  color: AppColors.primaryGreenDark,
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate('Congratulations!'),
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    translate('Your traject is Createad'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () async {
                    widget.reservation.resetData();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                      (Route<dynamic> route) => false,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TrajetsScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      translate('OK'),
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget driverInfo(Chauffeur driver) {
    print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 6");
    print(widget.reservation.cahufURL);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            foregroundColor: Colors.white,
            backgroundColor: Colors.white,
            backgroundImage: NetworkImage(widget.reservation.cahufURL),
          ),
          const SizedBox(width: 10),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${driver.firstName} ${driver.lastName}",
                    style: const TextStyle(
                      fontSize: 16, // Assuming FontSizes.medium is 16
                      fontWeight: FontWeight.w800,
                    ),
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              )),
          const Spacer(),
          GestureDetector(
            onTap: () async {
              String url = 'tel:+${driver.phoneNumber}';
              // Construct the tel: URL with the phone number

              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              child: Icon(
                Icons.phone,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: () async {
              String url = 'https://wa.me/${driver.phoneNumber}';
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              child: Image.asset(
                'assets/images/icons/whatsapp.png',
                color: Colors.white,
                width: 20,
                height: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget manageRideWidget(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Gérer le trajet').toUpperCase(),
              style: const TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w800,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 10),
          /* const MenuItem(
            icon: CupertinoIcons.share,
            title: 'Partager le trajet',
          ),
          const CDivider(),*/
          if (showFindingDriver == false)
            MenuItem(
              onTap: () async {
                String url =
                    'tel:+${widget.reservation.allchauffeurs[0].phoneNumber}'; // Construct the tel: URL with the phone number

                try {
                  await launchUrl(Uri.parse(url));
                } catch (e) {
                  throw 'Could not launch $url';
                }
              },
              icon: CupertinoIcons.phone,
              title: translate('Contacter le chauffeur'),
            ),
          if (showFindingDriver == false) const CDivider(),
          if (cancel)
            MenuItem(
              icon: CupertinoIcons.xmark,
              title: translate('Annuler le trajet'),
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled:
                      true, // Ensure that the sheet occupies the full screen
                  context: context,
                  builder: (context) {
                    final TextEditingController cancellationReasonController =
                        TextEditingController();

                    return SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Close button icon
                            Row(
                              children: [
                                const Spacer(),
                                IconButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  icon: const Icon(Icons.close),
                                  style: BtnStyles.iconBtn(
                                      paddingX: 5, paddingY: 5),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.do_disturb,
                              color: Colors.red,
                              size: 70,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              translate(
                                  "Êtes-vous sûr(e) de vouloir supprimer cet élément ?"),
                              style: const TextStyle(
                                fontSize: FontSizes.x3Large,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            // light text
                            const SizedBox(height: 10),
                            Text(
                              translate(
                                  'We know that you are in a hurry, but please take a moment the driver is on his way to you.'),
                              style: const TextStyle(
                                fontSize: FontSizes.medium,
                                fontWeight: FontWeight.w400,
                                color: Colors.black54,
                              ),
                            ),
                            const CDivider(
                              marginY: 20,
                              paddingX: 0,
                            ),
                            /* TextField(
                            controller: cancellationReasonController,
                            decoration: InputStyles.cancelButton(
                              hintText: "Cause d'annulation",
                              prefixIcon: Icons.person_outline,
                            ),
                            autofocus: true,
                          ),*/
                            DropdownButtonFormField<String>(
                              value: selectedCancellationReason,
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedCancellationReason = newValue;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: translate("Cause d'annulation"),
                                hintStyle: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade600,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 20),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                border: const OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.red.shade900),
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(8)),
                                ),
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  size: 28,
                                  color: Colors.red.shade900,
                                ),
                              ),
                              items: <String>[
                                'Changement de plans',
                                'Trouvé un moyen de transport alternatif',
                                'Retard ou longue attente',
                                'Situations d\'urgence',
                                'Emplacement de prise en charge incorrect',
                                'Préoccupations concernant le tarif',
                                'Préoccupations liées au conducteur',
                                'Problèmes techniques',
                                'Indisponibilité du type de véhicule souhaité',
                                'Mauvais temps',
                                'Changement de circonstances',
                                'Obstacles imprévus',
                              ].map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.7, // Set a fixed width
                                    child: Text(
                                      translate(value),
                                      style: const TextStyle(fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(
                              height: 10,
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  GetSolde();
                                  pusherAnnuler.disconnect();
                                  pusherTerminer.disconnect();
                                  pusherAccepter.disconnect();
                                  await widget.reservation.annuleReservation(
                                      selectedCancellationReason ??
                                          translate('aucun raison choisi'));

                                  widget.reservation.resetData();

                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const HomeScreen(),
                                    ),
                                    (Route<dynamic> route) => false,
                                  ); //   context.pushReplacement('/map');
                                },
                                style: BtnStyles.btnDanger(),
                                child:
                                    Text(translate("Oui, annuler le trajet")),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // no keep ride btn
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                style: BtnStyles.ghostBtn(),
                                child:
                                    Text(translate("Non, conserver le trajet")),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          MenuItem(
            icon: Icons.local_police,
            title: translate("Appel urgence"),
            onTap: () {
              showModalBottomSheet(
                isScrollControlled:
                    true, // Ensure that the sheet occupies the full screen
                context: context,
                builder: (context) {
                  final TextEditingController cancellationReasonController =
                      TextEditingController();

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Close button icon
                          Row(
                            children: [
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const Icon(Icons.close),
                                style:
                                    BtnStyles.iconBtn(paddingX: 5, paddingY: 5),
                              ),
                            ],
                          ),
                          const Center(
                              child: Icon(
                            Icons.local_police_rounded,
                            color: Colors.red,
                            size: 70,
                          )),
                          const SizedBox(height: 10),
                          Center(
                              child: Text(
                            translate("Appel d'Urgence"),
                            style: const TextStyle(
                              fontSize: FontSizes.x3Large,
                              fontWeight: FontWeight.w900,
                            ),
                          )),
                          // light text

                          const CDivider(
                            marginY: 20,
                            paddingX: 0,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_police,
                            text: translate("Police"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_fire_department,
                            text: translate("Pompiers"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_hospital,
                            text: translate("Service d'Assistance"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: BtnStyles.ghostBtn(),
                              child: Text(translate("Annuler")),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (widget.reservation.referenceNumber != '0')
            MenuItem(
                onTap: () async {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return ThreeStepDialog(
                          widget.reservation.referenceNumber);
                    },
                  );
                },
                icon: Icons.flag,
                title: translate('Réclamer ce trajet')),
        ],
      ),
    );
  }

  getNmae() {
    if (widget.reservation.selected_car?.label != null) {
      return widget.reservation.selected_car?.label;
    } else if (widget.reservation.allchauffeurs[0].carType != '') {
      return widget.reservation.allchauffeurs[0].carType;
    } else {
      return null;
    }
  }

  Widget trajetInfoWidget() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Trajet info').toUpperCase(),
              style: const TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w800,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(
              Icons.directions_car,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(getNmae() ?? translate('error')),
          ),
          const CDivider(),
          ListTile(
            leading: const Icon(
              Icons.payment,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(translate(widget.reservation.getMethode())),
            trailing: SizedBox(
                width: 150,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.reservation.selected_car?.PriceSmall == '0')
                      Text(
                        '${double.parse(widget.reservation.selected_car?.priceReservations ?? '0').toStringAsFixed(1)} MAD',
                        style: const TextStyle(
                          color: AppColors.primaryGreenDark,
                          fontWeight: FontWeight.w800,
                          fontSize: FontSizes.large,
                        ),
                      ),
                    if (widget.reservation.selected_car?.PriceSmall != '0')
                      Text(
                        (double.parse(widget.reservation.selected_car
                                    ?.priceReservations ??
                                '0')
                            .toStringAsFixed(1)),
                        style: const TextStyle(
                          color: Colors.grey, // Set text color to grey
                          fontWeight: FontWeight.w800,
                          fontSize: FontSizes.large,
                          decoration: TextDecoration
                              .lineThrough, // Add line through text
                        ),
                      ),
                    if (widget.reservation.selected_car?.PriceSmall != '0')
                      const SizedBox(
                        width: 5,
                      ),
                    if (widget.reservation.selected_car?.PriceSmall != '0')
                      Text(
                        '${double.parse(widget.reservation.selected_car?.PriceSmall ?? '0').toStringAsFixed(1)} MAD',
                        style: const TextStyle(
                          color: AppColors.primaryGreenDark,
                          fontWeight: FontWeight.w800,
                          fontSize: FontSizes.large,
                        ),
                      ),
                  ],
                )),
          ),
          ListTile(
            leading: const Icon(
              Icons.timelapse,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(translate('Durée ')),
            trailing: Text(
              "${widget.reservation.timetraject} min",
              style: const TextStyle(
                color: AppColors.primaryGreenDark,
                fontWeight: FontWeight.w800,
                fontSize: FontSizes.large,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget departureAndDestinationWidget() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Stepper(
            connectorThickness: 2,
            physics: const NeverScrollableScrollPhysics(),
            connectorColor: MaterialStateColor.resolveWith((states) {
              return Colors.grey.shade300;
            }),
            currentStep: 0,
            margin: const EdgeInsets.symmetric(vertical: 0),
            controlsBuilder: (context, details) {
              return Container();
            },
            stepIconBuilder: (stepIndex, stepState) {
              return Container(
                width: 23,
                height: 23,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreenDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 18,
                ),
              );
            },
            steps: [
              Step(
                title:
                    Text(widget.reservation.address_depart?.address ?? 'error'),
                subtitle: const Text(''),
                content: const SizedBox.shrink(),
              ),
              /* Step(
                title: Text('Ajouter une arrét',
                    style: TextStyle(color: Colors.black45)),
                subtitle: Text('Choisissez une destination',
                    style: TextStyle(color: Colors.black45)),
                content: SizedBox.shrink(),
              ),*/
              Step(
                title:
                    Text(widget.reservation.address_arrive?.address ?? 'error'),
                subtitle: const Text(""),
                content: const SizedBox.shrink(),
              ),
            ],
            onStepTapped: (value) {
              /* if (value == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AjouterArretScreen(reservation: widget.reservation),
                  ),
                );
                //context.go('/map/ajouter-arret');
              }*/
            },
          ),
        ],
      ),
    );
  }

  Widget findingDriverWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      width: double.infinity,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Trouver votre chauffeur...'),
            style: const TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            valueColor:
                const AlwaysStoppedAnimation(AppColors.primaryGreenDark),
            backgroundColor: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(9999),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  FermerResevation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  child: Image.asset(
                    'assets/images/icons/ploik.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate("Êtes-vous arrivé ?"),
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    translate("Confirmer pour fermer la réservation"),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 32.0),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            translate('Annuler'),
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          _showCongratulatoryOverlay(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreenDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            translate('OK'),
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ]),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }

  CancelDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return WillPopScope(
            onWillPop: () async {
              // Disable dialog close on back button press
              return false;
            },
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              elevation: 0.0,
              backgroundColor: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      height: 20,
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16.0),
                        topRight: Radius.circular(16.0),
                      ),
                      child: Image.asset(
                        'assets/images/icons/stubborn-icon-design-free-vector-Photoroom.png-Photoroom.png', // Replace with your image asset path
                        width: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        translate("La course a été annulée."),
                        style: const TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        translate(
                            "Veuillez créer un autre cours si vous souhaitez toujours réserver une autre course"),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16.0,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    ElevatedButton(
                      onPressed: () async {
                        widget.reservation.resetData();

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                          (Route<dynamic> route) => false,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TrajetsScreen(),
                          ),
                        );
                        if (widget.reservation.incase != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TrajetsDetailsScreen(
                                  reservation: widget.reservation.incase!),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreenDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          translate('OK'),
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],
                ),
              ),
            ));
      },
    );
  }

  bool _pauseDialogQueue = false;

  void _addDialogToQueue(
      BuildContext context, String Message, String title, String Type) {
    setState(() {});
    _dialogQueue.add(DialogItem(
        context: context, message: Message, title: title, type: Type));
    print(
        "zzzzzzzzzzzzzzzzzzzzzzzzzzzz ${_dialogQueue.length}${!_isDialogShowing && _dialogQueue.isNotEmpty && !_pauseDialogQueue}");
    _showNextDialog();
  }

  Future<void> _showNextDialog() async {
    if (!_isDialogShowing && _dialogQueue.isNotEmpty && !_pauseDialogQueue) {
      DialogItem dialogIte = _dialogQueue.removeFirst();
      _isDialogShowing = true;

      /*  AudioPlayer player = AudioPlayer();
      await player.setAsset(
          "assets/images/logos/mixkit-software-interface-start-2574.wav");
      player.play();*/
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Stack(
            children: <Widget>[
              Positioned(
                top:
                    0.0, // Set top to 0.0 to position the dialog at the top of the screen
                left: 0.0, // Set left to 0.0 to start from the left edge
                right: 0.0, // Set right to 0.0 to end at the right edge
                child: AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  content: Wrap(
                    children: [
                      CustomDialog(
                        stopandcontinue: (value) {
                          pauseResumeDialogQueue(value);
                        },
                        onDropOffSelected: () {},
                        dialogItem: dialogIte,
                        reservation: widget.reservation,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ).then((_) {
        _isDialogShowing = false;
        _showNextDialog();
      });

      Future.delayed(const Duration(seconds: 30), () {
        if (Navigator.of(dialogIte.context).canPop()) {
          Navigator.of(dialogIte.context).pop();
        }
      });
    }
  }

// Method to pause or resume the dialog queue
  void pauseResumeDialogQueue(bool pause) {
    setState(() {
      _pauseDialogQueue = pause;
    });
  }

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> GetSolde() async {
    // Wait for 2 seconds

    // Retrieve the value from local storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer ${prefs.getString('token')}";

    /* String? authToken =
        "Bearer 849|VGSbRsFtaxXk7zP0oc1f0WTrANRDehKexpNN5maL4a7b59bf";*/

    try {
      final response = await http.post(
        Uri.parse('$apiurl/getUserByToken'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );
      print(response.statusCode);
      jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo' ||
                media['collection_name'] == 'image') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }

        print(imageUrl);
        String? token = responseData['token'];
        String? googleId = responseData['user']['google_id'];
        String? name = responseData['user']['username'];
        String? phone = responseData['user']['phone_number'];
        String? email = responseData['user']['email'];
        int? city = responseData['user']['city_id'];
        String? ID = responseData['user']['id'].toString();
        String? Validated = responseData['user']['valide'].toString();
        String solde = responseData['user']['account']['solde'] ?? '0';

        print('Token: $token');
        print('Google ID: $googleId');
        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('City ID: $city');
        print('ID: $ID');
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('googleId', googleId ?? '');
        prefs.setString('phone', phone ?? '');
        prefs.setString('name', name ?? '');
        prefs.setString('email', email ?? '');
        prefs.setString('token', token ?? '');
        prefs.setString('city', city?.toString() ?? '');
        prefs.setString('user_id', ID);
        prefs.setString('valide', Validated);
        prefs.setString('profile', imageUrl);
        prefs.setString('solde', solde);
      } else {
        print("salam 4 ");
      }
    } catch (error) {
      print("salam 5 $error");
    }
  }
}

class CongratulatoryDialog extends StatefulWidget {
  final ReservationHandler reservation;
  final VoidCallback removeOverlayCallback;

  const CongratulatoryDialog({
    Key? key,
    required this.reservation,
    required this.removeOverlayCallback,
  }) : super(key: key);

  @override
  _CongratulatoryDialogState createState() => _CongratulatoryDialogState();
}

class _CongratulatoryDialogState extends State<CongratulatoryDialog> {
  String loadingButton = '';

  TextEditingController commentController = TextEditingController();
  double rating = 5.0;
  final int starLength = 5;
  double _rating = 0;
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
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return /*WillPopScope(
        onWillPop: () async =>
            false, // Prevent the back button from closing the dialog
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child:*/
        SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            height: 500,
            child: SingleChildScrollView(
                child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16.0),
                      topRight: Radius.circular(16.0),
                    ),
                    child: Image.asset(
                      'assets/images/icons/man.png',
                      width: 250,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Container(
                    color: Colors.white, // Set the background color to green
                    child: const Divider(
                      color: AppColors.primaryGreenDark,
                      thickness: 1, // Adjust the thickness as needed
                      height: 1, // Adjust the height as needed
                      indent: 20, // Adjust the left indentation as needed
                      endIndent: 20, // Adjust the right indentation as needed
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      translate("Évaluez le conducteur"),
                      style: const TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      translate("Donnez votre avis honnête :)"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.0,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16.0),
                  StarRating(
                    mainAxisAlignment: MainAxisAlignment.center,
                    length: starLength,
                    rating: _rating,
                    color: AppColors.primaryGreenDark,
                    between: 5,
                    starSize: 30,
                    onRaitingTap: (rating) {
                      print('Clicked rating: $rating / $starLength');
                      setState(() {
                        _rating = rating;
                      });
                    },
                  ),
                  const SizedBox(height: 16.0),
                  // Comment text field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      controller: commentController,
                      decoration: InputDecoration(
                        hintText: translate("Écrivez votre commentaire ici..."),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          loadingButton = 'cancel';

                          submitAction(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: loadingButton == 'submit'
                              ? Colors.grey
                              : Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: (isloading && loadingButton != 'submit')
                              ? const CircularProgressIndicator(
                                  backgroundColor: Colors.white)
                              : Text(
                                  translate('Annuler'),
                                  style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          loadingButton = 'submit';
                          submitActionReview(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: loadingButton == 'cancel'
                              ? Colors.grey
                              : AppColors.primaryGreenDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: isloading && loadingButton == 'submit'
                              ? const CircularProgressIndicator(
                                  backgroundColor: Colors.white)
                              : Text(
                                  translate("Soumettre"),
                                  style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                ],
              ),
            )));
  }

  bool isloading = false;
  Future<void> submitActionReview(BuildContext context) async {
    setState(() {
      isloading = true;
    });
    await widget.reservation.submitReview(_rating, commentController.text);
    await widget.reservation.EndReservation();
    print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        isloading = false;
      });
      widget.removeOverlayCallback();

      widget.reservation.resetData();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (Route<dynamic> route) => false,
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const TrajetsScreen(),
        ),
      );
    });
  }

  Future<void> submitAction(BuildContext context) async {
    setState(() {
      isloading = true;
    });
    await widget.reservation.EndReservation();
    widget.reservation.resetData();

    setState(() {
      isloading = false;
    });
    widget.removeOverlayCallback();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
      (Route<dynamic> route) => false,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TrajetsScreen(),
      ),
    );
  }

  void finishAction() {
    Navigator.pop(context);
  }
}
