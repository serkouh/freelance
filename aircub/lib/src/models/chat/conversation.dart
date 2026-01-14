import 'dart:convert';

import 'message.dart';

class MyConversation {
  int id;
  int user1Id;
  int user2Id;
  List<Message> messages;
  Message? lastMessage;
  int unseenMessagesCount;
  ConvUser meUser;
  ConvUser otherUser;
  String otherUserProfileImage;

  MyConversation({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    this.messages = const [],
    this.lastMessage,
    this.unseenMessagesCount = 0,
    required this.otherUser,
    required this.meUser,
    required this.otherUserProfileImage,
  });

  factory MyConversation.fromJson(Map<String, dynamic> json, String authUserID) {
    MyConversation conv = MyConversation(
        id: json['id'],
        user1Id: json['user1_id'],
        user2Id: json['user2_id'],
        messages: (json['messages'] as List).map((message) => Message.fromJson(message)).toList(),
        meUser: authUserID == json['user1_id'].toString() ? ConvUser.fromJson(json['user1']) : ConvUser.fromJson(json['user2']),
        otherUser: authUserID == json['user1_id'].toString() ? ConvUser.fromJson(json['user2']) : ConvUser.fromJson(json['user1']),
        otherUserProfileImage: authUserID == json['user1_id'].toString()
            ? json['user_media_2'] != null && json['user_media_2'].isNotEmpty
                ? json['user_media_2'][0]['original_url']
                : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png"
            : json['user_media_1'] != null && json['user_media_1'].isNotEmpty
                ? json['user_media_1'][0]['original_url']
                : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png");
    if (conv.messages.isNotEmpty) {
      conv.lastMessage = conv.messages[0];
      conv.unseenMessagesCount = conv.messages.where((m) => m.senderId.toString() != authUserID && m.seen == 0).length;
    }
    return conv;
  }
}

class ConvUser {
  int id;
  String firstname;
  String lastname;

  ConvUser({
    required this.id,
    required this.firstname,
    required this.lastname,
  });

  factory ConvUser.fromJson(Map<String, dynamic> json) {
    return ConvUser(
      id: json['id'],
      firstname: json['firstname'],
      lastname: json['lastname'],
    );
  }
}
