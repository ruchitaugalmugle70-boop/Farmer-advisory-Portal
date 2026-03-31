import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class CropService {
  Future<Map<String, dynamic>> checkBeforePlant({
    required String cropName,
    required String region,
    String? acres,
    String? expectedHarvestDate,
    String? season,
  }) async {
    final queryParams = {
      "state": region,
      "commodity": cropName,
      if (acres != null && acres.isNotEmpty) "acres": acres,
      if (expectedHarvestDate != null && expectedHarvestDate.isNotEmpty)
        "harvest_date": expectedHarvestDate,
      if (season != null && season.isNotEmpty) "season": season,
    };

    // Updated to use new real-time risk endpoint
    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/api/risk/calculate-risk",
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Transform the response to match the old format for backward compatibility
        return {
          "predicted_production_tons":
              data["production_breakdown"]["total_production_tons"] ?? 0,
          "predicted_demand_tons": data["demand_tons"] ?? 0,
          "risk_level": data["risk_analysis"]["risk_level"] ?? "UNKNOWN",
          "surplus_percentage":
              data["risk_analysis"]["surplus_percentage"] ?? 0,
          "ratio": data["risk_analysis"]["ratio"] ?? 0,
          "farmer_registrations": data["farmer_registrations"] ?? {},
          "baseline_production":
              data["production_breakdown"]["baseline_tons"] ?? 0,
          "farmer_production":
              data["production_breakdown"]["farmer_registered_tons"] ?? 0,
        };
      } else {
        return {"error": "Failed to fetch AI prediction"};
      }
    } catch (e) {
      return {"error": "Connection error: $e"};
    }
  }

  Future<Map<String, dynamic>> getSuggestedCrops({
    required String state,
    required String commodity,
    required String season,
    required String riskLevel,
  }) async {
    final queryParams = {
      "state": state,
      "commodity": commodity,
      "season": season,
      "risk_level": riskLevel,
    };

    final uri = Uri.parse(
      "${ApiConfig.mlBaseUrl}/api/crop-suggestion/suggest-alternatives",
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "suggestions": data["suggestions"] ?? [],
          "message": data["message"] ?? "",
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          "success": false,
          "suggestions": [],
          "message": error["error"] ?? "Failed to get suggestions",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "suggestions": [],
        "message": "Connection error: $e",
      };
    }
  }

  Future<Map<String, dynamic>> getAvailableCrops({
    required String state,
    required String season,
  }) async {
    final queryParams = {"state": state, "season": season};

    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/api/crop-suggestion/available-crops",
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "crops": data["crops"] ?? [],
          "total": data["total"] ?? 0,
        };
      } else {
        return {"success": false, "crops": [], "total": 0};
      }
    } catch (e) {
      return {"success": false, "crops": [], "total": 0};
    }
  }
}
