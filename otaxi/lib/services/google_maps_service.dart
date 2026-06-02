import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsService {
  // SECURITY WARNING: API Keys must be injected via build environment variables or flutter_dotenv.
  // Never commit raw API keys to source control.
  static const String _apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: 'YOUR_API_KEY_HERE');

  /// Autocomplete search for places
  static Future<List<Map<String, dynamic>>> autocompletePlaces(String query) async {
    if (query.isEmpty) return [];

    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$_apiKey');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return (data['predictions'] as List).map((p) => {
                'description': p['description'],
                'place_id': p['place_id'],
              }).toList();
        }
      }
    } catch (e) {
      print('Error in autocompletePlaces: $e');
    }
    return [];
  }

  /// Get LatLng from Place ID
  static Future<LatLng?> getPlaceDetails(String placeId) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry&key=$_apiKey');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          return LatLng(location['lat'], location['lng']);
        }
      }
    } catch (e) {
      print('Error in getPlaceDetails: $e');
    }
    return null;
  }

  /// Reverse Geocode (LatLng to Address String)
  static Future<String?> reverseGeocode(double lat, double lng) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$_apiKey');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'];
        }
      }
    } catch (e) {
      print('Error in reverseGeocode: $e');
    }
    return null;
  }
}
