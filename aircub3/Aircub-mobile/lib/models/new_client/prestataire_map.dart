import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:aircub/models/new_client/offers_UI.dart';
import 'package:aircub/models/new_client/service_model.dart';
import 'package:aircub/screens/profile_prestataire.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../prestatire.dart';

class MapPage extends StatefulWidget {
  final String id;

  const MapPage(this.id);

  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? mapController;
  final LatLng latLng1 = LatLng(35.7596, -5.8330);
  final LatLng latLng2 = LatLng(35.7596, -5.8330);
  final LatLng latLng3 = LatLng(35.7596, -5.8330);
  final LatLng newMarkerLatLng = LatLng(35.7596, -5.8330);
  ServiceData? mydata;
  Set<Marker> markers = Set();
  List<int> ids = [];
  Future<void> updatePrestataire() async {
    print(widget.id);
    String apiUrl = 'https://app.aircub.ma/api/Prestations/${widget.id}';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      List<dynamic> data = jsonDecode(response.body)["candidatures"];

      List<Future<Marker>> futures = data.map((item) async {
        List<dynamic> mediaList = item['prestataire']['media'] as List<dynamic>;
        String avatarUrl =
            "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
        for (var media in mediaList) {
          if (media['collection_name'] == 'profile') {
            avatarUrl = media['original_url'];
            break;
          }
        }
        if (avatarUrl.contains(".pdf")) {
          avatarUrl =
              "https://img.freepik.com/premium-vector/man-avatar-profile-picture-vector-illustration_268834-538.jpg";
        }
        double latitude = 0;
        double longitude = 0;
        if (item['prestataire']['coordinates'] != null) {
          Map<String, dynamic> coordinates =
              jsonDecode(item['prestataire']['coordinates']);

          if (coordinates['latitude'] != null &&
              coordinates['longitude'] != null) {
            latitude = double.parse(coordinates['latitude']);
            longitude = double.parse(coordinates['longitude']);
          }
        }
        print(latitude);
        print(longitude);

        demoPrestataires = [];
        demoPrestataires.add(Prestataire(
          description: item['prestataire']['description'].toString(),
          Adress: item['prestataire']['adresse'].toString(),
          lat: latitude,
          lont: longitude,
          title: item['prestataire']['title'].toString(),
          cat: item['prestataire']['specialite'] != null &&
                  item['prestataire']['specialite']['label_fr'] != null
              ? item['prestataire']['specialite']['label_fr']
                  .toString()
                  .toString()
              : 'N/A',
          catAR: item['prestataire']['specialite'] != null &&
                  item['prestataire']['specialite']['label_ar'] != null
              ? item['prestataire']['specialite']['label_ar']
                  .toString()
                  .toString()
              : 'N/A',
          catEN: item['prestataire']['specialite'] != null &&
                  item['prestataire']['specialite']['label_en'] != null
              ? item['prestataire']['specialite']['label_en']
                  .toString()
                  .toString()
              : 'N/A',
          city: item['prestataire']['ville'] != null &&
                  item['prestataire']['ville']['label_fr'] != null
              ? item['prestataire']['ville']['label_fr'].toString().toString()
              : 'N/A',
          cityAR: item['prestataire']['ville'] != null &&
                  item['prestataire']['ville']['label_ar'] != null
              ? item['prestataire']['ville']['label_ar'].toString().toString()
              : 'N/A',
          cityEN: item['prestataire']['ville'] != null &&
                  item['prestataire']['ville']['label_en'] != null
              ? item['prestataire']['ville']['label_en'].toString().toString()
              : 'N/A',
          diponiilite: item['prestataire']['price_total'].toString(),
          job: item['prestataire']['metier'] != null &&
                  item['prestataire']['metier']['label_fr'] != null
              ? item['prestataire']['metier']['label_fr'].toString().toString()
              : 'N/A',
          jobAR: item['prestataire']['metier'] != null &&
                  item['prestataire']['metier']['label_ar'] != null
              ? item['prestataire']['metier']['label_ar'].toString().toString()
              : 'N/A',
          jobEN: item['prestataire']['metier'] != null &&
                  item['prestataire']['metier']['label_en'] != null
              ? item['prestataire']['metier']['label_en'].toString().toString()
              : 'N/A',
          job_icon: avatarUrl,
          id: item['prestataire']['id'].toString(),
          name:
              "${item['prestataire']['firstname']} ${item['prestataire']['lastname']}",
          avatarUrl: avatarUrl,
          rating: double.parse(
              (item['prestataire']['avis_avg_rate'] ?? '0').toString()),
          numberOfReviews:
              int.parse((item['prestataire']['avis_count'] ?? '0').toString()),
          isAvailable: item['prestataire']['availability'].toString() != "null"
              ? item['prestataire']['availability'].toString()
              : "",
        ));

        return getCustomMarker(
          avatarUrl,
          LatLng(latitude, longitude),
          item['prestataire']['id'].toString(),
          double.parse(item['prestataire']['avis_avg_rate'] ?? '0')
              .toStringAsFixed(1),
          context,
          (id) {
            print("clicked" + id);
          },
        );
      }).toList();
      print(futures.length);

      saveJsonToFile(jsonDecode(response.body));
      mydata = ServiceData.fromJson(jsonDecode(response.body));

      Set<Marker> filteredMarkers =
          Set<Marker>.from(await Future.wait(futures));

      markers = filteredMarkers.where((marker) {
        return demoPrestataires.any(
            (cassPrestataire) => cassPrestataire.id == marker.markerId.value);
      }).toSet();
      setState(() {});
      if (markers.isNotEmpty && mapController != null) {
        Marker firstMarker = markers.first; // Get the first marker
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            firstMarker.position, // Use the position of the first marker
            13,
          ),
        );
      }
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
    // getPrestataires();
  }

  void saveJsonToFile(String jsonText) async {
    print("]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]");
    final File file = File('C:/Users/bderr/Downloads/json_data.txt');
    await file.writeAsString(jsonText);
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
                        prestataire['specialite']['label_fr'] != null
                    ? prestataire['specialite']['label_fr']
                        .toString()
                        .toString()
                    : 'N/A',
                catAR: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_ar'] != null
                    ? prestataire['specialite']['label_ar']
                        .toString()
                        .toString()
                    : 'N/A',
                catEN: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_en'] != null
                    ? prestataire['specialite']['label_en']
                        .toString()
                        .toString()
                    : 'N/A',
                city: prestataire['ville'] != null &&
                        prestataire['ville']['label_fr'] != null
                    ? prestataire['ville']['label_fr'].toString().toString()
                    : 'N/A',
                cityAR: prestataire['ville'] != null &&
                        prestataire['ville']['label_ar'] != null
                    ? prestataire['ville']['label_ar'].toString().toString()
                    : 'N/A',
                cityEN: prestataire['ville'] != null &&
                        prestataire['ville']['label_en'] != null
                    ? prestataire['ville']['label_en'].toString().toString()
                    : 'N/A',
                diponiilite: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
                job: prestataire['metier'] != null &&
                        prestataire['metier']['label_fr'] != null
                    ? prestataire['metier']['label_fr'].toString().toString()
                    : 'N/A',
                jobAR: prestataire['metier'] != null &&
                        prestataire['metier']['label_ar'] != null
                    ? prestataire['metier']['label_ar'].toString()
                    : 'N/A',
                jobEN: prestataire['metier'] != null &&
                        prestataire['metier']['label_en'] != null
                    ? prestataire['metier']['label_en'].toString().toString()
                    : 'N/A',
                job_icon: avatarUrl,
                id: prestataire['id'].toString(),
                name: "${prestataire['firstname']} ${prestataire['lastname']}",
                avatarUrl: avatarUrl,
                rating: 0.0,
                numberOfReviews: 0,
                isAvailable: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
              );
            }).toList());
            setState(() {
              FriltreddemoPrestataires.removeWhere((element) =>
                  ids.contains(int.parse(element.id.toString())) == false);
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
          print('Error 2 : ${response.body}');
          break; // Stop the loop in case of an error
        }
      } catch (error) {
        setState(() {
          isLoading = false;
        });
        print('Error 1 : $error');
        break; // Stop the loop in case of an error
      }
    } while (page < 2);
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
  void initState() {
    super.initState();
    _loadLanguage();
    updatePrestataire();
  }

  void addMarkers() async {
    /* final Marker marker = Marker(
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
            3.2));*/

    setState(() {});
  }

  Future<BitmapDescriptor> getMarkerIcon(
    String imagePath,
    Size size,
    String id,
    String rating,
  ) async {
    print("+++++++++++++++++++++++++++++++++++++++");
    print(imagePath);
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
      text: id,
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
    final http.Response response = await http.get(Uri.parse(imageUrl));
    final Uint8List imageBytes = response.bodyBytes;

    final Completer<ui.Image> completer = Completer();

    ui.decodeImageFromList(imageBytes, (ui.Image img) {
      completer.complete(img);
    });

    return completer.future;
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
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
                icon: const Icon(Icons.arrow_back, color: Color(0xFF005187)),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.repeat, color: Colors.transparent),
                  onPressed: () {},
                ),
              ],
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: GoogleMap(
                      onMapCreated: (GoogleMapController controller) {
                        mapController = controller;
                        // Check if markers are not empty and animate the camera to the first marker
                        if (markers.isNotEmpty) {
                          Marker firstMarker =
                              markers.first; // Get the first marker
                          controller.animateCamera(
                            CameraUpdate.newLatLngZoom(
                              firstMarker
                                  .position, // Use the position of the first marker
                              13,
                            ),
                          );
                        }
                      },
                      initialCameraPosition: CameraPosition(
                        target: latLng1,
                        zoom: 12,
                      ),
                      onTap: (_) {},
                      markers: markers,
                      gestureRecognizers: <Factory<
                          OneSequenceGestureRecognizer>>{
                        Factory<OneSequenceGestureRecognizer>(
                          () => EagerGestureRecognizer(),
                        ),
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    //  height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20.0),
                        topRight: Radius.circular(20.0),
                      ),
                      /*  border: Border(
                  top: BorderSide(
                    color: Color(0xFF005187), // Color of the top border
                    width: 2.0, // Width of the top border
                  ),
                  right: BorderSide(
                    color: Color(0xFF005187), // Color of the top border
                    width: 2.0, // Width of the top border
                  ),
                  left: BorderSide(
                    color: Color(0xFF005187), // Color of the top border
                    width: 2.0, // Width of the top border
                  ),
                  bottom: BorderSide(
                    color: Color(0xFF005187), // Color of the top border
                    width: 2.0, // Width of the top border
                  ),
                )*/
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                            child: Container(
                          width: MediaQuery.of(context).size.width,
                          padding: EdgeInsets.only(right: 16, left: 16),
                          child: Text(
                            translate("Prestation de", AllArabic, AllEnglish) +
                                " " +
                                (mydata != null ? mydata!.title : ''),
                            style: TextStyle(
                              color: Color(0xFF043b5c), // Flipped color
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              letterSpacing:
                                  1.0, // Add more space between letters
                              height: 1.5, // Add more space between lines
                            ),
                            softWrap: true,
                          ),
                        )),
                        SizedBox(
                          height: 15,
                        ),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Color(0xFF005187),
                                width: 2), // Border color and width
                            borderRadius:
                                BorderRadius.circular(12.0), // Border radius
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomInfoRow(
                                icon: Icons.calendar_today,
                                text: mydata != null
                                    ? '${mydata!.date} - ${mydata!.time.substring(0, 5)}'
                                    : '',
                              ),
                              CustomInfoRow(
                                icon: Icons.timer,
                                text: mydata != null
                                    ? '${mydata!.duree} h ${translate('de service', AllArabic, AllEnglish)}'
                                    : '',
                              ),
                              CustomInfoRow(
                                icon: Icons.phone_android,
                                text:
                                    '${translate("Téléphone", AllArabic, AllEnglish)}: ${mydata != null ? mydata!.type : ''}',
                              ),
                              CustomInfoRow(
                                icon: Icons.location_on,
                                text: mydata != null ? mydata!.address : '',
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () async {
                            _showDetailsDialog(mydata!);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                translate(
                                    "Voir les détails", AllArabic, AllEnglish),
                                style: TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    child: Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width *
                            0.9, // Width of the Divider
                        child: Divider(
                          height: 10,
                          thickness: 1,
                          color: Color(0xFF005187),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                      ),
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          translate('Vos offres', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Color(0xFF043b5c), // Flipped color
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing:
                                1.0, // Add more space between letters
                            height: 1.5, // Add more space between lines
                          ),
                          softWrap: true,
                        ),
                      ),
                      mydata != null
                          ? mydata!.offers.isNotEmpty
                              ? ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: mydata!.offers.length,
                                  itemBuilder: (context, index) {
                                    return OfferItem(
                                      city: mydata!.city,
                                      cityAR: mydata!.cityAR,
                                      cityEN: mydata!.cityEN,
                                      spec: mydata!.spec,
                                      specAR: mydata!.specAR,
                                      specEN: mydata!.specEN,
                                      heur: mydata!.time,
                                      offer: mydata!.offers[index],
                                      date: mydata!.date,
                                      image: mydata!.imgs.isNotEmpty
                                          ? mydata!.imgs[0]
                                          : '',
                                      nbr: mydata!.duree,
                                      titre: mydata!.title,
                                    );
                                  },
                                )
                              : Container(
                                  margin: EdgeInsets.only(top: 40, bottom: 40),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons
                                              .warning, // Choose the appropriate icon
                                          color: Color(
                                              0xFF005187), // Make the icon blue
                                        ),
                                        SizedBox(
                                            width:
                                                5), // Add some space between the icon and text
                                        Text(
                                          translate(
                                              "Vous n'avez aucune offre !",
                                              AllArabic,
                                              AllEnglish),
                                          style: TextStyle(
                                            color: Color(
                                                0xFF005187), // Make the text blue
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                          : SizedBox(),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ],
              ),
            )));
  }

  void _showDetailsDialog(ServiceData prestation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 20,
              ),
              Text(
                translate('Prestation Details', AllArabic, AllEnglish),
                style: TextStyle(color: Color(0xFF005187), fontSize: 16),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(Icons.article_outlined,
                  translate('Titre', AllArabic, AllEnglish), prestation.title),
              Divider(),
              _buildDetailRow(
                  Icons.description_outlined,
                  translate('Description', AllArabic, AllEnglish),
                  prestation.description),
              Divider(),
              _buildDetailRow(Icons.location_city_outlined,
                  translate('Ville', AllArabic, AllEnglish), prestation.city),
              Divider(),
              _buildDetailRow(
                  Icons.location_on_outlined,
                  translate('Adresse', AllArabic, AllEnglish),
                  prestation.address),
              Divider(),
              _buildDetailRow(
                  Icons.category_outlined,
                  translate('Catégories', AllArabic, AllEnglish),
                  prestation.spec),
              Divider(),
              _buildDetailRow(
                  Icons.phone_android,
                  translate('Telephone', AllArabic, AllEnglish),
                  prestation.type),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFF005187), size: 16), // Reduced icon size
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14), // Smaller text size
                ),
                SizedBox(height: 2),
                Text(
                  value.toString(),
                  style: TextStyle(fontSize: 14), // Smaller text size
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
/*  ServiceData PageData;
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      String? authToken =
                          "Bearer " + prefs.getString('authToken').toString();
                      final response = await http.get(
                        Uri.parse(
                            'https://app.aircub.ma/api/Prestations/${widget.parameter1}'),
                        headers: {
                          'Content-Type': 'application/json',
                          'Authorization': authToken,
                        },
                      );
                      if (response.statusCode == 200 ||
                          response.statusCode == 201) {
                        List<Offer> offers = [];
                        final respon = await http.get(
                          Uri.parse(
                              'https://app.aircub.ma/api/Candidatures-By-prestation/${widget.parameter1}'),
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': authToken,
                          },
                        );
                        if (respon.statusCode == 200 ||
                            respon.statusCode == 201) {
                          offers = json
                              .decode(respon.body)
                              .map<Offer>(
                                  (offerJson) => Offer.fromJson(offerJson))
                              .toList()
                              .cast<Offer>();
                        }
                        Map<String, dynamic> responseData =
                            json.decode(response.body);
                        List<String> originalUrls = responseData['media']
                            .map<String>(
                                (media) => media['original_url'].toString())
                            .toList()
                            .cast<String>(); // Change here
                        PageData = ServiceData(
                          username: responseData['client_id'].toString(),
                          city: responseData['ville'] != null &&
                                  responseData['ville']['label_fr'] != null
                              ? responseData['ville']['label_fr'].toString()
                              : 'N/A',
                          cityAR: responseData['ville'] != null &&
                                  responseData['ville']['label_ar'] != null
                              ? responseData['ville']['label_ar'].toString()
                              : 'N/A',
                          cityEN: responseData['ville'] != null &&
                                  responseData['ville']['label_en'] != null
                              ? responseData['ville']['label_en'].toString()
                              : 'N/A',
                          date: responseData['date'],
                          time: responseData['hour'],
                          duree: responseData['nbr'].toString(),
                          description: responseData['description'],
                          title: responseData['title'],
                          address: responseData['adresse'],
                          type: responseData['categorie']['label_fr'],
                          imgs: originalUrls,
                          offers: offers,
                          spec: responseData['categorie'] != null &&
                                  responseData['categorie']['label_fr'] != null
                              ? responseData['categorie']['label_fr'].toString()
                              : 'N/A',
                          specAR: responseData['categorie'] != null &&
                                  responseData['categorie']['label_ar'] != null
                              ? responseData['categorie']['label_ar'].toString()
                              : 'N/A',
                          specEN: responseData['categorie'] != null &&
                                  responseData['categorie']['label_en'] != null
                              ? responseData['categorie']['label_en'].toString()
                              : 'N/A',
                        );
                        setState(() {});
                      } else {
                        throw Exception('Failed to load service data');
                      }

                      /* Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => MyTabPage()),
                      );*/
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ServicePage(
                                  data: PageData,
                                )),
                      );*/

class CustomInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const CustomInfoRow({
    Key? key,
    required this.icon,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: Color(0xFF005187),
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                //fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
