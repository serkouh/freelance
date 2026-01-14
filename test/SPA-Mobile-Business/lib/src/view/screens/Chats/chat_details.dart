import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/chat_room.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class ChatPage extends StatefulWidget {
  // final String idsalon;
  final ChatRoom chatRoom;
  // final String name;

  ChatPage({required this.chatRoom}) : super();
  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  List<Map<String, dynamic>> chatMessages = [];
  late SharedPreferences _prefs;
  bool loading = true;
  bool isError = false;
  String selectedLanguage = '';

  late Timer refreshChatTimer;

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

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
    _fetchAllChats();
    refreshChatTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!loading) {
        _fetchAllChats();
      }
    });
  }

  @override
  void dispose() {
    refreshChatTimer.cancel();
    messageController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllChats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
    print(localId);
    // print(widget.idsalon);
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/getChatParSpaOwnerId'),
        body: {
          "spaOwner": localId.toString(),
          "client_id": widget.chatRoom.fromUser.toString(),
          // "spaOwner": localId.toString(),
        },
      );

      // DevLogger.log(response.statusCode);
      // DevLogger.log({
      //   "client_id": widget.chatRoom.fromUser.toString(),
      //   "spaOwner": localId.toString(),
      // });
      // DevLogger.log(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          List<Map<String, dynamic>> newChatMessages = data.map((chatData) {
            return {
              'id': chatData['id'],
              'text': chatData['message'],
              'type': MessageType
                  .text, // Assuming MessageType.text is defined in your code
              'sender': chatData['from_user'].toString() == localId.toString()
                  ? 'user'
                  : "other", // Assuming you want to show the received messages as 'other'
              'time': DateTime.parse(chatData['created_at'])
                  .toString()
                  .substring(5, 16),
              'showDetails': true,
            };
          }).toList();

          // Add the new chat messages to the existing list
          setState(() {
            for (var newChat in newChatMessages) {
              if (!chatMessages
                  .map((e) => e['id'])
                  .toList()
                  .contains(newChat['id'])) {
                chatMessages.add(newChat);
              }
            }
          });
        } else {
          throw 'Error: Invalid response structure';
        }
      } else {
        throw 'Error: ${response.statusCode}${response.body}';
      }
    } catch (error) {
      DevLogger.log('Error: $error');
      setState(() {
        isError = true;
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(('Discuter avec').tr(context) +
            ' ' +
            widget.chatRoom.userFrom!.name!),
      ),
      body: isError
          ? Center(
              child: Container(
                margin: EdgeInsets.all(20),
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: MainColor.withOpacity(0.8),
                    ),
                    SizedBox(height: 16),
                    Text(
                      ("Une erreur s'est produite lors du chargement des messages de ce canal.")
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
          : loading
              ? JumpingDots(
                  color: MainColor,
                  radius: 10,
                  numberOfDots: 3,
                  animationDuration: Duration(milliseconds: 200),
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _fetchAllChats,
                        child: ListView.builder(
                          itemCount: chatMessages.length,
                          reverse: true,
                          padding: EdgeInsets.only(bottom: 100),
                          itemBuilder: (context, index) {
                            final message =
                                chatMessages.reversed.toList()[index];
                            return message['type'] == MessageType.image
                                ? _buildImageBubble(message)
                                : _buildMessageBubble(message);
                          },
                        ),
                      ),
                    ),
                    _buildInputField(),
                  ],
                ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MainColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              // flex: 8,
              child: TextField(
                controller: messageController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: ('Tapez votre message...'.tr(context)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            SizedBox(width: 5),
            Column(
              children: [
                Expanded(
                  child: IconButton(
                    // style: ButtonStyle(
                    //   backgroundColor: MaterialStatePropertyAll(Colors.transparent),
                    // ),
                    icon: Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                    onPressed: !isMessageSending
                        ? () {
                            DevLogger.log('Jey');
                            HapticFeedback.mediumImpact();
                            _sendMessage(messageController.text.trim(),
                                MessageType.text, 'user');
                          }
                        : null,
                  ),
                ),
              ],
            ),
            // IconButton(
            //   icon: Icon(Icons.image),
            //   onPressed: () {
            //     _showImagePickerDialog();
            //   },
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['sender'] == 'user';
    bool showDetails = message['showDetails'];

    return GestureDetector(
      onTap: () {
        setState(() {
          message['showDetails'] = !showDetails;
        });
      },
      child: Column(
        children: [
          Align(
            alignment: isUser ? Alignment.topRight : Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.65,
              ),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isUser ? MainColor : Colors.grey[300],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.0),
                    topRight: Radius.circular(15.0),
                    bottomLeft:
                        isUser ? Radius.circular(15.0) : Radius.circular(0.0),
                    bottomRight:
                        !isUser ? Radius.circular(15.0) : Radius.circular(0.0),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    message['text'],
                    style:
                        TextStyle(color: isUser ? Colors.white : Colors.black),
                  ),
                ),
              ),
            ),
          ),
          if (showDetails)
            Align(
              alignment: isUser ? Alignment.topRight : Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16),
                child: Text(
                  '${message['time']}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? MainColor : Colors.black,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageBubble(Map<String, dynamic> message) {
    final isUser = message['sender'] == 'user';
    final imagePath = message['path'] as String;
    bool showDetails = message['showDetails'];

    return GestureDetector(
      onTap: () {
        setState(() {
          message['showDetails'] = !showDetails;
        });
      },
      child: Column(
        children: [
          Align(
            alignment: isUser ? Alignment.topRight : Alignment.topLeft,
            child: Container(
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(imagePath),
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          if (showDetails)
            Align(
                alignment: isUser ? Alignment.topRight : Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16),
                  child: Text(
                    '${message['time']}    ',
                    style: TextStyle(
                      fontSize: 10,
                      color: isUser ? MainColor : Colors.black,
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  bool isMessageSending = false;
  void _sendMessage(String text, MessageType type, String sender) async {
    try {
      final now = DateTime.now().toLocal();
      bool showDetails = true;

      if (type == MessageType.image) {
        // final imageFile = File(text);
        // final appDir = await getApplicationDocumentsDirectory();
        // final fileName = now.millisecondsSinceEpoch.toString() + '.jpg';
        // final savedImage = await imageFile.copy('${appDir.path}/$fileName');

        // setState(() {
        //   chatMessages.add({
        //     'path': savedImage.path,
        //     'type': type,
        //     'sender': sender,
        //     'time': now.toString().substring(5, 16),
        //     'showDetails': showDetails,
        //   });
        //   messageController.clear();
        // });
      } else {
        if (text.trim().isNotEmpty) {
          setState(() {
            isMessageSending = true;
          });
          bool send = await sendMessageToApi(text);
          if (send) {
            messageController.clear();
            _fetchAllChats();
            // setState(() {
            //   chatMessages.add({
            //     'text': text,
            //     'type': type,
            //     'sender': sender,
            //     'time': now.toString().substring(5, 16),
            //     'showDetails': showDetails,
            //   });
            //   messageController.clear();
            // });
          } else {
            DevLogger.log("Message not sent");
          }
        }
      }
    } catch (e) {
      DevLogger.log(e.toString());
    }
    setState(() {
      isMessageSending = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      _showImageConfirmationDialog(pickedFile.path);
    }
  }

  Future<void> _showImageConfirmationDialog(String imagePath) async {
    final confirmed = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Image.file(
            File(imagePath),
            fit: BoxFit.cover,
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey, // Background color
              ),
              child: Text(translate('Annuler', drawer_Arabic, drawer_English)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColor, // Background color
              ),
              child: Text(translate('Envoyer', drawer_Arabic, drawer_English)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      _sendMessage(imagePath, MessageType.image, 'user');
    }
  }

  Future<void> _showImagePickerDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(translate(
              "Choisissez une option", drawer_Arabic, drawer_English)),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColor, // Background color
              ),
              child: Text(translate('Galerie', drawer_Arabic, drawer_English)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColor, // Background color
              ),
              child: Text(translate('Caméra', drawer_Arabic, drawer_English)),
            ),
          ],
        );
      },
    );
  }

  Future<bool> sendMessageToApi(String message) async {
    DevLogger.log('sending message...');
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = Prefs.getUserId().toString();
    String url = '$apiurl/api/sendMessageFromSpaOwner';
    // print("salon " + widget.idsalon);
    // print("Client " + localId);
    final Map<String, dynamic> requestData = {
      "client_id": widget.chatRoom.fromUser.toString(),
      "spaOwner_id": localId,
      "message": message,
    };

    DevLogger.log(requestData.toString());

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('Failed to send message. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        return false;
      }
    } on SocketException catch (e) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text("Vérifiez votre Internet s'il vous plaît."),
        onDismiss: () {},
      ).show(context);
      return false;
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error sending message: $error');
      return false;
    }
  }
}

enum MessageType {
  text,
  image,
}
