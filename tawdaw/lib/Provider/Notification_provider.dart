// ignore_for_file: file_names

import 'dart:convert';
import 'package:http/http.dart';

import '../Constants/constants.dart';
import '../models/notification_model.dart';


class NotificationApiProvider {
  final client = Client();

  NotificationApiProvider();

  // Future<List<NotificationModel>> getNotificationList() async {
  //   Map<String, String> header = {
  //     'Content-Type': 'application/json',
  //     //'Authorization':'Bearer ${ConnectedUser().connectedUser.token}'
  //   };
  //   var request = Uri.https(Constants.baseUrl, Constants.notifivationList);
  //   final response = await client.get(request,headers: header );
  //   if (response.statusCode == 200) {
  //     Map<String,dynamic> map = json.decode(utf8.decode(response.bodyBytes));
  //     List<NotificationModel> list = [];
  //     map["items"].forEach((element) {
  //       list.add(NotificationModel.fromJson(element));
  //     });
  //     return list;
  //   } else {
  //     throw Exception('Failed to fetch suggestion');
  //   }
  // }

}