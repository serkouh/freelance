class Brands {
  int? id;
  String? brandName;
  String? status;
  String? imageUrl;

  Brands({this.id, this.brandName, this.status, this.imageUrl});

  Brands.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    brandName = json['brand_name'];
    status = json['status'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['brand_name'] = this.brandName;
    data['status'] = this.status;
    data['image_url'] = this.imageUrl;
    return data;
  }
}