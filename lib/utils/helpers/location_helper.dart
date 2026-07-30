import 'package:geocoding/geocoding.dart';

class APPLocationHelper {
  static Future<String> getAddressFromCoords(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String address = "";
        if (place.street != null && place.street!.isNotEmpty) address += "${place.street}, ";
        if (place.subLocality != null && place.subLocality!.isNotEmpty) address += "${place.subLocality}, ";
        if (place.locality != null && place.locality!.isNotEmpty) address += place.locality!;
        
        return address.isNotEmpty ? address : "Unknown Location";
      }
    } catch (e) {
      print("Geocoding error: $e");
    }
    return "Unknown Location";
  }
}
