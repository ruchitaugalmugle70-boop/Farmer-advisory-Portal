import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/millet_service.dart';

class MilletTrackingScreen extends StatefulWidget {
  final String token;
  final String state;

  const MilletTrackingScreen({
    Key? key,
    required this.token,
    required this.state,
  }) : super(key: key);

  @override
  State<MilletTrackingScreen> createState() => _MilletTrackingScreenState();
}

class _MilletTrackingScreenState extends State<MilletTrackingScreen> {
  final MilletService milletService = MilletService();

  List<Map<String, dynamic>> plantings = [];
  Map<String, Map<String, dynamic>> riskData = {};
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Load plantings
      final plantingsList = await milletService.getMyPlantings(
        token: widget.token,
      );

      setState(() {
        plantings = plantingsList;
      });

      // Load risk data for each unique millet
      final uniqueMillets = <String>{};
      for (var planting in plantings) {
        uniqueMillets.add(planting['millet_name'] as String);
      }

      for (var millet in uniqueMillets) {
        try {
          final risk = await milletService.calculateOverproductionRisk(
            token: widget.token,
            state: widget.state,
            milletName: millet,
          );

          setState(() {
            riskData[millet] = risk;
          });
        } catch (e) {
          // Risk calculation failed, continue
        }
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading data: $e';
        isLoading = false;
      });
    }
  }

  Color _getRiskColor(String? riskLevel) {
    switch (riskLevel?.toUpperCase()) {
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
          'Millet Tracking',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0B5D1E),
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0B5D1E)),
              ),
            )
          : errorMessage != null
          ? Center(
              child: Text(
                errorMessage!,
                style: GoogleFonts.poppins(color: const Color(0xFFC62828)),
              ),
            )
          : plantings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.agriculture,
                    size: 64,
                    color: const Color(0xFF0B5D1E).withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Plantings Yet',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: const Color(0xFF0B5D1E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Register your first millet planting',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (int i = 0; i < plantings.length; i++)
                    _buildPlantingCard(
                      planting: plantings[i],
                      risk: riskData[plantings[i]['millet_name']],
                      index: i,
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildPlantingCard({
    required Map<String, dynamic> planting,
    required Map<String, dynamic>? risk,
    required int index,
  }) {
    final riskLevel = risk?['risk_level'] ?? 'UNKNOWN';
    final riskColor = _getRiskColor(riskLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Risk Badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planting['millet_name'],
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Variety: ${planting['millet_variety']}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: riskColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    riskLevel,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  label: 'Plot Area',
                  value: '${planting['plot_area']} acres',
                  icon: Icons.landscape,
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  label: 'Planting Date',
                  value: _formatDate(planting['planting_date']),
                  icon: Icons.calendar_today,
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  label: 'Expected Harvest',
                  value: _formatDate(planting['expected_harvest_date']),
                  icon: Icons.event,
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  label: 'Status',
                  value: planting['status']?.toUpperCase() ?? 'UNKNOWN',
                  icon: Icons.info_outline,
                ),

                // Risk Details
                if (risk != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: riskColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: riskColor.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overproduction Analysis',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: riskColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (risk['estimated_production_tons'] != null)
                          _buildRiskDetailRow(
                            'Est. Production',
                            '${risk['estimated_production_tons']} tons',
                          ),
                        if (risk['predicted_demand_tons'] != null)
                          _buildRiskDetailRow(
                            'Predicted Demand',
                            '${risk['predicted_demand_tons']} tons',
                          ),
                        if (risk['risk_ratio'] != null)
                          _buildRiskDetailRow(
                            'Risk Ratio',
                            '${risk['risk_ratio']}x',
                          ),
                        if (risk['recommendation'] != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            risk['recommendation'],
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: riskColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0B5D1E)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF757575),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRiskDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF757575),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: const Color(0xFF1F1F1F),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
