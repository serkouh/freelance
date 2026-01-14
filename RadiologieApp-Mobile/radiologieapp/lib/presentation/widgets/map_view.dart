import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/core/constants/sheet_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:radiologieapp/presentation/screens/remplacant/offer_remp_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, dynamic>> datas = [
  {
    'id': '1',
    'globalKey': GlobalKey(),
    'position': const LatLng(48.864716, 2.349014),
    'widget': const CustomMarker(price: 1071),
  },
  {
    'id': '2',
    'globalKey': GlobalKey(),
    'position': const LatLng(48.844716, 2.339014),
    'widget': const CustomMarker(price: 920),
  },
  {
    'id': '3',
    'globalKey': GlobalKey(),
    'position': const LatLng(48.884716, 2.335014),
    'widget': const CustomMarker(price: 1313),
  },
];

class MapView extends StatefulWidget {
  MapView({super.key});
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  /// the controller of the map
  final Completer<GoogleMapController> _mapController = Completer();

  /// markers List
  List<Marker> _markers = [];
  bool auth = false;

  /// isLoaded
  bool _isLoaded = false;

  /// the style of the map
  late String _mapStyleString;
  List<Job> jobs = [];

  Future<void> fetchJobs() async {
    try {
      final response = await http.get(Uri.parse('$apiurl/Offre/Jobs'));

      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          jobs = jobsData.map((job) => Job.fromJson(job)).toList();
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _onBuildCompleted(jobs);
        });
        print('Jobs fetched: ${jobs.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs 6: $e');
    }
  }

  @override
  void initState() {
    // fetchJobs();

    rootBundle.loadString('assets/data/map_styles.json').then((string) {
      _mapStyleString = string;
    });

    super.initState();
    isauth();
  }

  isauth() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String localId = prefs.getString('token') ?? '';
    if (localId.length > 5) {
      auth = true;
    } else {
      auth = false;
    }
  }

  @override
  void dispose() {
    _mapController.future.then((value) {
      value.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      padding: EdgeInsets.only(
        bottom: (MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top) *
            MIN_HEIGHT,
      ),
      myLocationEnabled: true,
      zoomControlsEnabled: false,
      initialCameraPosition: const CameraPosition(
        target: LatLng(48.864716, 2.349014), // France
        zoom: 13.0,
      ),
      compassEnabled: false,
      onMapCreated: (GoogleMapController controller) {
        _mapController.complete(controller);
        _mapController.future.then((value) {
          value.setMapStyle(_mapStyleString);
        });
        fetchJobs();
      },
      onCameraMoveStarted: () {},
      onCameraIdle: () {},
      // get map center
      onCameraMove: (CameraPosition position) {},

      /// markers
      markers: _markers.toSet(),
    )
        /*  : ListView(
            children: [
              for (int i = 0; i < jobs.length; i++)
                Transform.translate(
                  offset: Offset(
                    -MediaQuery.of(context).size.width * 2,
                    -MediaQuery.of(context).size.height * 2,
                  ),
                  child: RepaintBoundary(
                    key: jobs[i].key,
                    child: CustomMarker(price: jobs[i].salary),
                  ),
                )
            ],
          )*/
        ;
  }

  Future<void> _onBuildCompleted(List<Job> jobs) async {
    List<Marker> markers = await Future.wait(
      jobs.map((job) => _generateMarker(job)),
    );

    setState(() {
      _markers = markers;
    });
  }

  Future<Marker> _generateMarker(Job job) async {
    // Create a PictureRecorder and Canvas
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final size = Size(120, 120);

    CustomMarkerPainter painter = CustomMarkerPainter(
        auth ? job.salary.toStringAsFixed(0) + " €" : job.title.toString());
    painter.paint(canvas, size);

    final ui.Image image = await recorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    return Marker(
      markerId: MarkerId(job.id.toString()),
      position: LatLng(
        job.lontitude,
        job.latitude,
      ),
      icon: BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List()),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => OfferRempDetailScreen(
                    auth: auth,
                    job: job,
                  )),
        );
      },
    );
  }
}

class CustomMarker extends StatelessWidget {
  const CustomMarker({
    super.key,
    required this.price,
  });

  final double price;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.primaryWhite,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryLightGray,
                  borderRadius: BorderRadius.circular(999),
                ),
                width: 70,
                height: 70,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      '$price €',
                      style: const TextStyle(
                        color: AppColors.primaryBlack,
                        fontSize: FontSizes.sm,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    // par jour
                    const Text(
                      'par jour',
                      style: TextStyle(
                        color: AppColors.primaryBlack,
                        fontSize: FontSizes.xxs,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -1),
            child: Transform.scale(
              scale: 6,
              child: const Icon(
                Icons.arrow_drop_down,
                color: AppColors.primaryWhite,
                size: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomMarkerPainter extends CustomPainter {
  final String text;

  CustomMarkerPainter(this.text);

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate the radius for the circle
    double radius = size.width * 0.5; // Double the size

    // Draw circular background with a smooth border
    Paint backgroundPaint = Paint()
      ..color = AppColors.primaryGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), radius, backgroundPaint);

    // Draw circular border (optional for better appearance)
    Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0; // Increase border thickness for larger size
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), radius, borderPaint);

    // Draw text in the center
    TextSpan span = TextSpan(
      text: text /*+ " € \n par jour"*/,
      style: TextStyle(
        color: Colors.white,
        fontSize: 25, // Double the font size for larger size
        fontWeight: FontWeight.bold,
      ),
    );
    TextPainter tp = TextPainter(
      text: span,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas,
        Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
