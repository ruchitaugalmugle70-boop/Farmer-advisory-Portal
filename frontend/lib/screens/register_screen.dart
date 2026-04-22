import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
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
    final langProvider = Provider.of<LanguageProvider>(context, listen: false);
    if (aadharFile == null || landFile == null || cropPhotoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(langProvider.translate('docs_required'))),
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
          result["message"] ??
              result["error"] ??
              Provider.of<LanguageProvider>(context, listen: false)
                  .translate('error_generic'),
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

  Widget uploadCard(
      String title, File? file, Function() onTap, LanguageProvider lp) {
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
                file == null
                    ? "${lp.translate('upload')} ${lp.translate(title)}"
                    : "${lp.translate(title)} ${lp.translate('selected')} ✓",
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
    final langProvider = Provider.of<LanguageProvider>(context);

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
                children: [
                  const Icon(Icons.agriculture, size: 70, color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    langProvider.translate('farmer_reg'),
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    langProvider.translate('secure_onboarding'),
                    style: const TextStyle(color: Colors.white70),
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
                    buildTextField(nameController, langProvider.translate('full_name')),
                    buildTextField(mobileController, langProvider.translate('mobile_number')),
                    buildTextField(passwordController, langProvider.translate('password'),
                        obscure: true),
                    buildTextField(areaController, langProvider.translate('land_area')),
                    buildTextField(stateController, langProvider.translate('state')),
                    buildTextField(districtController, langProvider.translate('district')),
                    buildTextField(talukaController, langProvider.translate('taluka')),
                    const SizedBox(height: 10),
                    uploadCard("aadhar", aadharFile, () {
                      pickImage((file) {
                        setState(() => aadharFile = file);
                      });
                    }, langProvider),
                    uploadCard("land_record", landFile, () {
                      pickImage((file) {
                        setState(() => landFile = file);
                      });
                    }, langProvider),
                    uploadCard("crop_photo", cropPhotoFile, () {
                      pickImage((file) {
                        setState(() => cropPhotoFile = file);
                      });
                    }, langProvider),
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
                              child: Text(
                                langProvider.translate('register'),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text(
                        langProvider.translate('already_registered'),
                        style: const TextStyle(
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
