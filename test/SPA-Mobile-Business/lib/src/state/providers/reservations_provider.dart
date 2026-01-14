import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/utils/logger.dart';

// I know, I know, This code looks like trash. U
class ReservationsProvider extends ChangeNotifier {
  List<Reservation> _reservations = [];
  bool _loading = false;
  String _selectedStatus = 'tous';

  // List<String> _statuses = ['All', 'Received', 'Accepted', 'Processed', 'Canceled'];
  List<String> _statuses = ['tous', 'reçu', 'accepté', 'traité', 'annulé'];
  List<String> get statuses => _statuses;

  String get selectedStatus => _selectedStatus;

  set selectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  List<Reservation> filterReservations() {
    if (selectedStatus == 'tous') {
      return reservations;
    } else {
      return reservations
          .where((res) => res.bookingStatus.contains(selectedStatus))
          .toList();
    }
  }

  bool get loading => _loading;
  set loading(bool val) {
    if (val != _loading) {
      _loading = val;
      notifyListeners();
    }
  }

  ReservationsProvider() {
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    List<Reservation> placeses = [];
    List<Reservation> placeses_filtred = [];
    try {
      loading = true;
      String? localId = Prefs.getUserId();
      String userRole = Prefs.getUserRole();
      String authToken = Prefs.getAuthToken();
      http.Response? theResponse;
      List<http.Response> responses = [];
      Map? staffService;
      List staffServices = [];
      Map? staffSalon;
      if (userRole.toLowerCase() == 'spa owner') {
        theResponse = await SPAHttpClient().post('/getBookingBySpaOwnerId',
            includeUserIdInBody: true,
            headers: {'Authorization': 'Bearer $authToken'});
        // DevLogger.log("Response: ${theResponse.statusCode} ${theResponse.body}");
      } else if (userRole.toLowerCase() == 'staff') {
        final http.Response serviceByUserIdResponse = await SPAHttpClient()
            .post('/getServiceAndStaffAndSalonByUserId', body: {
          'user_id': localId,
          'role': userRole.toLowerCase(),
        }, headers: {
          'Authorization': 'Bearer $authToken'
        });

        if (serviceByUserIdResponse.statusCode == 200) {
          bool isNullOrEmpty(val) => val == null || val.isEmpty;
          final Map<String, dynamic> rawData =
              json.decode(serviceByUserIdResponse.body);

          if (rawData['status'] &&
              !isNullOrEmpty(rawData['salon_staff']) &&
              !isNullOrEmpty(rawData['salon_staff'][0]['salon']) &&
              !isNullOrEmpty(rawData['salon_staff'][0]['salon']['service'])) {
            final salonStaff = List.from(rawData['salon_staff']).firstWhere(
                (element) => element['user_id'].toString() == localId,
                orElse: () => rawData['salon_staff'][0]);

            staffSalon = salonStaff['salon'];
            // staffService = staffSalon!['service'][0];

            // loop on the user salon services to get all the services ids
            for (var i = 0; i < staffSalon!['service'].length; i++) {
              for (var inStaffService
                  in List.from(staffSalon['service'][i]['staff_service'])) {
                for (var inStaffMember in List.from(inStaffService['staff'])) {
                  if (inStaffMember['id'].toString() == localId.toString()) {
                    // DevLogger.log('=-=-=-=-=-=-=-=-=-=-=-=-==-=-');
                    // DevLogger.log(i.toString());
                    // DevLogger.log(inStaffMember.toString());
                    // DevLogger.log('=-=-=-=-=-=-=-=-=-=-=-=-==-=-');
                    staffServices.add(staffSalon['service'][i]);
                  }
                }
              }
            }
            //------------

            // int serviceId = staffService!['id'];

            for (var staffService in staffServices) {
              int serviceId = staffService['id'];
              DevLogger.log(
                  '===================dddd==========================================================================================');
              DevLogger.log(serviceId.toString());
              DevLogger.log(
                  '=============================================================================================================');
              final resp = await SPAHttpClient().post('/getBookingByServiceId',
                  body: {"service_id": "$serviceId"},
                  headers: {'Authorization': 'Bearer $authToken'});
              responses.add(resp);
            }
          } else {
            throw "data null";
          }
        } else {
          throw "status code is ${serviceByUserIdResponse.statusCode} for serviceByUserIdResponse";
        }
      } else {
        throw "Role is indefined";
      }

      if (responses.isNotEmpty) {
        for (var i = 0; i < responses.length; i++) {
          final http.Response response = responses[i];
          final staffService = staffServices[i];
          if (response.statusCode == 200 || response.statusCode == 201) {
            final Map<String, dynamic> data = json.decode(response.body);

            if (data['booking'] != null) {
              List<dynamic> salons = data['booking'];

              // DevLogger.log(salons.toString());
              List<Reservation> latestPlaces = salons.map((booking) {
                String dateString = booking['start_at'];
                DateTime dateTime = DateTime.parse(dateString);
                String formattedDate =
                    DateFormat('dd MMMM y', 'fr_FR').format(dateTime);
                // DevLogger.log('id: ${booking['id']}');
                // DevLogger.log('emailStaff: ${(booking['user'] ?? booking['user_offline'])['email']}');
                // DevLogger.log('folderNumber: ${(staffService ?? booking['service'])['name']}');
                // DevLogger.log('nameStaff: ${booking['staff']['name']}');
                // DevLogger.log('startAt: ${booking['start_at'].toString().substring(0, 16)}');
                // DevLogger.log('phoneNumberStaff: ${(booking['user'] ?? booking['user_offline'])['name']}');
                // DevLogger.log('img: $apiurl/storage/');
                // DevLogger.log('address: ${booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client"}');
                // DevLogger.log('name: ${(staffSalon ?? booking['service']['salon'])['name']}');
                // DevLogger.log('bookingStatus: ${booking['booking_status']}');
                // DevLogger.log('date: $formattedDate');
                // DevLogger.log('description: ${booking['description']}');
                // DevLogger.log('price: 0');
                // DevLogger.log('reservationNumber: ${(booking['user'] ?? booking['user_offline'])['phone_number']}');
                // DevLogger.log('paymentStatus: ${booking['payment_status']}');
                return Reservation(
                  id: booking['id'].toString(),
                  folderNum: booking['folder_number'].toString(),
                  price: booking['price']?.toString() ?? '0',
                  serviceId:
                      (staffService ?? booking['service'])['id'].toString(),
                  staffId: booking['staff_id'].toString(),
                  emailStaff:
                      (booking['user'] ?? booking['user_offline'])['email']
                          .toString(),
                  folder_number:
                      (staffService ?? booking['service'])['name'].toString(),
                  nameStaff: booking['staff']['name'].toString(),
                  start_at: booking['start_at'].toString().substring(0, 16),
                  phone_numberStaff:
                      (booking['user'] ?? booking['user_offline'])['name']
                          .toString(),
                  img: "$apiurl/storage/",
                  adress: booking['at_address'].toString() == 'salon'
                      ? "Réservation au salon"
                      : "Réservation au client",
                  name: (staffSalon ?? booking['service']['salon'])['name']
                      .toString(),
                  bookingStatus: booking['booking_status'].toString(),
                  date: formattedDate,
                  description: booking['description'].toString(),
                  reservationNumber: (booking['user'] ??
                          booking['user_offline'])['phone_number']
                      .toString(),
                  payment_status: booking['payment_status'].toString(),
                  created_at: booking['created_at'],
                  starts_at: booking['start_at'],
                  ends_at: booking['ends_at'],
                );
              }).toList();
              latestPlaces = latestPlaces.reversed.toList();
              latestPlaces = latestPlaces
                  .where((res) =>
                      res.nameStaff.toLowerCase() ==
                      Prefs.getUserName().toLowerCase())
                  .toList();
              if (placeses_filtred.isNotEmpty) {
                for (var p in latestPlaces) {
                  if (placeses_filtred.map((e) => e.id).contains(p.id) ==
                      false) {
                    placeses_filtred.add(p);
                  }
                }
              } else {
                placeses_filtred = latestPlaces;
              }
              placeses = latestPlaces;
              DevLogger.log(
                  'Latest bookings count: ${placeses_filtred.length}');
            } else {
              DevLogger.log('Error: ${response.statusCode}');
            }
          }
        }
      } else if (theResponse != null) {
        if (theResponse.statusCode == 200 || theResponse.statusCode == 201) {
          final Map<String, dynamic> data = json.decode(theResponse.body);

          DevLogger.log("Data: ${data}");
          if (data['booking'] != null) {
            List<dynamic> salons = data['booking'];

            // DevLogger.log(salons.toString());
            List<Reservation> latestPlaces = salons.map((booking) {
              String dateString = booking['created_at'];
              DateTime dateTime = DateTime.parse(dateString);
              String formattedDate =
                  DateFormat('dd MMMM y', 'fr_FR').format(dateTime);
              // DevLogger.log('id: ${booking['id']}');
              // DevLogger.log('emailStaff: ${(booking['user'] ?? booking['user_offline'])['email']}');
              // DevLogger.log('folderNumber: ${(staffService ?? booking['service'])['name']}');
              // DevLogger.log('nameStaff: ${booking['staff']['name']}');
              // DevLogger.log('startAt: ${booking['start_at'].toString().substring(0, 16)}');
              // DevLogger.log('phoneNumberStaff: ${(booking['user'] ?? booking['user_offline'])['name']}');
              // DevLogger.log('img: $apiurl/storage/');
              // DevLogger.log('address: ${booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client"}');
              // DevLogger.log('name: ${(staffSalon ?? booking['service']['salon'])['name']}');
              // DevLogger.log('bookingStatus: ${booking['booking_status']}');
              // DevLogger.log('date: $formattedDate');
              // DevLogger.log('description: ${booking['description']}');
              // DevLogger.log('price: 0');
              // DevLogger.log('reservationNumber: ${(booking['user'] ?? booking['user_offline'])['phone_number']}');
              // DevLogger.log('paymentStatus: ${booking['payment_status']}');
              return Reservation(
                id: booking['id'].toString(),
                price: booking['price']?.toString() ?? '0',
                folderNum: booking['folder_number'].toString(),
                serviceId:
                    (staffService ?? booking['service'])['id'].toString(),
                staffId: booking['staff_id'].toString(),
                emailStaff:
                    (booking['user'] ?? booking['user_offline'])['email']
                        .toString(),
                folder_number:
                    (staffService ?? booking['service'])['name'].toString(),
                nameStaff: booking['staff']['name'].toString(),
                start_at: booking['start_at'].toString().substring(0, 16),
                phone_numberStaff:
                    (booking['user'] ?? booking['user_offline'])['name']
                        .toString(),
                img: "$apiurl/storage/",
                adress: booking['at_address'].toString() == 'salon'
                    ? "Réservation au salon"
                    : "Réservation au client",
                name: (staffSalon ?? booking['service']['salon'])['name']
                    .toString(),
                bookingStatus: booking['booking_status'].toString(),
                date: formattedDate,
                description: booking['description'].toString(),
                reservationNumber:
                    (booking['user'] ?? booking['user_offline'])['phone_number']
                        .toString(),
                payment_status: booking['payment_status'].toString(),
                created_at: booking['created_at'],
                starts_at: booking['start_at'],
                ends_at: booking['ends_at'],
              );
            }).toList();
            latestPlaces = latestPlaces.reversed.toList();
            placeses_filtred = latestPlaces;
            placeses = latestPlaces;
            DevLogger.log('Latest bookings count: ${placeses_filtred.length}');
          } else {
            DevLogger.log('Error: ${theResponse.statusCode}');
          }
        }
      }
    } catch (error) {
      DevLogger.log(
          '=============================================================================================================');
      DevLogger.log('Error: $error');
      DevLogger.log(
          '=============================================================================================================');
    }

    DevLogger.log(
        'Final Data (${placeses_filtred.length}): ${placeses_filtred}');
    if (placeses_filtred.isNotEmpty) {
      reservations = placeses_filtred;
    }
    loading = false;
  }

  List<Reservation> get reservations => _reservations;
  set reservations(List<Reservation> val) {
    _reservations = val.toList()
      ..sort(
        (prevDate, date) => DateTime.parse(prevDate.starts_at!)
                .isAfter(DateTime.parse(date.starts_at!))
            ? -1
            : 1,
      );

    notifyListeners();
  }

  void addReservation(Reservation reservation) {
    _reservations.add(reservation);
    notifyListeners();
  }

  void removeReservation(Reservation reservation) {
    _reservations.remove(reservation);
    notifyListeners();
  }

  Future<bool> ChangeReservationStatus(String status, String id) async {
    List<String> serverStatuses = [
      'tous',
      'reçu',
      'accepté',
      'traité',
      'annulé'
    ];
    status = serverStatuses[statuses.indexOf(status)];
    String? authToken = "Bearer " + Prefs.getAuthToken().toString();
    Map<String, String> headers = {
      'Authorization': authToken,
    };
    print(id);
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/changeBookingstatus'),
        headers: headers,
        body: {"status": status, "booking_id": id},
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("POST request successful");
        print("Response: ${json.decode(response.body)['message']}");
        reservations = reservations
            .map((res) =>
                res.id == id ? res.copyWith(bookingStatus: status) : res)
            .toList();
        return true;
        // ElegantNotification.success(
        //   animationDuration: const Duration(milliseconds: 600),
        //   width: 360,
        //   position: Alignment.bottomCenter,
        //   animation: AnimationType.fromBottom,
        //   title: const Text('Success'),
        //   description: const Text('Status bien changer'),
        //   onDismiss: () {},
        // ).show(context);

        // _fetchAndStoreBookingDetails();
      } else {
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
        return false;
        // ElegantNotification.error(
        //   animationDuration: const Duration(milliseconds: 600),
        //   width: 360,
        //   position: Alignment.bottomCenter,
        //   animation: AnimationType.fromBottom,
        //   title: const Text('Error'),
        //   description: Text(response.body),
        //   onDismiss: () {},
        // ).show(context);
      }
    } catch (error) {
      print('Error: $error');
      return false;
      // ElegantNotification.error(
      //   animationDuration: const Duration(milliseconds: 600),
      //   width: 360,
      //   position: Alignment.bottomCenter,
      //   animation: AnimationType.fromBottom,
      //   title: const Text('Error'),
      //   description: Text(error.toString()),
      //   onDismiss: () {},
      // ).show(context);
    }
  }
}
