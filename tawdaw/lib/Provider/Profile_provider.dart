// ignore_for_file: file_names

import 'dart:convert';
import 'package:http/http.dart';

import '../Constants/constants.dart';
import '../models/connected_user.dart';

class ProfileApiProvider {
  final client = Client();

  ProfileApiProvider();

  Future<int> editProfile(Object body) async {
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer '
    };
    var request = Uri.https(Constants.baseUrlFinal,
        Constants.profiles + "/" );
    final response =
        await client.patch(request, headers: header, body: jsonEncode(body));
    return response.statusCode;
  }

  // Future<Response> resetPassword(String oldPassword, String password) async {
  //   Map<String, String> header = {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer ${ConnectedUser().connectedUser.token}'
  //   };
  //   final body = jsonEncode({
  //     "oldPassword": oldPassword,
  //     "password": password,
  //     "confirm": password,
  //   });
  //   var request =
  //       Uri.https(Constants.baseUrlFinal, Constants.resetPasswordUser);
  //   final response = await client.put(request, headers: header, body: body);
  //   print(response.body);
  //   return response;
  // }
}
