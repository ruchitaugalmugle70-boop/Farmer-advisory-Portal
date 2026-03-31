import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/ml_service.dart';

class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({Key? key}) : super(key: key);

  @override
  State<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  final MLService mlService = MLService();
  final TextEditingController temperatureController = TextEditingController();
  final TextEditingController humidityController = TextEditingController();
  final TextEditingController rainfallController = TextEditingController();
  final TextEditingController phController = TextEditingController(text: '6.5');
  final TextEditingController nitrogenController = TextEditingController(
    text: '50',
  );
  final TextEditingController phosphorusController = TextEditingController(
    text: '50',
  );
  final TextEditingController potassiumController = TextEditingController(
    text: '50',
  );

  bool isLoading = false;
  String? recommendedCrop;
  String? errorMessage;

  @override
  void dispose() {
    temperatureController.dispose();
    humidityController.dispose();
    rainfallController.dispose();
    phController.dispose();
    nitrogenController.dispose();
    phosphorusController.dispose();
    potassiumController.dispose();
    super.dispose();
  }

  Future<void> _getPrediction() async {
    if (temperatureController.text.isEmpty ||
        humidityController.text.isEmpty ||
        rainfallController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all required fields';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      recommendedCrop = null;
    });

    try {
      final result = await mlService.predictSuitableCrop(
        temperature: double.parse(temperatureController.text),
        humidity: double.parse(humidityController.text),
        rainfall: double.parse(rainfallController.text),
        ph: double.parse(phController.text),
        nitrogen: int.parse(nitrogenController.text),
        phosphorus: int.parse(phosphorusController.text),
        potassium: int.parse(potassiumController.text),
      );

      setState(() {
        recommendedCrop = result['recommended_crop'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Crop Recommendation',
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
            // Weather Parameters Section
            Text(
              'Weather Parameters',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: const Color(0xFF0B5D1E),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: temperatureController,
              label: 'Temperature (°C)',
              hint: 'Enter temperature',
              required: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: humidityController,
              label: 'Humidity (%)',
              hint: 'Enter humidity level',
              required: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: rainfallController,
              label: 'Rainfall (mm)',
              hint: 'Enter rainfall amount',
              required: true,
            ),
            const SizedBox(height: 20),

            // Soil Parameters Section
            Text(
              'Soil Parameters',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: const Color(0xFF0B5D1E),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: phController,
              label: 'pH Level',
              hint: 'Enter pH level',
              required: false,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: nitrogenController,
              label: 'Nitrogen (N)',
              hint: 'Enter nitrogen level',
              required: false,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: phosphorusController,
              label: 'Phosphorus (P)',
              hint: 'Enter phosphorus level',
              required: false,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: potassiumController,
              label: 'Potassium (K)',
              hint: 'Enter potassium level',
              required: false,
            ),
            const SizedBox(height: 28),

            // Predict Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _getPrediction,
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
                        'Get Crop Recommendation',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Error Message
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMessage!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFC62828),
                    fontSize: 14,
                  ),
                ),
              ),

            // Result Card
            if (recommendedCrop != null)
              Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF0B5D1E), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended Crop',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF0B5D1E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recommendedCrop!.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                        color: const Color(0xFF0B5D1E),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool required,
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
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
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
