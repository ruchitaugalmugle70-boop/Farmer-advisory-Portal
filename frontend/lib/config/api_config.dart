import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    String url = dotenv.env['API_BASE_URL'] ?? "http://localhost:5001";
    if (!kIsWeb && url.contains("localhost")) {
      return url.replaceAll("localhost", "10.0.2.2");
    }
    return url;
  }

  static String get mlBaseUrl {
    String url = dotenv.env['ML_BACKEND_URL'] ?? "http://localhost:5002";
    if (!kIsWeb && url.contains("localhost")) {
      return url.replaceAll("localhost", "10.0.2.2");
    }
    return url;
  }
}
