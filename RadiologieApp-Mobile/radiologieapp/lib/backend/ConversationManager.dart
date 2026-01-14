import 'package:http/http.dart' as http;
import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/allchat.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'dart:convert';

import 'package:radiologieapp/backend/messages.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConversationManager {
  Future<Conversation?> fetchAndStoreConversation(String conversationId) async {
    final String apiUrls =
        '$apiurl/Conversation/fetchConversation/$conversationId';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    try {
      // Make the GET request
      http.Response response = await http.get(
        Uri.parse(apiUrls),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type':
              'application/json', // Adjust content type if necessary
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        GeneralController().printKeyValuePairs(response.body);
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        Conversation conversation =
            Conversation.fromJson(jsonResponse['conversation']);

        // Store or process the conversation object as needed
        // For example, you can save it to state or display it in UI
        print('Conversation ID: ${conversation.id}');
        print('Created At: ${conversation.createdAt}');
        print('Messages Count: ${conversation.messages.length}');
        return conversation;
      } else {
        // Handle errors or non-200 status codes
        print(
            'Failed to fetch conversation. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // Handle exceptions
      print('Exception during API call: $e');
    }
    return null;
  }

  Future<List<Chat>?> fetchallconversation() async {
    final String apiUrls = '$apiurl/Conversation/GetAllConversations';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    try {
      // Make the GET request
      http.Response response = await http.get(
        Uri.parse(apiUrls),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        GeneralController().printKeyValuePairs(response.body);
        List<dynamic> jsonResponse =
            json.decode(response.body)['conversations'];
        List<Chat> allchat =
            jsonResponse.map((job) => Chat.fromJson(job)).toList();

        print('Conversationtion fetched  ${allchat.length}');

        return allchat;
      } else {
        // Handle errors or non-200 status codes
        print(
            'Failed to fetch conversation. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // Handle exceptions
      print('Exception during API call: $e');
    }
    return null;
  }

  Future<String> SendMessage({
    required String iduser,
    required String message,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';
    try {
      final body = jsonEncode({"content": message});
      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });
      final response = await http.post(
        Uri.parse("$apiurl/Conversation/Messaging/$iduser"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type':
              'application/json', // Adjust content type if necessary
        },
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);

      if (jsonDecode(response.body.toString())['status'].toString() == "true") {
        // localdata().storeDataInSharedPreferences(response.body.toString());

        return "ok";
      } else {
        return jsonDecode(response.body.toString())['Message'];
      }
      return "ok";
    } catch (e) {
      print('Error: $e');
      return e.toString();
    }
  }
}
