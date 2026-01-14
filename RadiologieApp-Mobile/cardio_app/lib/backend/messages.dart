class Conversation {
  int id;
  int user1Id;
  int user2Id;
  DateTime createdAt;
  DateTime updatedAt;
  List<Message> messages;
  Conversation({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    List<Message> messagesList = [];
    if (json['messages'] != null) {
      var messagesJson = json['messages'] as List;
      messagesList = messagesJson
          .map((message) =>
              Message.fromJson(message, json['user1_id'].toString()))
          .toList();
    }

    return Conversation(
      id: json['id'],
      user1Id: json['user1_id'],
      user2Id: json['user2_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      messages: messagesList,
    );
  }
}

class Message {
  int id;
  int senderId;
  int receiverId;
  int conversationId;
  String content;
  DateTime createdAt;
  DateTime updatedAt;
  bool isme;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.conversationId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.isme,
  });

  factory Message.fromJson(Map<String, dynamic> json, String current) {
    return Message(
        id: json['id'],
        senderId: json['sender_id'],
        receiverId: json['receiver_id'],
        conversationId: json['conversation_id'],
        content: json['content'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        isme: current == json['sender_id'].toString());
  }
}
