import 'package:google_api_availability/google_api_availability.dart';

Future<bool> isGooglePlayServicesAvailable() async {
  /* try {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.packageName.contains('com.google.android.gms');
  } catch (e) {
    // Error occurred while fetching package info
    print('Error checking Google Play services availability: $e');
    return false;
  }
  try {
      errorString = await GoogleApiAvailability.instance.getErrorString();
    } on PlatformException {
      errorString = 'Not available on non Android devices';
    }
    */
  GooglePlayServicesAvailability availability = await GoogleApiAvailability
      .instance
      .checkGooglePlayServicesAvailability();
  return availability.value == 0;
}
