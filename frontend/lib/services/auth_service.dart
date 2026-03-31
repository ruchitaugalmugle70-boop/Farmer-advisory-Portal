import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AuthService {
  //////////////////////////////////////////////////////
  /// FARMER LOGIN
  //////////////////////////////////////////////////////

  Future<Map<String, dynamic>> login(String mobile, String password) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/api/auth/login");

      print("LOGIN URL: $url");

      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({"mobile": mobile, "password": password}),
          )
          .timeout(const Duration(seconds: 15));

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      if (response.body.isEmpty) {
        return {"error": "Server returned empty response"};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        return {"error": data["error"] ?? "Login failed"};
      }
    } catch (e) {
      print("LOGIN ERROR: $e");
      return {"error": "Connection error: $e"};
    }
  }

  //////////////////////////////////////////////////////
  /// FARMER REGISTER
  //////////////////////////////////////////////////////

  Future<Map<String, dynamic>> register(
    String name,
    String mobile,
    String password,
    String area,
    String state,
    String district,
    String taluka,
    var aadharFile,
    var landFile,
    var cropPhotoFile,
  ) async {
    try {
      var url = Uri.parse("${ApiConfig.baseUrl}/api/auth/register");

      print("REGISTER URL: $url");

      var request = http.MultipartRequest("POST", url);

      request.fields["name"] = name;
      request.fields["mobile"] = mobile;
      request.fields["password"] = password;
      request.fields["area"] = area;
      request.fields["state"] = state;
      request.fields["district"] = district;
      request.fields["taluka"] = taluka;

      request.files.add(
        await http.MultipartFile.fromPath("aadhar", aadharFile.path),
      );

      request.files.add(
        await http.MultipartFile.fromPath("land_record", landFile.path),
      );

      request.files.add(
        await http.MultipartFile.fromPath("crop_photo", cropPhotoFile.path),
      );

      var response = await request.send().timeout(const Duration(seconds: 20));

      var responseData = await response.stream.bytesToString();

      print("REGISTER STATUS: ${response.statusCode}");
      print("REGISTER RESPONSE: $responseData");

      if (responseData.isEmpty) {
        return {"error": "Server returned empty response"};
      }

      var data = jsonDecode(responseData);

      if (response.statusCode == 201) {
        return data;
      } else {
        return {"error": data["error"] ?? "Registration failed"};
      }
    } catch (e) {
      print("REGISTER ERROR: $e");
      return {"error": "Connection error: $e"};
    }
  }

  //////////////////////////////////////////////////////
  /// GOVERNMENT LOGIN
  //////////////////////////////////////////////////////

  Future<Map<String, dynamic>> governmentLogin(
    String username,
    String password,
  ) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/api/government/login");

      print("GOV LOGIN URL: $url");

      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({"username": username, "password": password}),
          )
          .timeout(const Duration(seconds: 15));

      print("GOV LOGIN STATUS: ${response.statusCode}");
      print("GOV LOGIN BODY: ${response.body}");

      if (response.body.isEmpty) {
        return {"error": "Server returned empty response"};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        return {"error": data["error"] ?? "Login failed"};
      }
    } catch (e) {
      print("GOV LOGIN ERROR: $e");
      return {"error": "Connection error: $e"};
    }
  }
}
