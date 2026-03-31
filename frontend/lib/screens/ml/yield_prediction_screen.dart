import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/ml_service.dart';

class YieldPredictionScreen extends StatefulWidget {
  const YieldPredictionScreen({Key? key}) : super(key: key);

  @override
  State<YieldPredictionScreen> createState() => _YieldPredictionScreenState();
}

class _YieldPredictionScreenState extends State<YieldPredictionScreen> {
  final MLService mlService = MLService();
  final TextEditingController temperatureController = TextEditingController();
  final TextEditingController rainfallController = TextEditingController();
  final TextEditingController humidityController = TextEditingController();

  bool isLoading = false;
  double? predictedYield;
  String? errorMessage;

  @override
  void dispose() {
    temperatureController.dispose();
    rainfallController.dispose();
    humidityController.dispose();
    super.dispose();
  }

  Future<void> _getPrediction() async {
    if (temperatureController.text.isEmpty ||
        rainfallController.text.isEmpty ||
        humidityController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all fields';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      predictedYield = null;
    });

    try {
      final result = await mlService.predictYield(
        temperature: double.parse(temperatureController.text),
        rainfall: double.parse(rainfallController.text),
        humidity: double.parse(humidityController.text),
      );

      setState(() {
        predictedYield = result['predicted_yield_kg_per_acre'];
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
          'Yield Prediction',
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
            // Description
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Enter weather parameters to predict crop yield (kg per acre)',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF558B2F),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Input Fields
            _buildInputField(
              controller: temperatureController,
              label: 'Temperature',
              hint: 'Enter temperature in °C',
              icon: '🌡️',
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: rainfallController,
              label: 'Rainfall',
              hint: 'Enter rainfall in mm',
              icon: '🌧️',
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: humidityController,
              label: 'Humidity',
              hint: 'Enter humidity in %',
              icon: '💧',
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
                        'Predict Yield',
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
            if (predictedYield != null)
              Container(
                margin: const EdgeInsets.only(top: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF0B5D1E), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0B5D1E).withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Predicted Yield',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF0B5D1E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          predictedYield!.toStringAsFixed(2),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 32,
                            color: const Color(0xFF0B5D1E),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'kg/acre',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: const Color(0xFF558B2F),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B5D1E).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Based on your weather parameters',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF558B2F),
                        ),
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
    required String icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: const Color(0xFF1F1F1F),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            prefixText: '$icon  ',
            hintStyle: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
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
