import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/millet_service.dart';

class MilletRegistrationScreen extends StatefulWidget {
  final String token;
  final String farmerId;

  const MilletRegistrationScreen({
    Key? key,
    required this.token,
    required this.farmerId,
  }) : super(key: key);

  @override
  State<MilletRegistrationScreen> createState() =>
      _MilletRegistrationScreenState();
}

class _MilletRegistrationScreenState extends State<MilletRegistrationScreen> {
  final MilletService milletService = MilletService();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController milletNameController = TextEditingController();
  final TextEditingController varietyController = TextEditingController();
  final TextEditingController harvestDateController = TextEditingController();
  final TextEditingController plotAreaController = TextEditingController();

  XFile? selectedPhoto;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  @override
  void dispose() {
    milletNameController.dispose();
    varietyController.dispose();
    harvestDateController.dispose();
    plotAreaController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          selectedPhoto = pickedFile;
          errorMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error picking photo: $e';
      });
    }
  }

  Future<void> _selectHarvestDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        harvestDateController.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _registerMillet() async {
    // Validation
    if (milletNameController.text.isEmpty ||
        varietyController.text.isEmpty ||
        harvestDateController.text.isEmpty ||
        plotAreaController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all fields';
      });
      return;
    }

    if (selectedPhoto == null) {
      setState(() {
        errorMessage = 'Please take a photo of the planting';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final result = await milletService.registerMilletPlanting(
        token: widget.token,
        milletName: milletNameController.text,
        milletVariety: varietyController.text,
        expectedHarvestDate: harvestDateController.text,
        plotArea: double.parse(plotAreaController.text),
        plantingPhoto: selectedPhoto,
      );

      setState(() {
        successMessage = 'Millet planting registered successfully!';
        isLoading = false;
        // Clear form
        milletNameController.clear();
        varietyController.clear();
        harvestDateController.clear();
        plotAreaController.clear();
        selectedPhoto = null;
      });

      // Show success dialog
      if (mounted) {
        _showSuccessDialog(result);
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _showSuccessDialog(Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Success!',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0B5D1E),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result['message'] ?? 'Millet registered successfully',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'ID: ${result['planting_id']}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF558B2F),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(
                color: const Color(0xFF0B5D1E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Register Millet Planting',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0B5D1E),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Register your millet planting to track production and analyze overproduction risk',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF558B2F),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Photo Section
            Text(
              'Planting Photo *',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: const Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickPhoto,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: selectedPhoto != null
                        ? const Color(0xFF0B5D1E)
                        : const Color(0xFFE0E0E0),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: selectedPhoto != null
                      ? const Color(0xFFF1F8E9)
                      : Colors.grey.shade50,
                ),
                child: selectedPhoto != null
                    ? Stack(
                        children: [
                          Image.file(
                            File(selectedPhoto!.path),
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedPhoto = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Color(0xFFC62828),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.camera_alt,
                              size: 48,
                              color: Color(0xFF0B5D1E),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to take photo',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0B5D1E),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Millet Details Section
            Text(
              'Millet Details',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: const Color(0xFF0B5D1E),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: milletNameController,
              label: 'Millet Name',
              hint: 'e.g., Pearl Millet, Finger Millet',
              icon: Icons.agriculture,
              required: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: varietyController,
              label: 'Variety',
              hint: 'e.g., HB 3, Raj 171',
              icon: Icons.local_florist,
              required: true,
            ),
            const SizedBox(height: 24),

            // Planting Details Section
            Text(
              'Planting Details',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: const Color(0xFF0B5D1E),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: plotAreaController,
              label: 'Plot Area (acres)',
              hint: 'Enter plot area',
              icon: Icons.landscape,
              required: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _selectHarvestDate,
              child: AbsorbPointer(
                child: _buildInputField(
                  controller: harvestDateController,
                  label: 'Expected Harvest Date',
                  hint: 'Select harvest date',
                  icon: Icons.calendar_today,
                  required: true,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Error Message
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFC62828),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFFC62828),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Success Message
            if (successMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFC8E6C9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF2E7D32),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        successMessage!,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF2E7D32),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Register Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _registerMillet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B5D1E),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Register Planting',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool required,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: const Color(0xFF1F1F1F),
            ),
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFC62828),
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF0B5D1E), size: 20),
            hintStyle: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF0B5D1E), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
