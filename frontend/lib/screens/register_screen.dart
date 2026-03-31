import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();
  final areaController = TextEditingController();
  final stateController = TextEditingController();
  final districtController = TextEditingController();
  final talukaController = TextEditingController();

  File? aadharFile;
  File? landFile;
  File? cropPhotoFile;

  final ImagePicker _picker = ImagePicker();
  final AuthService _authService = AuthService();
  bool isLoading = false;

  Future<void> pickImage(Function(File) onSelected) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      onSelected(File(image.path));
    }
  }

  void register() async {
    if (aadharFile == null || landFile == null || cropPhotoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All documents required")),
      );
      return;
    }

    setState(() => isLoading = true);

    final result = await _authService.register(
      nameController.text,
      mobileController.text,
      passwordController.text,
      areaController.text,
      stateController.text,
      districtController.text,
      talukaController.text,
      aadharFile!,
      landFile!,
      cropPhotoFile!,
    );

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result["message"] ?? result["error"] ?? "Something went wrong",
        ),
      ),
    );

    if (result.containsKey("message")) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Widget buildTextField(TextEditingController controller, String label,
      {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget uploadCard(String title, File? file, Function() onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green.shade50,
              Colors.green.shade100,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.upload_file, color: Color(0xFF0B5D1E)),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                file == null ? "Upload $title" : "$title Selected ✓",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16)
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6F2),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🌿 Gradient Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 70),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0B5D1E),
                    Color(0xFF1E8E3E),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              child: Column(
                children: const [
                  Icon(Icons.agriculture, size: 70, color: Colors.white),
                  SizedBox(height: 15),
                  Text(
                    "Farmer Registration",
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Secure & Verified Onboarding",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 📄 Form Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    buildTextField(nameController, "Full Name"),
                    buildTextField(mobileController, "Mobile Number"),
                    buildTextField(passwordController, "Password",
                        obscure: true),
                    buildTextField(areaController, "Land Area (Acres)"),
                    buildTextField(stateController, "State"),
                    buildTextField(districtController, "District"),
                    buildTextField(talukaController, "Taluka"),
                    const SizedBox(height: 10),
                    uploadCard("Aadhar", aadharFile, () {
                      pickImage((file) {
                        setState(() => aadharFile = file);
                      });
                    }),
                    uploadCard("Land Record", landFile, () {
                      pickImage((file) {
                        setState(() => landFile = file);
                      });
                    }),
                    uploadCard("Crop Photo", cropPhotoFile, () {
                      pickImage((file) {
                        setState(() => cropPhotoFile = file);
                      });
                    }),
                    const SizedBox(height: 25),
                    isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0B5D1E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text(
                                "Register",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                        );
                      },
                      child: const Text(
                        "Already Registered? Login",
                        style: TextStyle(
                            color: Color(0xFF0B5D1E),
                            fontWeight: FontWeight.w600),
                      ),
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
