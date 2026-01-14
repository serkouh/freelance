import 'package:intl/intl.dart';

class Chat {
  int id;
  int user1Id;
  int user2Id;
  int unseenCount;
  String name;
  String image;
  String lastMessageTime;
  String message;
  Chat({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.unseenCount,
    required this.image,
    required this.name,
    required this.lastMessageTime,
    required this.message,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    String imageUrl =
        "https://icons.veryicon.com/png/o/internet--web/prejudice/user-128.png"; // Default image URL

    if (json['user2'] != null &&
        json['user2']['media'] != null &&
        json['user2']['media'].isNotEmpty) {
      var media = json['user2']['media'][0];
      if (media != null && media['original_url'] != null) {
        imageUrl = media['original_url'];
      }
    }
    return Chat(
      id: json['id'],
      user1Id: json['user1_id'],
      user2Id: json['user2_id'],
      unseenCount: json['unseenCount'],
      name: json['user2']['name'],
      image: imageUrl,
      message: json['lastMessage'],
      lastMessageTime: formatDateTime(json['lastMessageTime'].toString()),
    );
  }
}

String formatDateTime(String dateString) {
  DateTime now = DateTime.now();
  DateTime date = DateTime.parse(dateString);

  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    // Today's date
    return DateFormat.Hm().format(date); // Format hour and minute
  } else {
    // Calculate days ago
    Duration difference = now.difference(date);
    int days = difference.inDays + 1;

    return "Il y a $days jours";
  }
}
