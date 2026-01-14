import 'dart:async';
import 'dart:convert';

import 'package:aircub/screens/chat_details.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/transition/messages.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'dart:math';

class ChatListPage extends StatefulWidget {
  @override
  _ChatListPageState createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  late Timer _timer;

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchConversations();
    _timer = Timer.periodic(Duration(seconds: 5), (Timer timer) {
      fetchConversations();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  List<ChatListItem> chatList = [];

  Future<void> fetchConversations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String id = prefs.getString('id').toString();

    final response = await http.get(
      Uri.parse('https://app.aircub.ma/api/conversations'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print(response.body);
    if (response.statusCode == 200 ||
        response.statusCode == 200 ||
        response.statusCode == 201) {
      final List<dynamic> conversations =
          jsonDecode(response.body)['conversations'];
      setState(() {
        chatList = conversations
            .map((json) => ChatListItem.fromJson(json, id))
            .toList();
      });
    } else {
      throw Exception('Failed to load conversations');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CustomDrawer(currentPage: 5),
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
            translate('Votre discussion', messagee_Arabic, messagee_English)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 15,
          ),
          chatList.isNotEmpty
              ? Expanded(
                  child: ListView.builder(
                    itemCount: chatList.length,
                    itemBuilder: (context, index) {
                      return _buildChatTile(context, chatList[index]);
                    },
                  ),
                )
              : Center(
                  child: Container(
                    margin: EdgeInsets.all(20),
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_outlined,
                          size: 48,
                          color: Color(0xFF005187).withOpacity(0.8),
                        ),
                        SizedBox(height: 16),
                        Text(
                          translate("Vous n'avez aucune notification",
                              AllArabic, AllEnglish),
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFF005187),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
          // Add other widgets if needed below the ListView
        ],
      ),
    );
  }

  Widget _buildChatTile(BuildContext context, ChatListItem chatItem) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(chatItem.friendImage), // Use NetworkImage
        radius: 25,
      ),
      title: Text(
        chatItem.friendName,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        chatItem.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(chatItem.lastMessageTime),
      onTap: () {
        print(chatItem.id.toString() + " aaaaaaaaaaaaa");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(
              id: chatItem.user2Id.toString(),
              sender: chatItem.friendName.toString(),
            ),
          ),
        );
      },
    );
  }
}

class ChatListItem {
  final int id;
  final int user1Id;
  final int user2Id;
  final String createdAt;
  final String updatedAt;
  final String friendName;
  final String friendImage;
  final String lastMessage;
  final String lastMessageTime;
  final List<Message> messages;

  ChatListItem({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.createdAt,
    required this.updatedAt,
    required this.friendName,
    required this.friendImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.messages,
  });
  factory ChatListItem.fromJson(Map<String, dynamic> json, String id) {
    print(json);
    List<Message> messages = (json['messages'] as List<dynamic>)
        .map((message) => Message.fromJson(message))
        .toList();
    List<dynamic> mediaList = id != json['user1_id'].toString()
        ? json['user1']['media'] as List<dynamic>
        : json['user2']['media'] as List<dynamic>;
    String avatarUrl =
        mediaList.isNotEmpty ? (mediaList[0]['original_url'] as String) : "";
    int user1 =
        id == json['user1_id'].toString() ? json['user1_id'] : json['user2_id'];
    int user2 =
        id != json['user2_id'].toString() ? json['user2_id'] : json['user1_id'];
    String name = id == json['user1_id'].toString()
        ? '${json['user2']['firstname']} ${json['user2']['lastname']}'
        : '${json['user1']['firstname']} ${json['user1']['lastname']}';
    return ChatListItem(
      id: json['id'],
      user1Id: user1,
      user2Id: user2,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      friendName: name,
      friendImage: avatarUrl.length > 10
          ? avatarUrl
          : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
      lastMessage: messages.isNotEmpty ? messages.last.content : '',
      lastMessageTime:
          messages.isNotEmpty ? messages.last.createdAt.substring(11, 16) : '',
      messages: (json['messages'] as List<dynamic>)
          .map((message) => Message.fromJson(message))
          .toList(),
    );
  }
}

class Message {
  final int id;
  final int conversationId;
  final int senderId;
  final int receiverId;
  final String content;
  final String createdAt;
  final String updatedAt;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    print(json);
    return Message(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      content: json['content'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
