import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:dio/dio.dart';

class GoogleSignInHandler {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
      /*scopes: [
     'email',
    'https://www.googleapis.com/auth/contacts.readonly',
  ]*/
      );

  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleSignInAccount =
          await _googleSignIn.signIn();
      print(googleSignInAccount!.id);
      showToast('Sign in successful');

      return googleSignInAccount;
    } catch (error) {
      showToast('Sign in failed $error');

      print('Costum Google Sign-In Error: $error');
      return null;
    }
  }

  Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
  }

  Future<void> callGoogleAPI() async {
    try {
      final GoogleSignInAccount? googleUser = _googleSignIn.currentUser;
      final GoogleSignInAuthentication googleAuth =
          await googleUser!.authentication;
      final accessToken = googleAuth.accessToken;

      final response = await http.get(
          Uri.parse('https://www.googleapis.com/userinfo/v2/me'),
          headers: {
            'Authorization': 'Bearer $accessToken',
          });
      print(response.body);
    } catch (error) {
      print('Google API Call Error: $error');
    }
  }

  Future<Map<String, String>> LoginwithGoogle() async {
    GoogleSignInAccount? userAccount = await signInWithGoogle();
    signOutGoogle();
    if (userAccount != null) {
      String googleId2 = userAccount.id;
      String email = userAccount.email;
      String name = userAccount.displayName ?? '';
      try {
        Dio dio = Dio();
        final response = await dio.post(
          '$apiurl/loginWithGoogle',
          data: {
            'google_id': googleId2,
            'name': name,
            'email': email,
            'role': 'Chauffeur',
          },
        );

        final responseData = response.data;
        final List<dynamic>? mediaList = responseData['data']['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }
        print(imageUrl);
        if (responseData['data']['user']['enabled'] == 0) {
          return {'error': 'Erreur, veuillez utiliser un autre compte.'};
        }
        String? token = responseData['token'];
        String ID = responseData['data']['user']['id'].toString();
        String phone = responseData['data']['user']['phone_number'] ?? '';
        String? Validated = responseData['data']['user']['valide'].toString();
        String? role = responseData['data']['user']['role'].toString();
        String? apitoken = responseData['data']['user']['api_token'].toString();
        String solde = responseData['data']['user']['account']['solde'] ?? '0';
        String enabaled = "";
        String city = responseData['data']['user']['city_id'].toString();

        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        prefs.setString('googleId2', googleId2);
        print('Google ID stored: $googleId2');
        prefs.setString('profile2', imageUrl);

        prefs.setString('name2', name);
        print('Name stored: $name');

        prefs.setString('email2', email);
        print('Email stored: $email');
        prefs.setString('city2', city.toString());
        prefs.setString('apitoken2', apitoken);

        prefs.setString('phone2', phone);
        print('Phone stored: $phone');

        prefs.setString('token2', token ?? '');
        print('Token stored: ${token ?? "Token not available"}');

        prefs.setString('user_id2', ID);
        print('User ID stored: $ID');
        prefs.setString('valide2', Validated);

        if (responseData['data'] != null &&
            responseData['data']['user'] != null &&
            responseData['data']['user']['vehicule_enabled'] != null &&
            responseData['data']['user']['vehicule_enabled']['category_id'] !=
                null) {
          String categoryId = responseData['data']['user']['vehicule_enabled']
                  ['category_id']
              .toString();

          if (responseData['data']['user']['vehicule_enabled']['valid']
                  .toString() ==
              "1") {
            enabaled = responseData['data']['user']['vehicule_enabled']['id']
                .toString();
          }
          await prefs.setString('default_car_cat', categoryId);
          print('Category ID saved successfully: $categoryId');
        } else {
          await prefs.setString('default_car_cat', "-1");
        }
        prefs.setString('solde2', solde);
        prefs.setString('default_car', enabaled);

        return {
          'role': role,
          'step_ducs_next':
              responseData['data']['user']['step_ducs_next'].toString(),
          'name': name,
          'email': email,
          'phone': phone,
          'token': token ?? '',
          'city': city.toString(),
          'step_vehicule_next':
              responseData['data']['user']['step_vehicule_next'].toString(),
        };
      } catch (error) {
        print('Error: $error');
        return {'error': error.toString()};
      }
    }
    return {'error': 'user accout is acctually empthy'};
  }

  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  singout() {
    _googleSignIn.signOut();
  }

  Future<bool> updateradiation(int radiant) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? token = prefs.getString('token2');
    Location location = Location();
    LocationData locationDa = await location.getLocation();

    Map<String, String> locationData = {
      "lat": locationDa.latitude.toString(),
      "long": locationDa.longitude.toString(),
    };
    String locationJson = json.encode(locationData);
    print(locationJson);
    final Map<String, dynamic> data = {
      "user_id": userId,
      'radiation': radiant,
      'location': locationJson,
    };

    final response = await http.post(
      Uri.parse('$apiurl/auth/editProfil'),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print("***********************************************");
    print(data);
    print(response.statusCode);
    print(response.body);
    if (response.statusCode != 200) {
      return false;
    } else {
      prefs.setString('radiation', radiant.toString());
      return true;
    }
  }
}

/*  "google_id": "100260939625337663722",
          "name": "Abderrahmane Serkouh",
        "email": "chessserkouh@gmail.com",
          "role": "Client"
     //    "google_id": "105607882334139946827",
    //      "email": "bderrahmane1999@gmail.com",
     //       "name": "Serkouh Abderrahmane",
     //   "role": "Chauffeur"
     */