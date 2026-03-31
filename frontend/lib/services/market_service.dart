import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class MarketService {
  // Change if using real device

  Future<Map<String, dynamic>> getMarketPrices(
      String commodity, String state) async {
    final Uri url = Uri.parse("${ApiConfig.baseUrl}/market?commodity=$commodity");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load market data");
    }
  }
}
