import 'dart:convert';

import 'package:aircub/models/Client/Commetenst.dart';
import 'package:aircub/models/Client/chip_builder.dart';
import 'package:aircub/models/Client/new_service_card.dart';
import 'package:aircub/models/Client/service_ready.dart';
import 'package:aircub/models/Client/services.dart';
import 'package:aircub/screens/checkout.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/screens/profile_prestataire.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/arcive/LogIn.dart';
import '../transition/drawer_tr.dart';

class ProductDetailsUI extends StatefulWidget {
  ServiceReady product;

  ProductDetailsUI({required this.product});

  @override
  _ProductDetailsUIState createState() => _ProductDetailsUIState();
}

class _ProductDetailsUIState extends State<ProductDetailsUI> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedImage = ''; // Track the selected image
  int selectedHours = 1; // Default value
  String avatar =
      "https://static.vecteezy.com/system/resources/previews/008/442/086/non_2x/illustration-of-human-icon-user-symbol-icon-modern-design-on-blank-background-free-vector.jpg";
  String details = '';
  bool bool_service = true;
  List<String> sideimage = [];
  int totalAvis = 0;
  String id_press = '0';
  String demoimg =
      "https://siteaircub.devtitechnologie.pro/assets/no-image-pHRFWSog.png";
  TextEditingController commentController = TextEditingController();
  bool showcimment = false;
  String pres_name = '';
  String pres_desc = '';
  String avantage = '';
  String adresse = '';
  String type = 'Heure';
  double rating = 0;
  double changed = 0;
  List<Product> products = [];
  bool fav = false;
  List<FacebookComment> comments = [];
  int show = 2;
  List<String> inclus = [];
  Future<void> getServices() async {
    selectedImage = widget.product.mainImage;

    try {
      final response = await http.get(Uri.parse(
          'https://app.aircub.ma/api/Prestations/${widget.product.id}'));

      if (response.statusCode == 200 ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data != null) {
          List<dynamic> mediaList = data['media'] as List<dynamic>;

          String mainImage =
              mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

          // Extract all side images from 'original_url' in 'media'
          List<String> sideImages = mediaList
              .where((media) => media['original_url'] != null)
              .map((media) => media['original_url'].toString())
              .toList();
          sideimage = sideImages;
          widget.product = ServiceReady(
            mainImage: mainImage,
            productName: data['title'],
            productPrice: double.parse(data['price'].toString()),
            quantity: data['prestataire_id'],
            reviewCount: data['avis_count'],
            subImages: sideImages,
            rating: data['avis_avg_rate'] != null
                ? double.parse(data['avis_avg_rate'].toString())
                : 0,
            id: int.parse(data['id'].toString()),
          );
          type = data['tarification'].toString();
          id_press = data['prestataire']['id'].toString();
          avatar = data['prestataire']['media'].isNotEmpty
              ? data['prestataire']['media'][0]['original_url']
              : avatar;
          details = data['description'];
          adresse = data['prestataire']['adresse'] ?? '';
          totalAvis = data['prestataire']['totalAvis'];
          pres_name = data['prestataire']['firstname'] +
              " " +
              data['prestataire']['lastname'];

          pres_desc = data['prestataire']['description'] ?? '';
          avantage = data['avantage'];
          inclus = json.decode(data['inclus']).cast<String>();
          setState(() {
            bool_service = false;
          });
        } else {
          print('Error 5 : Invalid response structure');
          setState(() {
            bool_service = false;
          });
        }
      } else {
        print('Error 6 : ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error 7 : $error');
      setState(() {
        bool_service = false;
      });
    }
    // setState(() {});
  }

  Future<void> getServicesprestation() async {
    try {
      final response = await http.get(Uri.parse(
          'https://app.aircub.ma/api/similar-prestations/${widget.product.id}'));
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> data = json.decode(response.body);
        print("data nadiya a l3mim");
        if (data.isNotEmpty) {
          List<dynamic> services = data;

          products = services.map((service) {
            List<dynamic> mediaList = service['media'] as List<dynamic>;

            String mainImage =
                mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

            double stars = (service['avis_avg_rate'] != null)
                ? double.parse(service['avis_avg_rate'])
                : 0.0;
            int categoryId = service['categorys_id'];

            print("executed");
            return Product(
              catid: categoryId,
              sub_id: [],
              seller_id: service['prestataire']['id'].toString(),

              description: service['description'],
              cat: "waiting api", //service['categorie']['label_fr'].toString(),
              catAR:
                  "waiting api", //service['categorie']['label_ar'].toString(),
              catEN:
                  "waiting api", //service['categorie']['label_en'].toString(),
              id: service['id'],

              name: service['title'],
              imageUrl: mainImage,
              sellerAvatarUrl:
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png", // Replace with the actual field name
              sellerName: service['prestataire']
                  ['firstname'], // Replace with the actual field name
              rating: stars,
              offer: service['avantage'] ?? '',
              price: double.parse(service['price'].toString()),
              numberOfReviews: double.parse(service['avis_count'].toString()),
            );
          }).toList();
          setState(() {
            bool_service = false;
          });
        } else {
          print('Error 4 : Invalid response structure');
          setState(() {
            bool_service = false;
          });
        }
      } else {
        print('Error 3. : ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error 2 : $error');
      setState(() {
        bool_service = false;
      });
    }
    // setState(() {});
  }

  check_fav() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Authorization': authToken,
      'Content-Type': 'application/json',
    };
    try {
      print("hana");
      final response = await http.get(
        Uri.parse(
            'https://app.aircub.ma/api/check-favorite?prestation_id=${widget.product.id}'),
        headers: headers,
        // body: {"prestation_id": widget.product.id.toString()},
      );
      print("hana 2 ");
      if (json.decode(response.body)['is_favorited'].toString() == '1') {
        fav = true;
      }
      print(response.body);
    } catch (error) {
      print('Error 1 : $error');
      setState(() {
        bool_service = false;
      });
    }
    // setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getServices();
    fetchDataFromApi();
    getServicesprestation();
    check_fav();
  }

  DateTime selectedDate =
      DateTime.now().add(Duration(days: 1)); // Default date set to tomorrow
  TimeOfDay selectedTime = TimeOfDay.now();

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      locale: selectedLanguage == "English"
          ? Locale('en', '')
          : selectedLanguage == "Arabic"
              ? Locale('ar', '')
              : Locale("fr", 'FR'),
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2025),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future fetchDataFromApi() async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://app.aircub.ma/api/Avis_Prestation/${widget.product.id}?page=1'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['data'] != null) {
          List<dynamic> services = data['data'];

          comments = services.map((comment) {
            String commenterName = comment['clients']['firstname'] +
                " " +
                comment['clients']['lastname'];
            String commentText = comment['comment'];
            int likes = comment['rate'];

            return FacebookComment(
                name: commenterName,
                text: commentText,
                likes: likes,
                img: (data['clients'] != null &&
                        data['clients']['media'] != null &&
                        data['clients']['media'][0] != null)
                    ? data['clients']['media'][0]['original_url']
                    : avatar);
          }).toList();

          setState(() {
            bool_service = false;
          });
        } else {
          print('Error 10: Invalid response structure');
          setState(() {
            bool_service = false;
          });
        }
      } else {
        print('Error 11 : ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error 12 : $error');
      setState(() {
        bool_service = false;
      });
    }
  } // setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set the main color to blue
        elevation: 0,
        title: Center(
          child: Image.asset(
            "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
            height: 20,
            color: Color(0xFF005187), // Set the text color to white
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF005187)),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: Colors.transparent),
            onPressed: () {},
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
        currentPage: -1,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 16, left: 16, right: 16, top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProfilePrestataire(
                                    userId: id_press,
                                  )),
                        );
                      },
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(avatar),
                        radius: 20,
                      )),
                  SizedBox(width: 8),
                  GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProfilePrestataire(
                                    userId: id_press,
                                  )),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pres_name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF005187), // Use your main color
                            ),
                          ),
                          Text(
                            pres_desc,
                            style: TextStyle(
                              color: Color(0xFF005187), // Use your main color
                            ),
                          )
                        ],
                      )),
                  Spacer(),

                  // Share icon
                  IconButton(
                    icon: Icon(Icons.share,
                        color: Color(0xFF005187)), // Use your main color
                    onPressed: () {
                      // Handle share button press
                    },
                  ),

                  // Like icon with number of likes
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.zero, // Set padding to zero
                        child: IconButton(
                          icon: Icon(
                              fav ? Icons.favorite : Icons.favorite_border,
                              color: Colors.red), // Use your main color
                          onPressed: () {
                            make_check_fav();
                          },
                        ),
                      ),
                      Text(
                        "(${totalAvis.toString()})",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF005187), // Use your main color
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
                decoration: BoxDecoration(
                  color: Colors.white, // Set the background color to white
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.grey.withOpacity(0.5), // Set the shadow color
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3), // Set the shadow offset
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: () {
                            // Handle tap on the main image (if needed)
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(15),
                              bottomRight: Radius.circular(15),
                            ),
                            child: Image.network(
                              selectedImage,
                              height: 200.0,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          child: Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: Color(0xFF005187).withOpacity(0.9),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(10),
                                bottomRight: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                            ),
                            child: Text(
                              widget.product.productName,
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.product.subImages.isNotEmpty)
                      Container(
                        height: 80.0,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.product.subImages.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                // Update the selected image on tap
                                setState(() {
                                  selectedImage =
                                      widget.product.subImages[index];
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      10.0), // Set your desired radius
                                  child: Image.network(
                                    widget.product.subImages[index],
                                    height: 80.0,
                                    width: 80.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                  ],
                )),
            SizedBox(
              height: 20,
            ),
            Container(
              width: double.infinity,
              //height: 241,
              decoration: BoxDecoration(
                color: Colors.white, // Flip color to white
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          translate('Prix initial', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Color(
                                0xFF005187), // Flip color to your main color
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.product.productPrice.toStringAsFixed(1) +
                              ' Dh  ',
                          style: TextStyle(
                            color: Color(
                                0xFF005187), // Flip color to your main color
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                    if (type != 'Services') SizedBox(height: 5),
                    if (type != 'Services')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            type == 'Jours'
                                ? translate('Nombre de jour de travail',
                                    AllArabic, AllEnglish)
                                : translate('Nombre de jour de travail',
                                    AllArabic, AllEnglish),
                            style: TextStyle(
                              color: Color(
                                  0xFF005187), // Flip color to your main color
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.remove_circle),
                                color: Color(
                                    0xFF005187), // Flip color to your main color
                                onPressed: _decrementHours,
                              ),
                              Text(
                                selectedHours
                                    .toString() /* +
                                  (type == 'Jours' ? " J" : " h")*/
                                ,
                                style: TextStyle(
                                  color: Color(
                                      0xFF005187), // Flip color to your main color
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add_circle),
                                color: Color(
                                    0xFF005187), // Flip color to your main color
                                onPressed: _incrementHours,
                              )
                            ],
                          ),
                        ],
                      ),
                    SizedBox(height: 5),
                    GestureDetector(
                      onTap: () {
                        _selectDate(context);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${translate('Date livraison', AllArabic, AllEnglish)} (${selectedDate.toLocal().toString().substring(0, 10)})',
                            style: TextStyle(
                              color: Color(
                                  0xFF005187), // Flip color to your main color
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              _selectDate(context);
                              // Add any additional logic you want to execute on button click
                            },
                            style: ElevatedButton.styleFrom(
                              primary: Color(
                                  0xFF005187), // Flip color to your main color
                              onPrimary: Colors.white, // Flip color to white
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.calendar_today,
                                color: Colors.white, // Flip color to white
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Divider(
                      color: Color(0xFF005187), // Flip color to your main color
                      thickness: 1,
                    ),
                    SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          translate('Prix total', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Color(
                                0xFF005187), // Flip color to your main color
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          (widget.product.productPrice * selectedHours)
                                  .toStringAsFixed(1) +
                              ' Dh  ',
                          style: TextStyle(
                            color: Color(
                                0xFF005187), // Flip color to your main color
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 15),
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          String? localId = prefs.getString('id');
                          if (localId != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CheckoutPage(
                                        unit: type == 'Jours'
                                            ? 'Jour'
                                            : type == 'Heures'
                                                ? 'Heures'
                                                : 'Services',
                                        nbr: double.parse(
                                            selectedHours.toString()),
                                        desc: details,
                                        Price: widget.product.productPrice,
                                        product: widget.product,
                                        date: selectedDate
                                            .toString()
                                            .substring(0, 10),
                                      )),
                            );
                          } else {
                            notLoggedIn(context, selectedLanguage);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Color(
                              0xFF005187), // Flip color to your main color
                          onPrimary: Colors.white, // Flip color to white
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              translate('Commander maintenant', AllArabic,
                                  AllEnglish),
                              style: TextStyle(
                                color: Colors.white, // Flip color to white
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.shopping_cart,
                              color: Colors.white, // Flip color to white
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.0),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translate('À PROPOS DE SERVICE', AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    details,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF005187),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.0),
            Container(
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translate('Avantage', AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    avantage,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate('Matériel', AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        ),
                      ),
                      SizedBox(height: 4),
                      Container(
                        height: 40,
                        child: ChipListBuilder(
                          chipList: inclus,
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate(
                            'Zone d\'intervention', AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Color(0xFF005187),
                          ),
                          SizedBox(width: 8),
                          Text(
                            adresse,
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF005187),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.0),
            Container(
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        translate('Avis', AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber),
                          Text(
                            '${widget.product.rating} (${widget.product.reviewCount} ${translate('avis', AllArabic, AllEnglish)})',
                            style: TextStyle(
                              color: Color(0xFF005187), // Use your main color
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16.0),
                  for (Widget g in createCommentWidgets(comments).take(show)) g,
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            String? localId = prefs.getString('id');
                            if (localId != null) {
                              showReviewDialog();
                            } else {
                              notLoggedIn(context, selectedLanguage);
                            }
                          },
                          icon: Icon(Icons.comment, color: Colors.white),
                          label: Text(
                            showcimment
                                ? translate(
                                    'Hide Comment', AllArabic, AllEnglish)
                                : translate(
                                    'Add Comment', AllArabic, AllEnglish),
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            primary: Color(0xFF005187), // Your main color
                            elevation: 3, // Adjust the elevation as needed
                          ),
                        ),
                        if (comments.length > 2 && show == 2)
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                show = comments.length;
                              });
                            },
                            icon:
                                Icon(Icons.arrow_downward, color: Colors.white),
                            label: Text(
                              translate('Load More', AllArabic, AllEnglish),
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              primary: Color(0xFF005187), // Your main color
                              elevation: 3, // Adjust the elevation as needed
                            ),
                          )
                      ]),
                ],
              ),
            ),
            SizedBox(height: 20.0),
            Divider(
              thickness: 1,
              color: Color(0xFF005187),
            ),
            SizedBox(height: 10.0),
            Container(
                padding: EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 0),
                decoration: BoxDecoration(),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 10.0),
                        child: Text(
                          translate('Service similaire', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Color(0xFF005187),
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            fontFamily:
                                'YourCustomFont', // Replace with your custom font
                          ),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Container(
                        margin: EdgeInsets.only(left: 10.0),
                        child: Text(
                          translate('découvrir les services similaires',
                              AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                            fontFamily:
                                'YourCustomFont', // Replace with your custom font
                          ),
                        ),
                      ),
                    ])),
            SizedBox(height: 8.0),
            bool_service
                ? Center(child: CircularProgressIndicator())
                : products.length == 0
                    ? Center(
                        child: Text(
                          translate('Aucune donnée disponible', AllArabic,
                              AllEnglish),
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: ScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _calculateCrossAxisCount(context),
                          crossAxisSpacing: 8.0,
                          mainAxisSpacing: 8.0,
                          childAspectRatio: 0.9,
                          mainAxisExtent: 200,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          return NewServiceCard(product: products[index]);
                        },
                      ),
          ],
        ),
      ),
    );
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth / 150).floor();
    return crossAxisCount;
  }

  void _incrementHours() {
    setState(() {
      selectedHours = (selectedHours + 1).clamp(1, type == 'Jours' ? 3 : 8);
    });
  }

  void _decrementHours() {
    setState(() {
      selectedHours = (selectedHours - 1).clamp(1, type == 'Jours' ? 3 : 8);
    });
  }

  Future<void> postAvis(String rate, String comment, int id) async {
    String apiUrl = "https://app.aircub.ma/api/avis";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Authorization': authToken,
      'Content-Type': 'application/json',
    };

    Map<String, dynamic> body = {
      "rate": rate,
      "comment": comment,
      "prestation_id": id,
    };
    body.forEach((key, value) {
      print('$key: $value');
    });
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200 ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);
        print("POST request successful");
        print("Response: ${response.body}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(e.toString()),
        onDismiss: () {},
      ).show(context);
      print("Error during POST request: $e");
    }
  }

  Future<void> showReviewDialog() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: Container(
            //height: 2,
            width: 300,
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(translate("Donnez-nous votre avis", AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187),
                    )),
                SizedBox(height: 24),
                Row(
                  children: [
                    Text(translate("Note : ", AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 16,
                          // fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        )),
                    RatingBar.builder(
                      initialRating: rating,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: false,
                      itemCount: 5,
                      itemSize: 25,
                      itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                      itemBuilder: (context, _) => Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      onRatingUpdate: (newRating) {
                        setState(() {
                          changed = 1;
                          rating = newRating;
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                /*  Text(
                  "Ajoutez un commentaire",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  ),
                ),
                SizedBox(height: 8),*/
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: translate(
                        'Ajoutez un commentaire...', AllArabic, AllEnglish),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF005187)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Color(0xFF005187)),
                        ),
                      ),
                      SizedBox(width: 10), // Add spacing between buttons
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await postAvis(rating.toString(),
                              commentController.text, widget.product.id);

                          setState(() {
                            commentController.text = '';
                            showcimment = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Color(0xFF005187),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Soumettre", AllArabic, AllEnglish),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> createCommentWidgets(List<FacebookComment> comments) {
    List<Widget> widgets = [];

    for (var i = 0; i < comments.length; i++) {
      widgets.add(
        CommentWidget(
          comment: comments[i],
        ),
      );

      // Add Divider except for the last item
      if (i < comments.length - 1) {
        widgets.add(
          Divider(
            color: Color(0xFF005187),
            thickness: 1,
          ),
        );
      }
    }

    return widgets;
  }

  make_check_fav() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Authorization': authToken,
      'Content-Type': 'application/json',
    };
    try {
      print("hana");
      final response = await http.post(
        Uri.parse('https://app.aircub.ma/api/favoris'),
        headers: headers,
        body: jsonEncode({"prestation_id": widget.product.id.toString()}),
      );
      print("hana 2 ");
      if (json.decode(response.body)['is_favorited'].toString() != '0') {
        fav = true;
      }
      print(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          fav = true;
        });
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);
        print("POST request successful");
        print("Response: ${json.decode(response.body)['message']}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      print('Error 1 : $error');
      setState(() {
        bool_service = false;
      });
    }
    // setState(() {});
  }
}
