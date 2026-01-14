import 'package:intl/intl.dart';

class Message {
  int id;
  int conversationId;
  int senderId;
  int receiverId;
  String content;
  int seen;
  String time;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.seen,
    required this.time,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    String formatTime(String createdAt) {
      DateTime dateTime = DateTime.parse(createdAt);
      DateTime now = DateTime.now();
      DateTime yesterday = DateTime(now.year, now.month, now.day - 1);

      if (dateTime.year == now.year && dateTime.month == now.month && dateTime.day == now.day) {
        return DateFormat.jm().format(dateTime); // Show time if it's today
      } else if (dateTime.year == yesterday.year && dateTime.month == yesterday.month && dateTime.day == yesterday.day) {
        return 'Yesterday'; // Show 'Yesterday' if it's yesterday
      } else {
        return DateFormat('MMM d, y').format(dateTime); // Show date if it's not today or yesterday
      }
    }

    return Message(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      content: json['content'],
      seen: json['seen'],
      time: formatTime(json['created_at']),
    );
  }
}
