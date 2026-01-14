import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/chat_room.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Chats/chat_details.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';

import 'package:spabuisiness/src/view/screens/Logins/login_view.dart';
import 'package:spabuisiness/src/view/screens/Logins/signUp_view.dart';

import '../../../../../translation/drawer_tr.dart';
import '../Logins/drawer.dart';

class ChatListPage extends StatefulWidget {
  @override
  _ChatListPageState createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<ChatRoom> chatListOrigine = [];

  bool loading = true;

  Future<void> _fetchAllChats() async {
    Map<String, String> headers = {
      'Authorization': "Bearer " + Prefs.getAuthToken(),

      // 'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    String? localId = Prefs.getUserId();
    DevLogger.log("id is " + localId);
    DevLogger.log("type is " + localId.runtimeType.toString());
    DevLogger.log("id is2 " + localId);
    DevLogger.log("type is2 " + int.parse(localId).runtimeType.toString());
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/getRomsFromSpaownerId'),
        headers: headers,
        body: {
          "spaOwner_id": localId.toString(),
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        DevLogger.log(data);
        if (data.isNotEmpty) {
          List<ChatRoom> chatListItems = data.map((chatData) {
            return ChatRoom.fromJson(chatData);
          }).toList();

          // Now, chatListItems contains a list of ChatListItem objects
          // Do whatever you need to do with the list, such as storing it in state or using it further.

          // Example: Assuming chatListItems is a state variable
          setState(() {
            // Assuming you have a List<ChatListItem> chatListItems in your state
            chatListOrigine = chatListItems;
            loading = false;
          });
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
        DevLogger.log(response.body);
      }
    } catch (error) {
      print('Error: $error');
    }
    setState(() {
      loading = false;
    });
    // for (int i = 0; i < chatListOrigine.length; i++) {
    //   // Call the second API to get the last message for each chat
    //   final secondApiResponse = await http.post(
    //     Uri.parse('$apiurl/api/getChatParSpaOwnerId'),
    //     body: {"client_id": localId, "spaOwner": chatListOrigine[i].id_salon},
    //   );
    //   if (secondApiResponse.statusCode == 200 || secondApiResponse.statusCode == 201) {
    //     final List<dynamic> secondApiData = json.decode(secondApiResponse.body);
    //     final DateTime updatedAt = DateTime.parse(secondApiData[0]['updated_at']);
    //     final String formattedTime = _formatLastMessageTime(updatedAt);
    //     if (secondApiData.isNotEmpty) {
    //       // Update the last message for the current chat item
    //       chatListOrigine[i].lastMessage = secondApiData[0]['message'].toString();
    //       chatListOrigine[i].lastMessageTime = formattedTime;
    //     }
    //   }
    // }
    // for (int i = 0; i < chatListOrigine.length; i++) {
    //   final salonApiResponse = await http.post(
    //     Uri.parse('$apiurl/api/getSalonByUserId'),
    //     body: {"user_id": chatListOrigine[i].id_salon, "role": "spaOwner"},
    //   );

    //   if (salonApiResponse.statusCode == 200) {
    //     final Map<String, dynamic> salonData = json.decode(salonApiResponse.body);
    //     if (salonData['status'] == true && salonData['salons'] != null) {
    //       List<dynamic> salons = salonData['salons'];

    //       // Assuming the structure of the salon data, update the chatListItems
    //       // with the name and image information
    //       if (salons.isNotEmpty) {
    //         chatListOrigine[i].salonName = salons[0]['name'].toString();
    //         chatListOrigine[i].friendName = salons[0]['name'].toString();
    //         chatListOrigine[i].friendImage = "$apiurl/storage/" + salons[0]['logo'].toString();
    //       }
    //     }
    //   }
    // }

    setState(() {
      chatListOrigine = chatListOrigine;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    _fetchAllChats();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => dashboard()),
        );
        return Future.value(false);
      },
      child: Scaffold(
        drawer: CustomDrawer(currentPage: 5),
        appBar: AppBar(
          title: Text(('Votre discussion').tr(context)),
        ),
        body: loading
            ? JumpingDots(
                color: MainColor,
                radius: 10,
                numberOfDots: 3,
                animationDuration: Duration(milliseconds: 200),
              )
            : chatListOrigine.isEmpty
                ? Center(
                    child: Container(
                      margin: EdgeInsets.all(20),
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_outlined,
                            size: 48,
                            color: MainColor.withOpacity(0.8),
                          ),
                          SizedBox(height: 16),
                          Text(
                            ("Vous n'avez aucune discussion disponible")
                                .tr(context),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: MainColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: chatListOrigine.length + 1,
                    padding: EdgeInsets.only(top: 30.0),
                    itemBuilder: (context, index) {
                      if (index == 0)
                        return Padding(
                          padding:
                              const EdgeInsets.fromLTRB(16.0, 0, 16.0, 20.0),
                          child: Row(
                            children: [
                              Text(
                                "${"Vous avez".tr(context)} ${chatListOrigine.length} ${"Discussions".tr(context).toLowerCase()}",
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium!
                                    .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: MainColor,
                                    ),
                              ),
                            ],
                          ),
                        );
                      return _buildChatTile(
                        context,
                        chatListOrigine[index - 1],
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildChatTile(BuildContext context, ChatRoom chatItem) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        tileColor: Color(0xFFF5F5F5),
        leading: CircleAvatar(
          // backgroundImage: NetworkImage(chatItem.friendImage), // Use NetworkImage
          child: Icon(Icons.chat_rounded),
          radius: 25,
        ),
        title: Text(
          chatItem.userFrom?.name ?? '',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Icon(
              Icons.person,
              size: 17,
            ),
            SizedBox(width: 2.0),
            Text(
              (chatItem.isAdmin == true ? "Admin" : "Client").tr(context),
              style: TextStyle(
                fontSize: 14.0,
              ),
            ),
          ],
        ),
        trailing: Transform.rotate(
          angle: math.pi,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: MainColor,
          ),
        ),
        onTap: () async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          String? localId = prefs.getString('id');
          if (localId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatPage(chatRoom: chatItem),
              ),
            );
          } else {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  elevation: 10.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                    side: BorderSide(
                      color: MainColor, // Add border color here
                    ),
                  ),
                  title: Text(
                    "Vous n'êtes pas connecté!".tr(context),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: MainColor),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginView(comes: true),
                                ),
                              );
                            },
                            icon: Icon(Icons.login), // Add the login icon
                            label: Text("Connexion".tr(context)),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpView(comes: true),
                                ),
                              );
                            },
                            icon:
                                Icon(Icons.person_add), // Add the sign-up icon
                            label: Text("S'inscrire".tr(context)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

class ChatListItem {
  String salonName;
  String friendName;
  String friendImage;
  String lastMessage;
  String lastMessageTime;
  final String id_salon;
  final List<Message> messages;

  ChatListItem({
    required this.salonName,
    required this.friendName,
    required this.friendImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.id_salon,
    required this.messages,
  });
  factory ChatListItem.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final DateTime updatedAt = DateTime.parse(user['updated_at']);
    final String formattedTime = _formatLastMessageTime(updatedAt);
    print(user['id'].toString());
    List<dynamic> mediaList = user['media'] as List<dynamic>;

    return ChatListItem(
      id_salon: user['id'].toString(),
      salonName: '',
      friendName: '',
      friendImage: '',
      lastMessage: '',
      lastMessageTime: formattedTime,

      messages: [], // You need to parse messages here if available
    );
  }
}

String _formatLastMessageTime(DateTime updatedAt) {
  final now = DateTime.now();
  final difference = now.difference(updatedAt);

  if (difference.inDays > 0) {
    return 'il y a ${difference.inDays} j';
  } else if (difference.inHours > 0) {
    return 'il y a ${difference.inHours} h';
  } else if (difference.inMinutes > 0) {
    return 'il y a ${difference.inMinutes} min';
  } else {
    return 'il y a quelques secondes';
  }
}

class Message {
  final String text;
  final String sender;

  Message({required this.text, required this.sender});
}
