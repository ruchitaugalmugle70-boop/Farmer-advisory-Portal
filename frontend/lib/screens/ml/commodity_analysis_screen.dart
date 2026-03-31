import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/ml_service.dart';

class CommodityAnalysisScreen extends StatefulWidget {
  const CommodityAnalysisScreen({Key? key}) : super(key: key);

  @override
  State<CommodityAnalysisScreen> createState() =>
      _CommodityAnalysisScreenState();
}

class _CommodityAnalysisScreenState extends State<CommodityAnalysisScreen> {
  final MLService mlService = MLService();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController commodityController = TextEditingController();
  final TextEditingController acresController = TextEditingController(
    text: '1.0',
  );

  bool isLoading = false;
  Map<String, dynamic>? commodityData;
  String? errorMessage;

  @override
  void dispose() {
    stateController.dispose();
    commodityController.dispose();
    acresController.dispose();
    super.dispose();
  }

  Future<void> _analyzeData() async {
    if (stateController.text.isEmpty || commodityController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all required fields';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      commodityData = null;
    });

    try {
      final result = await mlService.getCommodityData(
        state: stateController.text,
        commodity: commodityController.text,
        acres: double.tryParse(acresController.text) ?? 1.0,
      );

      setState(() {
        commodityData = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'LOW':
        return const Color(0xFF2E7D32);
      case 'MEDIUM':
        return const Color(0xFFF57F17);
      case 'HIGH':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Commodity Analysis',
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
            // Input Section
            Text(
              'Enter Details',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: const Color(0xFF0B5D1E),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: stateController,
              label: 'State',
              hint: 'Enter state name',
              required: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: commodityController,
              label: 'Commodity',
              hint: 'e.g., rice, wheat, bajra',
              required: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              controller: acresController,
              label: 'Farm Size (acres)',
              hint: 'Enter farm size',
              required: false,
            ),
            const SizedBox(height: 28),

            // Analyze Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _analyzeData,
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
                        'Analyze Commodity',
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

            // Results
            if (commodityData != null) ...[
              const SizedBox(height: 24),
              Text(
                'Analysis Results',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: const Color(0xFF0B5D1E),
                ),
              ),
              const SizedBox(height: 16),

              // Risk Level Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getRiskColor(
                    commodityData!['risk_level'],
                  ).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getRiskColor(commodityData!['risk_level']),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Risk Level',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _getRiskColor(commodityData!['risk_level']),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      commodityData!['risk_level'],
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                        color: _getRiskColor(commodityData!['risk_level']),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Data Cards
              _buildDataCard(
                title: 'Predicted Demand',
                value:
                    '${commodityData!['predicted_demand_tons']?.toStringAsFixed(2) ?? 'N/A'} tons',
                icon: '📊',
              ),
              const SizedBox(height: 12),
              _buildDataCard(
                title: 'Predicted Production',
                value:
                    '${commodityData!['predicted_production_tons']?.toStringAsFixed(2) ?? 'N/A'} tons',
                icon: '🌾',
              ),
              const SizedBox(height: 12),
              if (commodityData!['oversupply_label'] != null)
                _buildDataCard(
                  title: 'Oversupply Status',
                  value: commodityData!['oversupply_label'],
                  icon: '⚠️',
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard({
    required String title,
    required String value,
    required String icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: const Color(0xFF757575),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: const Color(0xFF0B5D1E),
            ),
          ),
        ],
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
          keyboardType: TextInputType.text,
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
