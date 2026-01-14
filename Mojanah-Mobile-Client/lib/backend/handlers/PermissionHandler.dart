
/*
Future<LatLng> getUserLocation(BuildContext context) async {
  bool serviceEnabled;
  LocationPermission permission;

  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    showLocationErrorSnackbar(context, "Location services are disabled.");
    return LatLng(0, 0);
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return await showLocationPermissionDialog(context);
  }

  return await _getCurrentUserLocation();
}

Future<LatLng> _getCurrentUserLocation() async {
  try {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    if (position != null) {
      return LatLng(position.latitude, position.longitude);
    }
  } catch (e) {
    print("Error getting user location: $e");
  }
  return LatLng(0, 0);
}

Future<LatLng> showLocationPermissionDialog(BuildContext context) async {
  Completer<LatLng> completer = Completer();
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        content: Container(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on,
                size: 50,
                color: Colors.blue,
              ),
              SizedBox(height: 16),
              Text(
                'Pour suivre votre position et proposer les chauffeurs les plus proches, autorisez Mojanah à suivre votre position en permanence.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 16),
              Text(
                "Mojanah suit votre position même lorsque l'application est fermée pour toujours maintenir les informations à jour pour les chauffeurs autour de vous.",
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              completer.complete(LatLng(0, 0));
            },
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              PermissionStatus status =
                  await _requestLocationPermission(context);
              if (status != PermissionStatus.denied &&
                  status != PermissionStatus.permanentlyDenied) {
                LatLng location = await _getCurrentUserLocation();
                showAllTimePermissionDialog(context);

                completer.complete(location);
              } else {
                completer.complete(LatLng(0, 0));
              }
            },
            child: Text('Autoriser'),
          ),
        ],
      );
    },
  );
  return completer.future;
}

Future<PermissionStatus> _requestLocationPermission(
    BuildContext context) async {
  PermissionStatus status = await Permission.location.request();

  showAllTimePermissionDialog(context);

  return status;
}

void showAllTimePermissionDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        content: Container(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/icons/dahiol.png',
                height: 150,
                width: 150,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 16),
              Text(
                'Update location setting',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 16),
              Text(
                "Allow us to access your location all the time so we can keep recommending close drivers",
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Refuser'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: Text('Autoriser'),
          ),
        ],
      );
    },
  );
}

void showLocationErrorSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
    ),
  );
}
*/