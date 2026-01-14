
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:mojanah/utils/constants/variables.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class GoogleSignInHandler {
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleSignInAccount =
          await _googleSignIn.signIn();
      print(googleSignInAccount!.id);
      showToast('Sign in successful');

      return googleSignInAccount;
    } catch (error) {
      showToast('Sign in failed');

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

  Future<String> LoginwithGoogle() async {
    GoogleSignInAccount? userAccount = await signInWithGoogle();
    if (userAccount != null) {
      String googleId = userAccount.id;
      String email = userAccount.email;
      String name = userAccount.displayName ??
          ''; // Use display name if available, otherwise, use an empty string
      Dio dio = Dio();
      try {
        final response = await dio.post('$apiurl/loginWithGoogle', data: {
          'google_id': googleId,
          'name': name,
          'email': email,
          'role': 'Client',
        });

        if (response.statusCode == 200 || response.statusCode == 201) {
          final responseData = response.data;
          final List<dynamic>? mediaList =
              responseData['data']['user']['media'];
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
          if (responseData['data']['user']['enabled'] == 0) {
            return 'Erreur, veuillez utiliser un autre compte.';
          }
          print(imageUrl);
          String? token = responseData['token'];
          String ID = responseData['data']['user']['id'].toString();
          String phone = responseData['data']['user']['phone_number'] ?? '';
          String? Validated = responseData['data']['user']['valide'].toString();
          int? city = responseData['data']['user']['city_id'];

          String solde =
              responseData['data']['user']['account']['solde'] ?? '0';

          if (responseData['data']['user']['role'] == "Chauffeur") {
            return 'Chauffeur';
          }
          final prefs = await SharedPreferences.getInstance();
          prefs.setString('googleId', googleId);
          print('Google ID stored: $googleId');

          prefs.setString('name', name);
          print('Name stored: $name');

          prefs.setString('email', email);
          print('Email stored: $email');

          prefs.setString('phone', phone);
          print('Phone stored: $phone');

          prefs.setString('token', token ?? '');
          print('Token stored: ${token ?? "Token not available"}');
          prefs.setString('profile', imageUrl);

          prefs.setString('user_id', ID);
          print('User ID stored: $ID');
          prefs.setString('valide', Validated);
          prefs.setString('solde', solde);
          prefs.setString('city', city?.toString() ?? '');

          if (phone.length < 7) {
            return '0';
          }
          return '';
        } else {
          return response.data;
        }
      } catch (error) {
        return '$error';
      }
    }
    return 'unfound user';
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
}
/*
105607882334139946827
bderrahmane1999@gmail.com
Serkouh Abderrahmane
*/