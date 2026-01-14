class Prestation {
  final int id;
  final String reference;
  final int clientId;
  final int categorysId; // Assuming this represents the category ID
  final String title;
  final String description;
  final String adresse;
  final String date;
  final String hour;
  final String nbr;
  final String Client;
  String? type = "bg-dark";
  List<String> imgs;
  Prestation({
    required this.id,
    required this.reference,
    required this.clientId,
    required this.categorysId,
    required this.title,
    required this.description,
    required this.adresse,
    required this.date,
    required this.hour,
    required this.nbr,
    required this.Client,
    required this.imgs,
    this.type,
  });

  factory Prestation.fromJson(Map<String, dynamic> json, String? type) {
    String? types = "bg-dark";
    List<String> originalUrls = [];
    if (type == null) {
      List<dynamic> mediaList = json['media'] as List<dynamic>;
      String avatarUrl =
          "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
      for (var media in mediaList) {
        if (media['collection_name'] == 'profile') {
          avatarUrl = media['original_url'];
          break;
        }
      }

      for (var media in mediaList) {
        print(media['original_url']);
        originalUrls.add(media['original_url'] as String);
      }
      if (originalUrls.isEmpty) {
        originalUrls.add("https://spabooking.pro/assets/no-image-18732f44.png");
      }
    }
    if (type != null) {
      types = type;
    }
    String name = "";
    try {
      name =
          '${json['client']['firstname'].toString()} ${json['client']['lastname'].toString()}';
    } catch (e) {
      print("error de firstname");
    }
    return Prestation(
        Client: name,
        type: types,
        id: json['id'],
        reference: json['reference'],
        clientId: json['client_id'],
        categorysId: json['categorys_id'],
        title: json['title'],
        description: json['description'],
        adresse: json['adresse'],
        date: json['date'],
        hour: json['hour'],
        nbr: json['nbr'].toString(),
        imgs: originalUrls);
  }
}
