
class Permission {
  bool? post;
  bool? get;
  bool? update;
  String? name;

  Permission({this.post, this.get, this.update,this.name});

  Permission.fromJson(Map<String, dynamic> json,String s) {
    post = json['post'];
    get = json['get'];
    update = json['update'];
    name = s;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['post'] = post;
    data['get'] = get;
    data['update'] = update;
    return data;
  }
}