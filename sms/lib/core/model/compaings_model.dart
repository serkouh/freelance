class Campaign {
  final int id;
  final String title;
  final String message;
  final String createdAt;
  final int totalMessages;
  final int sentMessages;

  Campaign({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.totalMessages,
    required this.sentMessages,
  });

  factory Campaign.fromMap(Map<String, dynamic> map) {
    return Campaign(
      id: map['id'],
      title: map['title'],
      message: map['message'],
      createdAt: map['createdAt'],
      totalMessages: map['totalMessages'],
      sentMessages: map['sentMessages'],
    );
  }
}
