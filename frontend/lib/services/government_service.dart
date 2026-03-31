import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class GovernmentService {
  // ================= FARMER =================

  Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/api/government/stats"),
    );

    if (response.body.isEmpty) return {};
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getFarmers({String? district}) async {
    String url = "${ApiConfig.baseUrl}/api/government/farmers";

    if (district != null && district.isNotEmpty) {
      url += "?district=$district";
    }

    final response = await http.get(Uri.parse(url));

    if (response.body.isEmpty) return [];
    return jsonDecode(response.body);
  }

  Future<void> approveFarmer(String farmerId) async {
    await http.put(
      Uri.parse("${ApiConfig.baseUrl}/api/government/approve/$farmerId"),
    );
  }

  Future<void> rejectFarmer(String farmerId) async {
    await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/api/government/reject/$farmerId"),
    );
  }

  // ================= SUBSIDY =================

  Future<List<dynamic>> getSubsidyRequests() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/api/government/subsidy"),
    );

    if (response.body.isEmpty) return [];
    return jsonDecode(response.body);
  }

  Future<void> approveSubsidy(String id) async {
    await http.put(
      Uri.parse("${ApiConfig.baseUrl}/api/government/subsidy/approve/$id"),
    );
  }

  Future<void> rejectSubsidy(String id) async {
    await http.put(
      Uri.parse("${ApiConfig.baseUrl}/api/government/subsidy/reject/$id"),
    );
  }
}
