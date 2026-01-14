// ignore: file_names
class Categories {
  int? id;
  String? nameCatFr;
  String? nameCatAr;
  String? imageUrl;

  Categories({this.id, this.nameCatFr, this.nameCatAr, this.imageUrl});

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameCatFr = json['name_cat_fr'];
    nameCatAr = json['name_cat_ar'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name_cat_fr'] = this.nameCatFr;
    data['name_cat_ar'] = this.nameCatAr;
    data['image_url'] = this.imageUrl;
    return data;
  }
}