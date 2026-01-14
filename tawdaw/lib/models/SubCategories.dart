

class Subcategories {
  int? id;
  String? nameScatFr;
  String? nameScatAr;
  String? imageUrl;

  Subcategories({this.id, this.nameScatFr, this.nameScatAr, this.imageUrl});

  Subcategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameScatFr = json['name_scat_fr'];
    nameScatAr = json['name_scat_ar'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name_scat_fr'] = this.nameScatFr;
    data['name_scat_ar'] = this.nameScatAr;
    data['image_url'] = this.imageUrl;
    return data;
  }
}
