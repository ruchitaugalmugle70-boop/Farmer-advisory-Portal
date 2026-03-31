import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'crop_recommendation_screen.dart';
import 'yield_prediction_screen.dart';
import 'commodity_analysis_screen.dart';
import 'millet_registration_screen.dart';
import 'millet_tracking_screen.dart';
import 'risk_calculator_screen.dart';

class MLDashboardScreen extends StatelessWidget {
  const MLDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ML Analytics Dashboard',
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
            // Header
            Text(
              'Agricultural Intelligence',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 24,
                color: const Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Leverage AI for better farming decisions',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: const Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 28),

            // Feature Cards
            _buildFeatureCard(
              context: context,
              title: 'Crop Recommendation',
              description:
                  'Get AI-powered crop recommendations based on soil and weather parameters',
              icon: '🌱',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CropRecommendationScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context: context,
              title: 'Yield Prediction',
              description:
                  'Predict crop yield based on weather conditions to optimize planning',
              icon: '📈',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const YieldPredictionScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context: context,
              title: 'Commodity Analysis',
              description:
                  'Analyze market demand, production, and oversupply risks for commodities',
              icon: '📊',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CommodityAnalysisScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context: context,
              title: 'Register Millet Planting',
              description:
                  'Register your millet planting with live photo and track overproduction risk',
              icon: '📸',
              onTap: () {
                // For demo, pass dummy values. In real app, get from shared preferences/user context
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MilletRegistrationScreen(
                      token: 'your_token_here',
                      farmerId: 'your_farmer_id_here',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context: context,
              title: 'Track Plantings',
              description:
                  'View your registered plantings and monitor overproduction risks',
              icon: '🌾',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MilletTrackingScreen(
                      token: 'your_token_here',
                      state: 'Maharashtra',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context: context,
              title: 'Risk Calculator',
              description:
                  'Calculate real-time production risk based on crop, state, and farmer registrations',
              icon: '⚠️',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RiskCalculatorScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 28),

            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF0B5D1E).withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        'AI-Powered Insights',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: const Color(0xFF558B2F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Our machine learning models analyze multiple factors including weather patterns, soil properties, and market trends to provide actionable recommendations for optimal farming outcomes.',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      color: const Color(0xFF558B2F),
                      height: 1.5,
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

  Widget _buildFeatureCard({
    required BuildContext context,
    required String title,
    required String description,
    required String icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(icon, style: const TextStyle(fontSize: 32)),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: const Color(0xFF0B5D1E),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: const Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w400,
                fontSize: 13,
                color: const Color(0xFF757575),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
