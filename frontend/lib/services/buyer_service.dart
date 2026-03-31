import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class BuyerService {
  static String get baseUrl => "${ApiConfig.baseUrl}/api/buyer";

  // ================= REGISTER =================
  Future<Map<String, dynamic>> register(
      String name, String region, String phone, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "region": region,
        "phone": phone,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  // ================= LOGIN =================
  Future<Map<String, dynamic>> login(String phone, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "phone": phone,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  // ================= MARKETPLACE =================
  static Future<List<dynamic>> getMarketplace({
    String? milletName,
    String? milletVariety,
  }) async {
    String url = "$baseUrl/marketplace";

    Map<String, String> params = {};

    if (milletName != null && milletName.isNotEmpty) {
      params["millet_name"] = milletName;
    }

    if (milletVariety != null && milletVariety.isNotEmpty) {
      params["millet_variety"] = milletVariety;
    }

    if (params.isNotEmpty) {
      final queryString = Uri(queryParameters: params).query;
      url = "$url?$queryString";
    }

    final response = await http.get(Uri.parse(url));
    return jsonDecode(response.body);
  }

  // ================= BUY MILLET =================
  static Future<Map<String, dynamic>> buyMillet(
      String token, String id, int quantity) async {
    final response = await http.post(
      Uri.parse("$baseUrl/buy-millet/$id"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode({"quantity": quantity}),
    );

    return jsonDecode(response.body);
  }
}
