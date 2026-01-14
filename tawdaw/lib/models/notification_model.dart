
class NotificationModel {
  bool? seen;
  String? date;
  String? commerce;
  String? id;

  NotificationModel({this.seen, this.date, this.commerce, this.id});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    seen = json['seen'];
    date = json['date'];
    commerce = json['commerce'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['seen'] = seen;
    data['date'] = date;
    data['commerce'] = commerce;
    data['id'] = id;
    return data;
  }
}