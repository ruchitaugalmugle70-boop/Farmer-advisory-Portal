import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config/api_config.dart';
import '../../services/crop_service.dart';

class RiskCalculatorScreen extends StatefulWidget {
  const RiskCalculatorScreen({Key? key}) : super(key: key);

  @override
  State<RiskCalculatorScreen> createState() => _RiskCalculatorScreenState();
}

class _RiskCalculatorScreenState extends State<RiskCalculatorScreen> {
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _commodityController = TextEditingController();
  final TextEditingController _acresController = TextEditingController();
  final TextEditingController _harvestDateController = TextEditingController();

  String? _selectedSeason;
  bool _isLoading = false;
  bool _isLoadingSuggestions = false;
  Map<String, dynamic>? _riskData;
  Map<String, dynamic>? _suggestionsData;
  String? _errorMessage;

  final CropService _cropService = CropService();

  final List<String> states = [
    'Maharashtra',
    'Karnataka',
    'Andhra Pradesh',
    'Tamil Nadu',
    'Telangana',
    'Rajasthan',
    'Punjab',
    'Haryana',
    'Uttar Pradesh',
    'Bihar',
    'Gujarat',
    'Madhya Pradesh',
  ];

  final List<String> commodities = [
    'Bajra',
    'Jowar',
    'Ragi',
    'Kodo',
    'Kutki',
    'Barnyard',
    'Browntop',
    'Wheat',
    'Rice',
    'Cotton',
    'Sugarcane',
  ];

  final List<String> seasons = ['Kharif', 'Rabi', 'Summer'];

  @override
  void initState() {
    super.initState();
    _stateController.text = 'Maharashtra';
    _commodityController.text = 'Bajra';
    _selectedSeason = 'Kharif';
    _acresController.text = '2';
  }

  Future<void> _calculateRisk() async {
    if (_stateController.text.isEmpty ||
        _commodityController.text.isEmpty ||
        _acresController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill all required fields';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _suggestionsData = null;
    });

    try {
      String url =
          '${ApiConfig.baseUrl}/api/risk/calculate-risk?state=${_stateController.text}&commodity=${_commodityController.text}&acres=${_acresController.text}&season=${_selectedSeason?.toLowerCase() ?? ''}';

      if (_harvestDateController.text.isNotEmpty) {
        url += '&harvest_date=${_harvestDateController.text}';
      }

      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw Exception('Request timeout');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _riskData = data;
          _isLoading = false;
        });

        // If risk is HIGH, fetch suggestions
        if (data['risk_analysis']['risk_level'].toUpperCase() == 'HIGH') {
          await _fetchSuggestions();
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to calculate risk: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchSuggestions() async {
    setState(() {
      _isLoadingSuggestions = true;
    });

    try {
      final suggestions = await _cropService.getSuggestedCrops(
        state: _stateController.text,
        commodity: _commodityController.text,
        season: _selectedSeason ?? 'Kharif',
        riskLevel: 'HIGH',
      );

      setState(() {
        _suggestionsData = suggestions;
        _isLoadingSuggestions = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingSuggestions = false;
      });
    }
  }

  void _switchCrop(String newCommodity) {
    _commodityController.text = newCommodity;
    _calculateRisk();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );

    if (picked != null) {
      setState(() {
        _harvestDateController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'LOW':
        return Colors.green;
      case 'MEDIUM':
        return Colors.orange;
      case 'HIGH':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Calculator'),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input Section
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Farm Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'State',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.location_on),
                        ),
                        initialValue: _stateController.text,
                        items: states
                            .map(
                              (state) => DropdownMenuItem(
                                value: state,
                                child: Text(state),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _stateController.text = value;
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Commodity/Crop',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.agriculture),
                        ),
                        initialValue: _commodityController.text,
                        items: commodities
                            .map(
                              (commodity) => DropdownMenuItem(
                                value: commodity,
                                child: Text(commodity),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _commodityController.text = value;
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _acresController,
                        decoration: InputDecoration(
                          labelText: 'Acres Planted',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.landscape),
                          suffixText: 'acres',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Planting Season',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        initialValue: _selectedSeason,
                        items: seasons
                            .map(
                              (season) => DropdownMenuItem(
                                value: season,
                                child: Text(season),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedSeason = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _harvestDateController,
                        decoration: InputDecoration(
                          labelText: 'Expected Harvest Date (Optional)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.date_range),
                          hintText: 'YYYY-MM-DD',
                        ),
                        readOnly: true,
                        onTap: () => _selectDate(context),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _calculateRisk,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            disabledBackgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Calculate Risk',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade900),
                  ),
                ),
              const SizedBox(height: 20),
              if (_riskData != null) ...[
                Card(
                  elevation: 2,
                  color: _getRiskColor(
                    _riskData!['risk_analysis']['risk_level'],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Risk Level',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _riskData!['risk_analysis']['risk_level'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Production Breakdown',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Baseline Production',
                          '${_riskData!['production_breakdown']['baseline_tons'].toStringAsFixed(2)} tons',
                          Colors.blue,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Farmer Registered Production',
                          '${_riskData!['production_breakdown']['farmer_registered_tons'].toStringAsFixed(2)} tons',
                          Colors.green,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Your Production',
                          '${_riskData!['production_breakdown']['your_production_tons'].toStringAsFixed(2)} tons',
                          Colors.orange,
                        ),
                        const Divider(),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Total Production',
                          '${_riskData!['production_breakdown']['total_production_tons'].toStringAsFixed(2)} tons',
                          Colors.black,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Market Analysis',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Total Demand',
                          '${_riskData!['demand_tons'].toStringAsFixed(2)} tons',
                          Colors.purple,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Production/Demand Ratio',
                          '${_riskData!['risk_analysis']['ratio'].toStringAsFixed(2)}x',
                          Colors.black,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Surplus Percentage',
                          '${_riskData!['risk_analysis']['surplus_percentage'].toStringAsFixed(2)}%',
                          _riskData!['risk_analysis']['surplus_percentage'] > 0
                              ? Colors.red
                              : Colors.green,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Farmer Registrations',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Registered Farmers',
                          '${_riskData!['farmer_registrations']['count']} farmers',
                          Colors.blue,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Total Registered Acres',
                          '${_riskData!['farmer_registrations']['total_acres'].toStringAsFixed(2)} acres',
                          Colors.green,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Avg Acres per Farmer',
                          '${_riskData!['farmer_registrations']['avg_acres_per_farmer'].toStringAsFixed(2)} acres',
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Alternative Suggestions (when risk is HIGH)
                if (_riskData!['risk_analysis']['risk_level'].toUpperCase() ==
                    'HIGH')
                  if (_isLoadingSuggestions)
                    Card(
                      elevation: 2,
                      color: Colors.amber.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Alternative Crop Suggestions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Center(child: CircularProgressIndicator()),
                          ],
                        ),
                      ),
                    )
                  else if (_suggestionsData != null &&
                      _suggestionsData!['suggestions'] != null &&
                      (_suggestionsData!['suggestions'] as List).isNotEmpty)
                    Card(
                      elevation: 2,
                      color: Colors.amber.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '⚠️ Alternative Crop Suggestions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _suggestionsData!['message'] ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...(_suggestionsData!['suggestions'] as List).map<
                              Widget
                            >((suggestion) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: InkWell(
                                  onTap: () =>
                                      _switchCrop(suggestion['commodity']),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _getRiskColor(
                                          suggestion['risk_level'],
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              suggestion['commodity'],
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'Risk: ${suggestion['risk_level']}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: _getRiskColor(
                                                  suggestion['risk_level'],
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              'Demand: ${suggestion['demand_tons'].toStringAsFixed(0)} tons',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 8),
                            Text(
                              'Tap a crop to recalculate risk',
                              style: TextStyle(
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Risk Interpretation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _getRiskInterpretation(
                            _riskData!['risk_analysis']['risk_level'],
                            _riskData!['risk_analysis']['ratio'],
                          ),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getRiskInterpretation(String riskLevel, double ratio) {
    switch (riskLevel.toUpperCase()) {
      case 'LOW':
        return 'Production is below demand. Good market opportunity! Prices likely to remain stable or increase.';
      case 'MEDIUM':
        return 'Production is close to demand (ratio ${ratio.toStringAsFixed(2)}x). Market is balanced. Moderate price fluctuations expected.';
      case 'HIGH':
        return 'Production significantly exceeds demand (ratio ${ratio.toStringAsFixed(2)}x). Market oversupply likely. Consider diversifying crops or improving yield quality.';
      default:
        return 'Unable to calculate risk. Insufficient data.';
    }
  }

  @override
  void dispose() {
    _stateController.dispose();
    _commodityController.dispose();
    _acresController.dispose();
    _harvestDateController.dispose();
    super.dispose();
  }
}
