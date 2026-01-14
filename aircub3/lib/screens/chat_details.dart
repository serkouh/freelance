import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aircub3/transition/messages.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:google_translate/google_translate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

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
    WidgetsBinding.instance!.removeObserver(this);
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

  Future<String> translateText(String text, String targetLanguage) async {
    final endpoint = Uri.parse(
        'https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=$targetLanguage&dt=t&q=$text');

    final response = await http.get(endpoint);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final List<dynamic> translations = data[0];
      final translatedText = translations.map((e) => e[0]).join('');
      return translatedText;
    } else {
      throw Exception('Failed to translate text');
    }
  }

  Future<void> fetchConversations() async {
    print("redo the messages ${widget.id}");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final response = await http.get(
      Uri.parse('https://app.aircub.ma/api/fetchConversation/${widget.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    String? localId = prefs.getString('id');
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final Map<String, dynamic> conversationData = data['conversation'];
      final List<dynamic> messagesData = data['conversation']['messages'];

      List<Map<String, dynamic>> newChatMessages = [];

      // Translate each message before adding it to the list
      for (var message in messagesData) {
        String content = message['content'];

        // Translate the message
        String translatedContent = await translateText(content, 'en');

        newChatMessages.add({
          'text': translatedContent,
          'type': MessageType.text,
          'sender':
              message['sender_id'].toString() == localId ? 'user' : 'other',
          'time':
              DateTime.parse(message['created_at']).toString().substring(5, 16),
          'showDetails': true,
        });
      }

      setState(() {
        chatMessages = newChatMessages;
      });
    } else {
      throw Exception('Failed to load conversation');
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
            child: Container(
              child: ListView.builder(
                itemCount: chatMessages.length,
                itemBuilder: (context, index) {
                  final message = chatMessages[index];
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
              _sendMessage(messageController.text, MessageType.text, 'user');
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
          Align(
            alignment: isUser ? Alignment.topRight : Alignment.topLeft,
            child: Container(
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isUser ? Color(0xFF005187) : Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  message['text'],
                  style: TextStyle(color: isUser ? Colors.white : Colors.black),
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

  void _sendMessage(String text, MessageType type, String sender) async {
    final now = DateTime.now().toLocal();
    bool showDetails = true;

    if (type == MessageType.image) {
      final imageFile = File(text);
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = now.millisecondsSinceEpoch.toString() + '.jpg';
      final savedImage = await imageFile.copy('${appDir.path}/$fileName');

      setState(() {
        chatMessages.add({
          'path': savedImage.path,
          'type': type,
          'sender': sender,
          'time': now.toString().substring(5, 16),
          'showDetails': showDetails,
        });
        messageController.clear();
      });
    } else {
      bool send = await sendMessageToApi(text);
      if (send) {
        setState(() {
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
                primary: Colors.grey, // Background color
              ),
              child:
                  Text(translate('Annuler', messagee_Arabic, messagee_English)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: ElevatedButton.styleFrom(
                primary: Color(0xFF005187), // Background color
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
                primary: Color(0xFF005187), // Background color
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
                primary: Color(0xFF005187), // Background color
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
    print('sending message');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    String? localId = prefs.getString('id').toString();
    String url = 'https://app.aircub.ma/api/send-message/${widget.id}';
    print("sender " + widget.id);
    print("Client " + localId);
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
