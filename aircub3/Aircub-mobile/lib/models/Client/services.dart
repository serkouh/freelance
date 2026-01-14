class Product {
  String name;
  String seller_id;
  String imageUrl;
  String sellerAvatarUrl;
  String sellerName;
  double rating;
  String offer;
  double price;
  double numberOfReviews;
  String description;
  String cat;
  String catAR;
  String catEN;
  int id;
  int catid;
  List<int> sub_id;
  Product(
      {required this.name,
      required this.imageUrl,
      required this.sellerAvatarUrl,
      required this.sellerName,
      required this.rating,
      required this.offer,
      required this.price,
      required this.cat,
      required this.id,
      required this.seller_id,
      required this.numberOfReviews,
      required this.catid,
      required this.catAR,
      required this.catEN,
      required this.sub_id,
      required this.description});
}
