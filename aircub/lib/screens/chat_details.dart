import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aircub/transition/messages.dart';
import 'package:aircub/utils/logger.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:translator/translator.dart';
import 'package:async/async.dart'; // Import AsyncMemoizer

class ChatPage extends StatefulWidget {
  final String id;
  final String sender;

  // Constructor to receive the ID
  ChatPage({
    required this.id,
    required this.sender,
  });

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  int killer = 0;
  final TextEditingController messageController = TextEditingController();
  List<Map<String, dynamic>> chatMessages = [];
  final AsyncMemoizer _memoizer = AsyncMemoizer();

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  late Timer _timer;

  @override
  void dispose() {
    _timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _timer = Timer.periodic(Duration(seconds: 5), (Timer timer) {
        fetchConversations();
      }); // Restart the timer when the app is resumed
    }
  }

  bool isLoadingChatHistory = true;

  Future<void> fetchConversations() async {
    try {
      print("redo the messages");
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      DevLogger.log('----------------------------');
      DevLogger.log(widget.id);
      DevLogger.log('----------------------------');
      final response = await http.get(
        Uri.parse('https://app.aircub.ma/api/fetchConversation/${widget.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );
      String? localId = prefs.getString('id');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        //  final Map<String, dynamic> conversationData = data['conversation'];
        final List<dynamic> messagesData = data['conversation']['messages'];
        // final Map<String, dynamic> receiverData = data['receiver'];

        List<Map<String, dynamic>> newChatMessages = [];

        //! check if the trhe
        if (chatMessages.isNotEmpty &&
            (chatMessages.length == messagesData.length)) {
          return;
        }

        messagesData.forEach((message) async {
          // final transText = await translateText(message['content']);
          newChatMessages.add({
            // 'text': transText, //message['content'],
            'text': message['content'],
            'type': MessageType.text,
            'sender':
                message['sender_id'].toString() == localId ? 'user' : 'other',
            'time': DateTime.parse(message['created_at'])
                .toString()
                .substring(5, 16),
            'created_at': message['created_at'].toString(),
            'showDetails': true,
          });
        });

        setState(() {
          chatMessages = newChatMessages;
        });
      } else {
        throw Exception('Failed to load conversation');
      }
    } catch (e) {}
    if (isLoadingChatHistory) {
      setState(() {
        isLoadingChatHistory = false;
      });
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
    WidgetsBinding.instance.addObserver(this);
  }

  // Future<String> translateText(query) async {
  //   try {
  //     final String apiUrl = "https://libretranslate.com/translate";
  //     final langCode = selectedLanguage.toLowerCase().substring(0, 2);
  //     final Map<String, dynamic> requestBody = {"q": query, "source": "auto", "target": langCode, "format": "text", "api_key": ""};

  //     DevLogger.log('trans: ${requestBody.toString()}');

  //     final response = await http.post(
  //       Uri.parse(apiUrl),
  //       body: json.encode(requestBody),
  //       headers: {"Content-Type": "application/json"},
  //     );

  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> data = json.decode(response.body);
  //       DevLogger.log(data);
  //       return data['translatedText'];
  //     } else {
  //       DevLogger.log('Failed to translate: ${response.statusCode}');
  //       DevLogger.log('Failed to translate: ${response.reasonPhrase}');
  //       DevLogger.log('Failed to translate: ${response.body}');

  //       return query;
  //     }
  //   } catch (e) {
  //     return query;
  //   }
  //   return query;
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title:
            Text(translate(widget.sender, messagee_Arabic, messagee_English)),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoadingChatHistory
                ? JumpingDots(
                    color: Color(0xFF005187),
                    radius: 10,
                    numberOfDots: 3,
                    animationDuration: Duration(milliseconds: 200),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    itemCount: chatMessages.length,
                    reverse: true,
                    addAutomaticKeepAlives: false,
                    itemBuilder: (context, index) {
                      final message =
                          chatMessages[(chatMessages.length - index) - 1];
                      return message['type'] == MessageType.image
                          ? _buildImageBubble(message)
                          : _buildMessageBubble(message);
                    },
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
      color: Colors.grey[200],
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: messageController,
              decoration: InputDecoration(
                hintText: translate('Tapez votre message...', messagee_Arabic,
                    messagee_English),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send),
            onPressed: () {
              if (messageController.text.trim().isNotEmpty) {
                _sendMessage(
                    messageController.text.trim(), MessageType.text, 'user');
              }
            },
          ),
          /*  IconButton(
            icon: Icon(Icons.image),
            onPressed: () {
              _showImagePickerDialog();
            },
          ),*/
        ],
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
          Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isUser ? Color(0xFF005187) : Colors.grey[300],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isUser ? 12.0 : 0.0),
                    bottomRight: Radius.circular(isUser ? 0.0 : 12.0),
                    topLeft: const Radius.circular(12.0),
                    topRight: const Radius.circular(12.0),
                  ),
                ),
                child: FutureBuilder(
                  future: () async {
                    try {
                      final translator = GoogleTranslator();
                      final _prefs = await SharedPreferences.getInstance();
                      final selectedLanguage =
                          _prefs.getString('selectedLanguage') ?? 'Frensh';
                      final langCode =
                          selectedLanguage.toLowerCase().substring(0, 2);
                      if (langCode == 'fr') {
                        return message['text'];
                      }
                      var translation = await translator.translate(
                          message['text'].toString().trim(),
                          to: langCode);

                      DevLogger.log(langCode, cause: 'message translation api');
                      DevLogger.log(translation,
                          cause: 'message translation api');
                      return translation;
                    } catch (e) {
                      DevLogger.log(e, cause: 'message translation api');
                      return message['text'];
                    }
                  }(),
                  builder: (BuildContext context, snap) {
                    final bool _hasData =
                        snap.hasData ? snap.data != null : false;
                    if (_hasData) {
                      final tranlatedText = snap.data!;
                      return Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          tranlatedText.toString(),
                          style: TextStyle(
                              color: isUser ? Colors.white : Colors.black),
                        ),
                      );
                    } else if (snap.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          message['text'] + " ERROR",
                          style: TextStyle(
                              color: isUser ? Colors.white : Colors.black),
                        ),
                      );
                    } else {
                      return Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: JumpingDots(
                          color: isUser ? Colors.white : Colors.black,
                          verticalOffset: -5,
                          radius: 5,
                          numberOfDots: 3,
                          animationDuration: const Duration(milliseconds: 200),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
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
                    color: isUser ? Color(0xFF005187) : Colors.black,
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
                      color: isUser ? Color(0xFF005187) : Colors.black,
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  bool messageSent = false;
  void _sendMessage(String text, MessageType type, String sender) async {
    final now = DateTime.now().toLocal();
    bool showDetails = true;

    if (type == MessageType.image) {
      final imageFile = File(text);
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = now.millisecondsSinceEpoch.toString() + '.jpg';
      final savedImage = await imageFile.copy('${appDir.path}/$fileName');

      setState(() {
        chatMessages.insert(0, {
          'path': savedImage.path,
          'type': type,
          'sender': sender,
          'time': now.toString().substring(5, 16),
          'showDetails': showDetails,
        });
        messageController.clear();
      });
    } else {
      if (!messageSent) {
        setState(() {
          messageSent = true;
        });
        bool send = await sendMessageToApi(text);
        if (send) {
          setState(() {
            // chatMessages.insert(0, {
            //   'text': text,
            //   'type': type,
            //   'sender': sender,
            //   'time': now.toString().substring(5, 16),
            //   'showDetails': showDetails,
            // });

            chatMessages.add({
              'text': text,
              'type': type,
              'sender': sender,
              'time': now.toString().substring(5, 16),
              'showDetails': showDetails,
            });

            messageController.clear();
          });
          AudioPlayer player = AudioPlayer();
          await player.setAsset("assets/mixkit-long-pop-2358.wav");
          player.play();
        } else {}
        setState(() {
          messageSent = false;
        });
      }
    }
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
              child:
                  Text(translate('Annuler', messagee_Arabic, messagee_English)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF005187), // Background color
              ),
              child:
                  Text(translate('Envoyer', messagee_Arabic, messagee_English)),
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
              "Choisissez une option", messagee_Arabic, messagee_English)),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF005187), // Background color
              ),
              child:
                  Text(translate('Galerie', messagee_Arabic, messagee_English)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF005187), // Background color
              ),
              child:
                  Text(translate('Caméra', messagee_Arabic, messagee_English)),
            ),
          ],
        );
      },
    );
  }

  Future<bool> sendMessageToApi(String message) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    String? localId = prefs.getString('id').toString();
    String url = 'https://app.aircub.ma/api/send-message/${widget.id}';
    print("sender " + widget.id);
    print("content " + message);
    final Map<String, dynamic> requestData = {"content": message};

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print(
            'Failed to send message. Status code ::::::: ${response.statusCode}');
        print('Response body::::::: ${response.body}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        return false;
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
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
