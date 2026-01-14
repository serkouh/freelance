class Notificationmodel {
  final int id;
  final int toUserId;
  final String contentFr;
  final String contentEn;
  final String contentAr;
  final String link;
  final int seen;
  final DateTime createdAt;
  final DateTime updatedAt;

  Notificationmodel({
    required this.id,
    required this.toUserId,
    required this.contentFr,
    required this.link,
    required this.contentEn,
    required this.contentAr,
    required this.seen,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Notificationmodel.fromJson(Map<String, dynamic> json) {
    return Notificationmodel(
      id: json['id'],
      toUserId: json['to_user_id'],
      contentFr: json['content_fr'],
      contentEn: json['content_en'],
      contentAr: json['content_ar'],
      link: json['link'],
      seen: json['seen'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

class NotificationList {
  final bool status;
  final int count;
  final List<Notificationmodel> notifications;

  NotificationList({
    required this.status,
    required this.count,
    required this.notifications,
  });

  factory NotificationList.fromJson(Map<String, dynamic> json) {
    List<dynamic> notificationList = json['notifications'];
    List<Notificationmodel> notifications = notificationList
        .map((notificationJson) => Notificationmodel.fromJson(notificationJson))
        .toList();
    return NotificationList(
      status: json['status'],
      count: json['notifications'].length,
      notifications: notifications,
    );
  }
  NotificationList.empty()
      : status = false,
        count = 0,
        notifications = [];
  selectWidget(Notificationmodel notification) {
    /* switch (notification.contentEn) {
      case 'Your prestataire account has been successfully accepted.':
        return MyPrestataireAcceptedWidget();
      case 'You have new message from tttttttttt eeeeeeeeeeeeee':
        return MyNewMessageWidget();
      default:
        return Container(); // Default widget if no match found
    }*/
  }
}
