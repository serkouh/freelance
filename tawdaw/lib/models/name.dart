class Name {
  Name({
      this.fr,});

  Name.fromJson(dynamic json) {
    fr = json['fr'];
  }
  String? fr;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['fr'] = fr;
    return map;
  }

}