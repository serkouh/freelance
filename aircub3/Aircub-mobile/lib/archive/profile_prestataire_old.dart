import 'dart:convert';

import 'package:aircub/models/Client/service_card_profile.dart';
import 'package:aircub/models/Client/services.dart';
import 'package:aircub/models/new_client/Seller_map.dart';
import 'package:aircub/screens/chat_details.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../models/arcive/LogIn.dart';
import '../transition/drawer_tr.dart';

class ProfilePrestataireOld extends StatefulWidget {
  final String userId;

  // Constructor to initialize the userId parameter
  ProfilePrestataireOld({required this.userId});

  @override
  _ProfilePrestataireOldState createState() => _ProfilePrestataireOldState();
}

class _ProfilePrestataireOldState extends State<ProfilePrestataireOld> {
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

  bool isfav = false;
  String avatar = "";
  List<Product> products = [
    // Add more demo products as needed
  ];
  List<String> imageUrls = [];
  double rating = 0;
  TextEditingController commentController = TextEditingController();

  bool bool_service = true;
  bool bool_prestatire = true;
  String? selectedOption;
  String name = '';
  String ID = '';
  String rate = '0';
  String profile =
      'https://cdn.vectorstock.com/i/preview-1x/17/61/male-avatar-profile-picture-vector-10211761.jpg';
  String descr = "";
  String city = "";
  String specialite = "";
  String title = "";
  bool liked = false;
  String avgRating = '';
  double latitude = 0;
  double longitude = 0;
  List<String> inclue = [];
  Future<void> getServices() async {
    print(widget.userId);
    try {
      final response = await http.get(Uri.parse(
          'https://app.aircub.ma/api/Prestataire/${true ? widget.userId : 43}'));
      print(response.body);
      if (response.statusCode == 200 ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data != null) {
          List<dynamic> mediaList = data['media'] as List<dynamic>;
          print(mediaList);

          for (var media in mediaList) {
            if (media.containsKey('original_url')) {
              if (media['collection_name'] == 'gallery') {
                imageUrls.add(media['original_url']);
              }
            }
          }

          print(imageUrls);

          String avatarUrl = imageUrls.isNotEmpty
              ? imageUrls[0]
              : "https://cdn.vectorstock.com/i/preview-1x/17/61/male-avatar-profile-picture-vector-10211761.jpg";
          print(avatarUrl);
          print(avatarUrl);
          ID = data['id'].toString();
          name = data['firstname'] + " " + data['lastname'];
          profile = avatarUrl;
          descr = data['description'] ?? "";
          rate = data['avgRating'] ?? '0';
          city = data['ville'] != null ? data['ville']['label_fr'] ?? '' : '';
          title = data['title'] ?? '';
          specialite = data['specialite'] != null
              ? data['specialite']['label_fr'] ?? ''
              : '';
          avgRating = data['avgRating'] ?? '';
          inclue = data['inclus'] != null
              ? jsonDecode(data['inclus']).cast<String>()
              : [];
          if (data['coordinates'] != null) {
            Map<String, dynamic> coordinates = jsonDecode(data['coordinates']);
            if (coordinates['latitude'] != null &&
                coordinates['longitude'] != null) {
              latitude = double.parse(coordinates['latitude']);
              longitude = double.parse(coordinates['longitude']);
            }
          }
          setState(() {
            bool_prestatire = false;
          });
        } else {
          print('Error 1 : Invalid response structure');
          setState(() {
            bool_prestatire = false;
          });
        }
      } else {
        print('Error 2 : ${response.body}');
        setState(() {
          bool_prestatire = false;
        });
      }
    } catch (error) {
      print('Error 3 : $error');
      setState(() {
        bool_prestatire = false;
      });
    }
    checkfav();
  }

  Future<void> getServicesprestation() async {
    try {
      // Replace the URL with the appropriate endpoint for your new data
      final response = await http.get(Uri.parse(
          'https://app.aircub.ma/api/Prestataire_Prestation/${widget.userId}'));

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> services = json.decode(response.body);
        print(widget.userId);

        if (services.isNotEmpty) {
          products = services.map((service) {
            List<dynamic> mediaList = service['media'] as List<dynamic>;

            String mainImage =
                mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

            double stars = (service['avis_avg_rate'] != null)
                ? double.parse(service['avis_avg_rate'].toString())
                : 0.0;

            // Modify the keys according to your new data structure
            int categoryId = service['categorys_id'];
            List<int> subcategoryIds =
                json.decode(service['inclus']).cast<int>();

            return Product(
              catid: categoryId,
              sub_id: subcategoryIds,
              seller_id: widget.userId.toString(),
              description: service['description'],
              cat: service['categorie'] != null
                  ? service['categorie']['label_fr'].toString()
                  : '',
              catAR: service['categorie'] != null
                  ? service['categorie']['label_ar'].toString()
                  : '',
              catEN: service['categorie'] != null
                  ? service['categorie']['label_en'].toString()
                  : '',
              id: service['id'],
              name: service['title'],
              imageUrl: mainImage,
              sellerAvatarUrl:
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
              sellerName: name,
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
          print('Error: Invalid response structure');
          setState(() {
            bool_service = false;
          });
        }
      } else {
        print('Error: ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error: $error');
      setState(() {
        bool_service = false;
      });
    }
  }

  List<Review> allrev = [];
  Future<void> getReviews() async {
    print('execution');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    try {
      final response = await http.get(
          Uri.parse(
              'https://app.aircub.ma/api/Avis_Prestation/${true ? widget.userId : '21'}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken,
          });

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('i found a rview');
        Map<String, dynamic> responseData = json.decode(response.body);
        List<dynamic> reviewData = responseData['data'];
        print(reviewData);
        List<Review> reviews = reviewData.map((review) {
          Map<String, dynamic> clientData = review['client'];
          List<dynamic> mediaList = clientData['media'] as List<dynamic>;
          String avatarUrl =
              "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
          for (var media in mediaList) {
            if (media['collection_name'] == 'profile') {
              avatarUrl = media['original_url'];
              break;
            }
          }

          return Review(
            img: avatarUrl,
            id: review['id'],
            clientId: review['client_id'],
            prestataireId: review['prestataire_id'],
            comment: review['comment'],
            rate: review['rate'],
            createdAt: review['created_at'].toString().substring(0, 10),
            updatedAt: review['updated_at'].toString().substring(0, 10),
            client: review['client']['firstname'].toString() +
                review['client']['lastname'].toString(),
          );
        }).toList();
        setState(() {
          allrev = reviews;
        });
        print(allrev.length);
      } else {
        print('Error 1: ${response.statusCode}');
      }
    } catch (error) {
      print('Error 2: $error');
    }
  }

  int calculateDateDifference(String date) {
    // Parse the input date string
    DateTime inputDate = DateFormat("yyyy-MM-dd").parse(date);

    // Get the current date
    DateTime currentDate = DateTime.now();

    // Calculate the difference in days
    Duration difference = currentDate.difference(inputDate);
    int differenceInDays = difference.inDays;

    return differenceInDays;
  }

  checkfav() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      final response = await http.get(
        Uri.parse(
            'https://app.aircub.ma/api/check-favorite?prestataire_id=$ID'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          isfav = json.decode(response.body)['is_favorited'];
        });
      } else {
        print('Error 9: ${response.statusCode}');
        print('Error 9: ${response.body}');
      }
    } catch (error) {
      print('Error 8: $error');
    }
  }

  storefav() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      print(ID);
      final response = await http.post(
          Uri.parse('https://app.aircub.ma/api/favoris'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken
          },
          body: jsonEncode({"prestataire_id": ID}));
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          isfav = json.decode(response.body)['is_favorited'];
        });
      } else {
        print('Error 9: ${response.statusCode}');
      }
    } catch (error) {
      print('Error 8: $error');
    }
  }

  final PageController _pageController = PageController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getServices();
    getReviews();
    //getServicesprestation();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Color(0xFF005187),
    ));
    return Scaffold(
      floatingActionButton: SizedBox(
        height: 40,
        child: FloatingActionButton.extended(
          onPressed: () {
            showReviewDialog();
          },
          label: Text(
            translate('Ajouter un commentaire', AllArabic, AllEnglish),
          ),
          icon: Icon(Icons.add_comment),
          backgroundColor: Color(0xFF005187),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                  decoration: BoxDecoration(
                    // color: Color(0xFF005187),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.0),
                      bottomRight: Radius.circular(20.0),
                    ),
                  ),
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30.0,
                                  backgroundImage: NetworkImage(profile),
                                ),
                                SizedBox(width: 12.0),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.6,
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          color: Color(
                                              0xFF005187), // Flipped color
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        softWrap: true,
                                      ),
                                    ),
                                    SizedBox(height: 4.0),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.star,
                                          color: Colors.yellow, // Flipped color
                                        ),
                                        SizedBox(width: 4.0),
                                        Text(
                                          double.parse(rate).toStringAsFixed(1),
                                          style: TextStyle(
                                            color:
                                                Colors.black, // Flipped color
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Icon(
                                          Icons.location_on,
                                          color: Color(
                                              0xFF005187), // Flipped color
                                          size: 20,
                                        ),
                                        SizedBox(width: 4.0),
                                        Text(
                                          city,
                                          style: TextStyle(
                                            color:
                                                Colors.black, // Flipped color
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Icon(
                                isfav ? Icons.favorite : Icons.favorite_border,
                                color: Colors.red, // Flipped color
                              ),
                              onPressed: () {
                                storefav();
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 16,
                        ),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.white, // Background color
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: Color(0xFF005187), // Border color
                              width: 1.0, // Border width
                            ),
                          ),
                          child: Text(
                            " - " + descr,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ])),

              Container(
                decoration: BoxDecoration(
                  // color: Color(0xFF005187),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0),
                  ),
                ),
                padding: EdgeInsets.only(right: 16.0, left: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /*  Container(
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: Divider(
                        height: 30,
                        thickness: 1,
                        color: Color(0xFF005187), // Flipped color
                      ),
                    ),*/
                    Row(
                      children: [
                        Container(
                            width: 140,
                            padding: EdgeInsets.only(right: 8.0, left: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  translate(
                                      'À propos de moi', AllArabic, AllEnglish),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color:
                                          Color(0xFF005187)), // Flipped color
                                ),
                                SizedBox(height: 8),
                                Text(
                                  title == '' ? 'text demo' : title,
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black), // Flipped color
                                ),
                                SizedBox(height: 16),
                                Text(
                                  translate('Expert en', AllArabic, AllEnglish),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color:
                                          Color(0xFF005187)), // Flipped color
                                ),
                                SizedBox(height: 8),
                                Text(
                                  specialite == ''
                                      ? 'la nature des elephants'
                                      : specialite,
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black), // Flipped color
                                ),
                              ],
                            )),
                        SizedBox(height: 16.0),
                        if (imageUrls.isNotEmpty)
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  height: 150,
                                  width:
                                      MediaQuery.of(context).size.width - 180,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    itemCount: imageUrls.length,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        margin:
                                            EdgeInsets.symmetric(horizontal: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Image.network(
                                            imageUrls[index],
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  left: 0,
                                  child: IconButton(
                                    icon: Icon(Icons.arrow_back_ios),
                                    onPressed: () {
                                      _pageController.previousPage(
                                        duration: Duration(milliseconds: 300),
                                        curve: Curves.ease,
                                      );
                                    },
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  right: 0,
                                  child: IconButton(
                                    icon: Icon(Icons.arrow_forward_ios),
                                    onPressed: () {
                                      _pageController.nextPage(
                                        duration: Duration(milliseconds: 300),
                                        curve: Curves.ease,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    /* SizedBox(height: 8.0),
                    Container(
                      width: double.infinity,
                      child: Center(
                        child: Container(
                          width: MediaQuery.of(context).size.width *
                              0.5, // Width of the Divider
                          child: Divider(
                            height: 30,
                            thickness: 1,
                            color: Color(0xFF005187),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      /* padding: EdgeInsets.only(
                          top: 0, bottom: 8, right: 16, left: 16),*/
                      decoration: BoxDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (int i = 0; i < inclue.length; i++)
                                Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 2), // Add vertical padding
                                    child: Chip(
                                      label: Text(
                                        inclue[i],
                                        style: TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      backgroundColor: Color(0xFF005187),
                                      elevation: 0,
                                    )),
                            ],
                          ),
                        ],
                      ),
                    ),*/
                  ],
                ),
              ),
              SizedBox(
                height: 16,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      String? localId = prefs.getString('id');
                      if (localId != null) {
                        print("//////////////////////////////////////");
                        print(widget.userId);
                        print("//////////////////////////////////////");

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatPage(
                              id: widget.userId,
                              sender: name,
                            ),
                          ),
                        );
                      } else {
                        notLoggedIn(context, selectedLanguage);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      primary: Color(0xFF005187), // Flipped color
                    ),
                    icon: Icon(
                      Icons.phone,
                      color: Colors.white,
                    ),
                    label: Text(
                      translate("Contactez-moi", AllArabic, AllEnglish),
                      style: TextStyle(
                        color: Colors.white, // Flipped color
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (latitude != 0) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return MapDialog(
                                latitude: latitude, longitude: longitude);
                          },
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      primary: latitude != 0
                          ? Color(0xFF005187)
                          : Colors.grey, // Flipped color
                    ),
                    icon: Icon(
                      Icons.location_on,
                      color: Colors.white,
                    ),
                    label: Text(
                      translate("Voir sur la carte", AllArabic, AllEnglish),
                      style: TextStyle(
                        color: Colors.white, // Flipped color
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.9,
                padding: EdgeInsets.only(right: 16.0, left: 16),
                child: Divider(
                  height: 30,
                  thickness: 1,
                  color: Color(0xFF005187), // Flipped color
                ),
              ),
              //  SizedBox(height: 16.0),

              SizedBox(height: 8.0),
              Container(
                padding:
                    EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                decoration: BoxDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(left: 10.0),
                      child: Text(
                        translate('Avis clients', AllArabic, AllEnglish),
                        style: TextStyle(
                          color: Color(0xFF005187),
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'YourCustomFont',
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    for (int i = 0; i < allrev.length; i++)
                      buildComment(
                          allrev[i].client,
                          allrev[i].img,
                          calculateDateDifference(allrev[i].updatedAt)
                                  .toString() +
                              " j",
                          double.parse(allrev[i].rate.toString()),
                          allrev[i].comment.toString()),
                    if (allrev.isEmpty)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 45),
                            Text(
                              translate('Aucun élément trouvé', AllArabic,
                                  AllEnglish),
                              style: TextStyle(
                                fontSize: 14,
                                //color: Color(0xFF005187), // Use your main color
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(
                      height: 50,
                    )
                  ],
                ),
              ),
              /*   bool_service
                  ? Center(child: CircularProgressIndicator())
                  : false
                      ? Center(
                          child: Text(
                            translate('Aucune image disponible', AllArabic,
                                AllEnglish),
                          ),
                        )
                      : Container(
                          height: (MediaQuery.of(context).size.height - 350)
                              .clamp(0, double.infinity),
                          padding:
                              EdgeInsets.only(bottom: 16, left: 16, right: 16),
                          child: GridView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.only(top: 20, bottom: 20),
                            physics: ScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        calculateCrossAxisCount(context),
                                    crossAxisSpacing: 8.0,
                                    mainAxisSpacing: 8.0,
                                    childAspectRatio: 1),
                            itemCount: 2,
                            itemBuilder: (context, index) {
                              String imageUrl =
                                  'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?cs=srgb&dl=pexels-james-wheeler-417074.jpg&fm=jpg';
                              return ServiceCardProfile(
                                  productName: "rien", imageUrl: imageUrl);
                            },
                          ),
                        ),*/
            ],
          ),
        ),
      ),
    );
  }

  int calculateCrossAxisCount(BuildContext context) {
    // Calculate the number of columns based on screen width
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount =
        (screenWidth / 150).floor(); // Adjust 150 based on your item width

    return crossAxisCount > 1 ? crossAxisCount : 2; // Ensure at least 2 columns
  }

  Widget buildComment(
      String name, String avatar, String time, double rating, String comment) {
    return Card(
      elevation: 2.0,
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0), // Adding border radius
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 8.0,
          horizontal: 12.0,
        ), // Adjusting padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                CircleAvatar(
                  radius: 20.0, // Adjusting avatar size
                  backgroundImage: AssetImage(avatar),
                ),
                SizedBox(width: 8.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      name,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4.0),
                    Container(
                        width: MediaQuery.of(context).size.width * 0.9 - 90,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Text(
                              time,
                              style: TextStyle(fontSize: 12.0),
                            ),
                            Row(
                              children: [
                                SizedBox(
                                    width:
                                        8.0), // Adding space between time and ratings
                                buildRatingStars(rating),
                              ],
                            ),
                          ],
                        )),
                  ],
                )
              ],
            ),

            SizedBox(height: 8.0), // Adding space between time and rating

            Text(
              comment,
              style: TextStyle(fontSize: 14.0),
            ),
            SizedBox(height: 8.0), // Adding space between rating and comment
          ],
        ),
      ),
    );
  }

  Widget buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(
            Icons.star,
            color: Colors.orange,
            size: 16.0,
          );
        } else {
          return Icon(
            Icons.star_border,
            color: Colors.orange,
            size: 16.0,
          );
        }
      }),
    );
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
                          await postAvis(rating, commentController.text, ID);
                          await getReviews();
                          setState(() {
                            commentController.text = '';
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

  Future<void> postAvis(double rate, String comment, String id) async {
    String apiUrl = "https://app.aircub.ma/api/avis";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': authToken,
    };

    Map<String, dynamic> body = {
      "rate": rate.toStringAsFixed(0),
      "comment": comment,
      "prestataire_id": id,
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

      if (response.statusCode == 200 || response.statusCode == 201) {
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
}

class ServiceCardProfile extends StatelessWidget {
  final String productName;
  final String imageUrl;

  const ServiceCardProfile({
    Key? key,
    required this.productName,
    required this.imageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class Review {
  final int id;
  final int clientId;
  final int prestataireId;
  final String comment;
  final int rate;
  final String createdAt;
  final String updatedAt;
  final String client;
  final String img;

  Review({
    required this.id,
    required this.clientId,
    required this.prestataireId,
    required this.comment,
    required this.rate,
    required this.createdAt,
    required this.updatedAt,
    required this.client,
    required this.img,
  });
}
