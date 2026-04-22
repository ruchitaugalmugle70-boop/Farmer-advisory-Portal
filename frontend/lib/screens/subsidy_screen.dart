import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../config/api_config.dart';

class SubsidyScreen extends StatefulWidget {
  final Map farmerData;
  const SubsidyScreen({super.key, required this.farmerData});

  @override
  State<SubsidyScreen> createState() => _SubsidyScreenState();
}

class _SubsidyScreenState extends State<SubsidyScreen> {
  File? damagePhoto;
  File? seedBill;
  bool isLoading = false;
  String? statusMessage;
  bool isSuccess = false;

  final Color primaryGreen = const Color(0xFF0B5D1E);
  final Color lightGreen = const Color(0xFFF4F8F4);

  Future<void> pickDamagePhoto() async {
    final picked = await ImagePicker().pickImage(
        source: ImageSource.camera, imageQuality: 80);
    if (picked != null) setState(() => damagePhoto = File(picked.path));
  }

  Future<void> pickSeedBill() async {
    final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => seedBill = File(picked.path));
  }

  Future<void> applySubsidy(LanguageProvider langProvider) async {
    if (damagePhoto == null || seedBill == null) {
      setState(() {
        statusMessage = langProvider.translate('upload_both');
        isSuccess = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      statusMessage = null;
    });

    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("${ApiConfig.baseUrl}/api/subsidy/apply"),
      );

      request.fields["name"] = widget.farmerData["name"] ?? "";
      request.fields["state"] = widget.farmerData["state"] ?? "";
      request.fields["district"] = widget.farmerData["district"] ?? "";

      request.files.add(await http.MultipartFile.fromPath(
          "damage_photo", damagePhoto!.path));
      request.files.add(
          await http.MultipartFile.fromPath("seed_bill", seedBill!.path));

      var response = await request.send().timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        setState(() {
          statusMessage = langProvider.translate('success_msg');
          isSuccess = true;
          damagePhoto = null;
          seedBill = null;
        });
      } else {
        setState(() {
          statusMessage = langProvider.translate('error_msg');
          isSuccess = false;
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = "❌ Connection error: $e";
        isSuccess = false;
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: lightGreen,
      appBar: AppBar(
        title: Text(langProvider.translate('apply_subsidy')),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Farmer Info Card ──
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.green.shade100)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: primaryGreen.withValues(alpha: 0.1),
                      radius: 26,
                      child: Text(
                        (widget.farmerData["name"] ?? "?")[0].toUpperCase(),
                        style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.farmerData["name"] ?? "Farmer",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(
                              "${widget.farmerData["district"] ?? ""}, ${widget.farmerData["state"] ?? ""}",
                              style: TextStyle(color: Colors.green.shade700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text(langProvider.translate('required_docs'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(langProvider.translate('subsidy_instruction'),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),

            const SizedBox(height: 16),

            // ── Damage Photo ──
            _documentCard(
              langProvider: langProvider,
              label: langProvider.translate('damage_photo'),
              subtitle: langProvider.translate('damage_subtitle'),
              icon: Icons.camera_alt,
              file: damagePhoto,
              onTap: pickDamagePhoto,
              color: Colors.orange.shade800,
            ),

            const SizedBox(height: 12),

            // ── Seed Bill ──
            _documentCard(
              langProvider: langProvider,
              label: langProvider.translate('seed_bill'),
              subtitle: langProvider.translate('bill_subtitle'),
              icon: Icons.receipt_long,
              file: seedBill,
              onTap: pickSeedBill,
              color: primaryGreen,
            ),

            const SizedBox(height: 24),

            if (statusMessage != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: isSuccess ? Colors.green : Colors.red),
                ),
                child: Text(statusMessage!,
                    style: TextStyle(
                        color: isSuccess
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                        fontWeight: FontWeight.w500)),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : () => applySubsidy(langProvider),
                icon: isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(isLoading
                    ? langProvider.translate('submitting')
                    : langProvider.translate('submit')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _documentCard({
    required LanguageProvider langProvider,
    required String label,
    required String subtitle,
    required IconData icon,
    required File? file,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: file != null ? color : Colors.grey.shade300, width: 1.5),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    Image.file(file,
                        width: double.infinity, height: 160, fit: BoxFit.cover),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(langProvider.translate('uploaded'),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.grey.shade800)),
                          const SizedBox(height: 2),
                          Text(subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.add_circle_outline, color: color, size: 20),
                  ],
                ),
              ),
      ),
    );
  }
}
