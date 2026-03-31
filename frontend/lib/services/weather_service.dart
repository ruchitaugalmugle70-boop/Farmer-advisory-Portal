import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class WeatherService {
  Future<Map<String, dynamic>?> getWeather(String region) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/crop/weather/$region"),
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
