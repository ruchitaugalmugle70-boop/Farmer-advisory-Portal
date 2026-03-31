import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MLService {
  late String baseUrl;
  static const Duration timeout = Duration(seconds: 60);

  MLService() {
    // Use Flask backend URL to proxy ML requests
    baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5001';
    print('🔍 ML Service using API endpoint: $baseUrl/api/ml');
  }

  /// Fetch commodity data (demand, production, oversupply risk)
  Future<Map<String, dynamic>> getCommodityData({
    required String state,
    required String commodity,
    double acres = 1.0,
    String? harvestDate,
    String? season,
  }) async {
    try {
      final String url =
          '$baseUrl/api/ml/commodity-data'
          '?state=$state'
          '&commodity=$commodity'
          '&acres=$acres';

      print('📡 Calling ML endpoint: $url');
      final client = http.Client();

      final response = await client
          .get(Uri.parse(url))
          .timeout(
            timeout,
            onTimeout: () {
              print('❌ ML Backend timeout at $url after 60s');
              throw Exception(
                'ML Backend timeout - took more than 60s to respond',
              );
            },
          );

      if (response.statusCode == 200) {
        print('✅ Got response from ML backend: ${response.body}');
        client.close();
        return json.decode(response.body);
      } else {
        print('❌ ML backend returned status ${response.statusCode}');
        client.close();
        throw Exception(
          'Failed to fetch commodity data: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Error in getCommodityData: $e');
      throw Exception('Error fetching commodity data: $e');
    }
  }

  /// Predict yield based on weather parameters
  Future<Map<String, dynamic>> predictYield({
    required double temperature,
    required double rainfall,
    required double humidity,
  }) async {
    try {
      final String url =
          '$baseUrl/api/ml/predict-yield'
          '?temperature=$temperature'
          '&rainfall=$rainfall'
          '&humidity=$humidity';

      print('📡 Calling predict-yield endpoint: $url');
      final client = http.Client();

      final response = await client
          .get(Uri.parse(url))
          .timeout(
            timeout,
            onTimeout: () {
              print('❌ ML Backend timeout at $url after 60s');
              throw Exception('ML Backend timeout - took more than 60s');
            },
          );

      if (response.statusCode == 200) {
        print('✅ Got yield prediction response');
        client.close();
        return json.decode(response.body);
      } else {
        client.close();
        throw Exception('Failed to predict yield: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in predictYield: $e');
      throw Exception('Error predicting yield: $e');
    }
  }

  /// Get suitable crop recommendation based on soil and weather parameters
  Future<Map<String, dynamic>> predictSuitableCrop({
    required double temperature,
    required double humidity,
    required double rainfall,
    double ph = 6.5,
    int nitrogen = 50,
    int phosphorus = 50,
    int potassium = 50,
  }) async {
    try {
      final String url =
          '$baseUrl/api/ml/predict-suitable-crop'
          '?temperature=$temperature'
          '&humidity=$humidity'
          '&rainfall=$rainfall'
          '&ph=$ph'
          '&N=$nitrogen'
          '&P=$phosphorus'
          '&K=$potassium';

      print('📡 Calling predict-suitable-crop endpoint: $url');
      final client = http.Client();

      final response = await client
          .get(Uri.parse(url))
          .timeout(
            timeout,
            onTimeout: () {
              print('❌ ML Backend timeout at $url after 60s');
              throw Exception('ML Backend timeout - took more than 60s');
            },
          );

      if (response.statusCode == 200) {
        print('✅ Got crop recommendation response');
        client.close();
        return json.decode(response.body);
      } else {
        client.close();
        throw Exception('Failed to predict crop: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in predictSuitableCrop: $e');
      throw Exception('Error predicting crop: $e');
    }
  }

  /// Check if a crop is suitable for given weather conditions
  Future<Map<String, dynamic>> checkSuitability({
    required double temperature,
    required double rainfall,
    required double humidity,
    required String crop,
  }) async {
    try {
      final String url =
          '$baseUrl/api/ml/check-suitability'
          '?temperature=$temperature'
          '&rainfall=$rainfall'
          '&humidity=$humidity'
          '&crop=$crop';

      print('📡 Calling check-suitability endpoint: $url');
      final client = http.Client();

      final response = await client
          .get(Uri.parse(url))
          .timeout(
            timeout,
            onTimeout: () {
              print('❌ ML Backend timeout at $url after 60s');
              throw Exception('ML Backend timeout - took more than 60s');
            },
          );

      if (response.statusCode == 200) {
        print('✅ Got suitability check response');
        client.close();
        return json.decode(response.body);
      } else {
        client.close();
        throw Exception('Failed to check suitability: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in checkSuitability: $e');
      throw Exception('Error checking suitability: $e');
    }
  }
}
