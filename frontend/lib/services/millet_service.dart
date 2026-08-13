import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MilletService {
  late String baseUrl;

  MilletService() {
    baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5001';
  }

  Future<Map<String, dynamic>> registerMilletPlanting({
    required String token, // ← ADD THIS
    required String milletName,
    required String milletVariety,
    required String expectedHarvestDate,
    required double plotArea,
    String? state,
    XFile? plantingPhoto,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/millet/register-planting');

      print("REGISTER API: $uri");

      final request = http.MultipartRequest('POST', uri);

      // ← ADD AUTH HEADER
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['millet_name'] = milletName;
      request.fields['millet_variety'] = milletVariety;
      request.fields['expected_harvest_date'] = expectedHarvestDate;
      request.fields['plot_area'] = plotArea.toString();

      if (state != null && state.isNotEmpty) {
        request.fields['state'] = state;
      }

      if (plantingPhoto != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'planting_photo',
            plantingPhoto.path,
          ),
        );
      }

      print(request.fields);

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("STATUS: ${response.statusCode}");
      print(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(responseBody);
      } else {
        throw Exception(
          "Failed to register planting: ${response.statusCode} - $responseBody",
        );
      }
    } catch (e) {
      throw Exception("Error registering planting: $e");
    }
  }

  /// Get farmer's millet plantings
  Future<List<Map<String, dynamic>>> getMyPlantings({
    required String token,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/millet/my-plantings');
      final response = await http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final plantings = List<Map<String, dynamic>>.from(
          data['plantings'] ?? [],
        );
        return plantings;
      } else {
        throw Exception('Failed to fetch plantings');
      }
    } catch (e) {
      throw Exception('Error fetching plantings: $e');
    }
  }

  /// Calculate overproduction risk for registered plantings
  Future<Map<String, dynamic>> calculateOverproductionRisk({
    required String token,
    required String state,
    required String milletName,
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/millet/calculate-overproduction-risk',
      );
      final response = await http
          .post(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: json.encode({'state': state, 'millet_name': milletName}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200 || response.statusCode == 404) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to calculate risk');
      }
    } catch (e) {
      throw Exception('Error calculating risk: $e');
    }
  }

  /// Update planting status
  Future<Map<String, dynamic>> updatePlantingStatus({
    required String token,
    required String plantingId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/millet/update-planting/$plantingId');
      final response = await http
          .put(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: json.encode({'status': status}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update status');
      }
    } catch (e) {
      throw Exception('Error updating status: $e');
    }
  }
}
