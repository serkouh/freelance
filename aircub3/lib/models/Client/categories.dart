class Category {
  int id;
  String label;
  String labelAR;
  String labelEN;
  String img;
  bool selected;
  List<int> subcatid;
  List<String> subcatlabel;
  List<String> subcatlabelAR;
  List<String> subcatlabelEN;
  List<String> subcatimg;
  List<bool> subcatselected;
  Category({
    required this.id,
    required this.label,
    required this.img,
    required this.selected,
    required this.labelAR,
    required this.labelEN,
    required this.subcatid,
    required this.subcatlabel,
    required this.subcatimg,
    required this.subcatselected,
    required this.subcatlabelAR,
    required this.subcatlabelEN,
  });
}

class Category2 {
  int id;
  String label;
  String labelAR;
  String labelEN;
  String porcentage;
  String img;
  bool selected;
  List<int> subcatid;
  List<String> subcatlabel;
  List<String> subcatlabelAR;
  List<String> subcatlabelEN;
  List<String> subcatimg;
  List<bool> subcatselected;
  Category2({
    required this.id,
    required this.label,
    required this.img,
    required this.selected,
    required this.porcentage,
    required this.labelAR,
    required this.labelEN,
    required this.subcatid,
    required this.subcatlabel,
    required this.subcatimg,
    required this.subcatselected,
    required this.subcatlabelAR,
    required this.subcatlabelEN,
  });
}
