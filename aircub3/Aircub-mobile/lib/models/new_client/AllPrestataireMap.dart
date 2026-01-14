import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:aircub/models/Client/Prestatire_card.dart';
import 'package:aircub/models/new_client/AllDemandesClient.dart';
import 'package:aircub/models/prestatire.dart';
import 'package:aircub/screens/profile_prestataire.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

class AllPrestataireMap extends StatefulWidget {
  @override
  _AllPrestataireMapState createState() => _AllPrestataireMapState();
}

class _AllPrestataireMapState extends State<AllPrestataireMap> {
  GoogleMapController? mapController;
  final LatLng latLng1 = LatLng(35.7596, -5.8330);

  Set<Marker> markers = Set();

  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/map-prestataire';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      List<dynamic> data = jsonDecode(response.body);

      //List<dynamic> data = responseData['data'];

      List<Future<Marker>> futures = data.map((item) async {
        double latitude = 0;
        double longitude = 0;
        if (item['coordinates'] != null) {
          Map<String, dynamic> coordinates = jsonDecode(item['coordinates']);

          if (coordinates['latitude'] != null &&
              coordinates['longitude'] != null) {
            latitude = double.parse(coordinates['latitude']);
            longitude = double.parse(coordinates['longitude']);
          }
        }
        List<dynamic> mediaList = item['media'] as List<dynamic>;
        print(mediaList);
        String avatarUrl =
            "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
        for (var media in mediaList) {
          if (media['collection_name'] == 'profile') {
            avatarUrl = media['original_url'];
            break;
          }
        }
        if (avatarUrl.contains(".pdf")) {
          print("catched");
          avatarUrl =
              "https://img.freepik.com/premium-vector/man-avatar-profile-picture-vector-illustration_268834-538.jpg";
        }
        print(LatLng(latitude, longitude));
        print(
          item['id'].toString(),
        );
        print(item['avis_avg_rate']);
        print(LatLng(latitude, longitude));
        return getCustomMarker(
          avatarUrl,
          LatLng(latitude, longitude),
          item['id'].toString(),
          double.parse(item['avis_avg_rate'] ?? '0').toStringAsFixed(1),
          context,
          (id) {
            print("clicked" + id);
          },
        );
      }).toList();
      markers = Set<Marker>.from(await Future.wait(futures));
      setState(() {});
    } else {
      print('Error: ${response.body}');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(" ${response.body}"),
        onDismiss: () {},
      ).show(context);
    }
  }

  @override
  void initState() {
    super.initState();
    updatePrestataire();
    getPrestataires();
    _loadLanguage();
  }

  Future<Marker> getCustomMarker(
    String imagePath,
    LatLng position,
    String id,
    String rating,
    BuildContext context,
    Function(String) onMarkerClicked,
  ) async {
    BitmapDescriptor customIcon =
        await getMarkerIcon(imagePath, Size(150, 150), id, rating);

    return Marker(
      markerId: MarkerId(id),
      position: position,
      icon: customIcon,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ProfilePrestataire(
                    userId: id,
                  )),
        );
      },
    );
  }

/*
  void addMarkers() async {
    final Marker marker = Marker(
        position: latLng3,
        markerId: MarkerId('2.8'),
        icon: await getMarkerIcon(
            "https://static.vecteezy.com/system/resources/previews/024/183/502/original/male-avatar-portrait-of-a-young-man-with-a-beard-illustration-of-male-character-in-modern-color-style-vector.jpg",
            Size(150.0, 150.0),
            '2.8',
            2.8));
    final Marker marker2 = Marker(
        position: latLng1,
        markerId: MarkerId('4.6'),
        icon: await getMarkerIcon(
            "https://static.vecteezy.com/system/resources/previews/024/183/502/original/male-avatar-portrait-of-a-young-man-with-a-beard-illustration-of-male-character-in-modern-color-style-vector.jpg",
            Size(150.0, 150.0),
            '4.6',
            4.6));
    final Marker marker3 = Marker(
        position: latLng2,
        markerId: MarkerId('3.2'),
        icon: await getMarkerIcon(
            "https://static.vecteezy.com/system/resources/thumbnails/024/183/525/small/avatar-of-a-man-portrait-of-a-young-guy-illustration-of-male-character-in-modern-color-style-vector.jpg",
            Size(150.0, 150.0),
            '3.2',
            3.2));
    final Marker marker4 = Marker(
      position: latLng3,
      markerId: MarkerId('2.8'),
      icon: await getMarkerIcon(
        "https://static.vecteezy.com/system/resources/previews/024/183/502/original/male-avatar-portrait-of-a-young-man-with-a-beard-illustration-of-male-character-in-modern-color-style-vector.jpg",
        Size(150.0, 150.0),
        '2.8',
        2.8,
      ),
    );
    markers.addAll([marker, marker2, marker3, marker4]);
    setState(() {});
  }
*/
  Future<BitmapDescriptor> getMarkerIcon(
    String imagePath,
    Size size,
    String id,
    String rating,
  ) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    final Radius radius = Radius.circular(size.width / 2);

    final Paint tagPaint = Paint()..color = Color(0xFF005187);
    final double tagWidth = 50.0;

    final Paint shadowPaint = Paint()..color = Color(0xFF005187).withAlpha(100);
    final double shadowWidth = 20.0;

    final Paint borderPaint = Paint()..color = Colors.white;
    final double borderWidth = 3.0;

    final double imageOffset = shadowWidth + borderWidth;

    // Add shadow circle
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0.0, 0.0, size.width, size.height),
        topLeft: radius,
        topRight: radius,
        bottomLeft: radius,
        bottomRight: radius,
      ),
      shadowPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(shadowWidth, shadowWidth, size.width - (shadowWidth * 2),
            size.height - (shadowWidth * 2)),
        topLeft: radius,
        topRight: radius,
        bottomLeft: radius,
        bottomRight: radius,
      ),
      borderPaint,
    );

    // Add tag circle
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(size.width - tagWidth, 0.0, tagWidth, tagWidth),
        topLeft: radius,
        topRight: radius,
        bottomLeft: radius,
        bottomRight: radius,
      ),
      tagPaint,
    );

    // Add tag text
    TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: rating,
      style: TextStyle(fontSize: 25.0, color: Colors.white),
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(size.width - tagWidth / 2 - textPainter.width / 2,
          tagWidth / 2 - textPainter.height / 2 - 5),
    );

    // Add star icon
    double starSize = 20.0;
    double starPadding = 5.0;

    Path getStarPath(Offset center, double radius, int numPoints) {
      double angleIncrement = math.pi / numPoints;
      double rotationOffset = -math.pi / 2;

      var path = Path();
      for (int i = 0; i < numPoints * 2; i++) {
        double r = (i.isEven) ? radius : radius / 2;
        double x =
            center.dx + r * math.cos(rotationOffset + angleIncrement * i);
        double y =
            center.dy + r * math.sin(rotationOffset + angleIncrement * i);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      return path;
    }

    Offset starCenter = Offset(size.width - starSize / 2 - 5, 42);
    canvas.drawPath(getStarPath(starCenter, starSize / 2 + 2, 5),
        Paint()..color = Colors.yellow);

    // Oval for the image
    Rect oval = Rect.fromLTWH(imageOffset, imageOffset,
        size.width - (imageOffset * 2), size.height - (imageOffset * 2));

    // Add path for oval image
    canvas.clipPath(Path()..addOval(oval));

    // Add image
    ui.Image image = await getImageFromUrl(imagePath);
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.fitWidth);

    // Convert canvas to image
    final ui.Image markerAsImage = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());

    // Convert image to bytes
    final ByteData? byteData =
        await markerAsImage.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  Future<ui.Image> getImageFromUrl(String imageUrl) async {
    /*imageUrl =
        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";*/
    try {
      final http.Response response = await http.get(Uri.parse(imageUrl));
      final Uint8List imageBytes = response.bodyBytes;

      final Completer<ui.Image> completer = Completer();

      ui.decodeImageFromList(imageBytes, (ui.Image img) {
        completer.complete(img);
      });
      return completer.future;
    } catch (e) {
      imageUrl =
          "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
      final http.Response response = await http.get(Uri.parse(imageUrl));
      final Uint8List imageBytes = response.bodyBytes;

      final Completer<ui.Image> completer = Completer();

      ui.decodeImageFromList(imageBytes, (ui.Image img) {
        completer.complete(img);
      });
      return completer.future;
    }
  }

  bool isLoading = true;

  List<Prestataire> demoPrestataires = [];
  List<Prestataire> FriltreddemoPrestataires = [];
  Future<void> getPrestataires() async {
    int page = 1; // Start with the first page

    do {
      try {
        final response = await http.get(
          Uri.parse('https://app.aircub.ma/api/Prestataire?page=$page'),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          if (data['data'] != null) {
            List<dynamic> prestatairesData = data['data'];

            FriltreddemoPrestataires.addAll(prestatairesData.map((prestataire) {
              List<dynamic> mediaList = prestataire['media'] as List<dynamic>;
              print(mediaList);
              /*   String avatarUrl =
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";

              for (var media in mediaList) {
                if (media['collection_name'] == 'gallery') {
                  avatarUrl = media['original_url'];
                  break;
                }
              }*/
              String avatarUrl =
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
              for (var media in mediaList) {
                if (media['collection_name'] == 'profile') {
                  avatarUrl = media['original_url'];
                  break;
                }
              }
              if (avatarUrl.contains(".pdf")) {
                print("catched");
                avatarUrl =
                    "https://img.freepik.com/premium-vector/man-avatar-profile-picture-vector-illustration_268834-538.jpg";
              }
              double latitude = 0;
              double longitude = 0;
              if (data['coordinates'] != null) {
                Map<String, dynamic> coordinates =
                    jsonDecode(data['coordinates']);

                if (coordinates['latitude'] != null &&
                    coordinates['longitude'] != null) {
                  latitude = double.parse(coordinates['latitude']);
                  longitude = double.parse(coordinates['longitude']);
                }
              }
              return Prestataire(
                description: prestataire['description'].toString(),
                Adress: prestataire['adresse'].toString(),
                lat: latitude,
                lont: longitude,
                title: prestataire['title'].toString(),
                cat: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_fr'].toString() != null
                    ? prestataire['specialite']['label_fr']
                        .toString()
                        .toString()
                    : 'N/A',
                catAR: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_ar'].toString() != null
                    ? prestataire['specialite']['label_ar']
                        .toString()
                        .toString()
                    : 'N/A',
                catEN: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_en'].toString() != null
                    ? prestataire['specialite']['label_en']
                        .toString()
                        .toString()
                    : 'N/A',
                city: prestataire['ville'] != null &&
                        prestataire['ville']['label_fr'].toString() != null
                    ? prestataire['ville']['label_fr'].toString().toString()
                    : 'N/A',
                cityAR: prestataire['ville'] != null &&
                        prestataire['ville']['label_ar'].toString() != null
                    ? prestataire['ville']['label_ar'].toString().toString()
                    : 'N/A',
                cityEN: prestataire['ville'] != null &&
                        prestataire['ville']['label_en'].toString() != null
                    ? prestataire['ville']['label_en'].toString().toString()
                    : 'N/A',
                diponiilite: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
                job: prestataire['metier'] != null &&
                        prestataire['metier']['label_fr'].toString() != null
                    ? prestataire['metier']['label_fr'].toString().toString()
                    : 'N/A',
                jobAR: prestataire['metier'] != null &&
                        prestataire['metier']['label_ar'].toString() != null
                    ? prestataire['metier']['label_ar'].toString().toString()
                    : 'N/A',
                jobEN: prestataire['metier'] != null &&
                        prestataire['metier']['label_en'].toString() != null
                    ? prestataire['metier']['label_en'].toString().toString()
                    : 'N/A',
                job_icon: avatarUrl,
                id: prestataire['id'].toString(),
                name: "${prestataire['firstname']} ${prestataire['lastname']}",
                avatarUrl: avatarUrl,
                rating:
                    double.parse((prestataire['avg_rating'] ?? 0).toString()),
                numberOfReviews: (prestataire['avis_count'] ?? 0),
                isAvailable: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
              );
            }).toList());
            setState(() {
              isLoading = false;
              demoPrestataires = FriltreddemoPrestataires;
            });
            page++;
          } else {
            setState(() {
              isLoading = false;
            });
            break;
          }
        } else {
          setState(() {
            isLoading = false;
          });
          print('Error 2 : ${response.statusCode}');
          break; // Stop the loop in case of an error
        }
      } catch (error) {
        setState(() {
          isLoading = false;
        });
        print('Error 1 : $error');
        break; // Stop the loop in case of an error
      }
    } while (page < 4); // Continue looping until there's no more data
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.0),
            bottomRight: Radius.circular(20.0),
          ),
        ),
        title: Text(
          translate("Carte des prestataires", AllArabic, AllEnglish),
        ),
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              mapController = controller;
            },
            initialCameraPosition: CameraPosition(
              target: latLng1,
              zoom: 12,
            ),
            markers: markers,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
                height: 190,
                padding: EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.0),
                  ),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Color(0xFF005187),
                          ),
                          SizedBox(width: 8),
                          Text(
                            translate('Prestataire Près Chez Vous :', AllArabic,
                                AllEnglish),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF005187)),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Container(
                          height: 130,
                          child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (int i = 0;
                                      i < demoPrestataires.length;
                                      i++)
                                    Prestatire_card(
                                      prestataire: demoPrestataires[i],
                                    )
                                ],
                              )))
                    ])),
          ),
        ],
      ),
    );
  }
}
