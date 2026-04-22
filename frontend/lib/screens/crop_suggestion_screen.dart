import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../services/crop_service.dart';
import '../services/millet_service.dart';

class CropSuggestionScreen extends StatefulWidget {
  final Map farmerData;

  const CropSuggestionScreen({super.key, required this.farmerData});

  @override
  State<CropSuggestionScreen> createState() => _CropSuggestionScreenState();
}

class _CropSuggestionScreenState extends State<CropSuggestionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CropService _service = CropService();

  // ── CHECK RISK ──
  final cropController = TextEditingController();
  final acresController = TextEditingController();
  final dateController = TextEditingController();
  final seasonController = TextEditingController();

  bool isLoading = false;
  bool isLoadingSuggestions = false;
  bool showSuggestions = false;
  Map<String, dynamic>? result;
  Map<String, dynamic>? suggestionsData;

  // ── REGISTER MILLET ──
  final milletNameController = TextEditingController();
  final milletVarietyController = TextEditingController();
  final regAcresController = TextEditingController();
  final harvestDateController = TextEditingController();
  File? _pickedImage;
  bool isRegistering = false;
  String? registerMessage;
  bool registerSuccess = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    cropController.dispose();
    acresController.dispose();
    dateController.dispose();
    seasonController.dispose();
    milletNameController.dispose();
    milletVarietyController.dispose();
    regAcresController.dispose();
    harvestDateController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════
  // CHECK RISK LOGIC
  // ═══════════════════════════════════════════════

  void checkCrop() async {
    if (cropController.text.isEmpty) return;
    setState(() {
      isLoading = true;
      result = null;
      suggestionsData = null;
      showSuggestions = false;
    });

    final response = await _service.checkBeforePlant(
      cropName: cropController.text.trim(),
      acres: acresController.text.trim(),
      expectedHarvestDate: dateController.text.trim(),
      region: widget.farmerData["state"] ?? "",
      season: seasonController.text.trim(),
    );

    setState(() {
      result = response;
      isLoading = false;
    });
  }

  Future<void> fetchSuggestions() async {
    setState(() => isLoadingSuggestions = true);
    final res = await _service.getSuggestedCrops(
      state: widget.farmerData["state"] ?? "",
      commodity: cropController.text.trim(),
      season: seasonController.text.trim().isEmpty ? 'Kharif' : seasonController.text.trim(),
      riskLevel: result?["risk_level"] ?? 'LOW',
    );
    setState(() {
      suggestionsData = res;
      showSuggestions = true;
      isLoadingSuggestions = false;
    });
  }

  // ═══════════════════════════════════════════════
  // REGISTER MILLET LOGIC
  // ═══════════════════════════════════════════════

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _pickedImage = File(picked.path));
  }

  Future<void> registerMillet() async {
    if (milletNameController.text.isEmpty ||
        milletVarietyController.text.isEmpty ||
        regAcresController.text.isEmpty ||
        harvestDateController.text.isEmpty) {
      setState(() {
        registerMessage = "Please fill in all required fields.";
        registerSuccess = false;
      });
      return;
    }

    setState(() {
      isRegistering = true;
      registerMessage = null;
    });

    try {
      final token = widget.farmerData['token'] ?? '';
      XFile? xfile;
      if (_pickedImage != null) {
        xfile = XFile(_pickedImage!.path);
      }
      final milletService = MilletService();
      await milletService.registerMilletPlanting(
        token: token,
        milletName: milletNameController.text.trim(),
        milletVariety: milletVarietyController.text.trim(),
        expectedHarvestDate: harvestDateController.text.trim(),
        plotArea: double.tryParse(regAcresController.text.trim()) ?? 0.0,
        state: widget.farmerData['state'] ?? '',
        plantingPhoto: xfile,
      );
      setState(() {
        registerMessage = "✅ Millet registered successfully!";
        registerSuccess = true;
        _pickedImage = null;
        milletNameController.clear();
        milletVarietyController.clear();
        regAcresController.clear();
        harvestDateController.clear();
      });
    } catch (e) {
      setState(() {
        registerMessage = "❌ Error: $e";
        registerSuccess = false;
      });
    } finally {
      setState(() => isRegistering = false);
    }
  }

  // ═══════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(langProvider.translate('crop_tools')),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.amber,
          tabs: [
            Tab(
                icon: const Icon(Icons.analytics_outlined),
                text: langProvider.translate('check_risk')),
            Tab(
                icon: const Icon(Icons.grass),
                text: langProvider.translate('register_millet')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCheckRiskTab(langProvider),
          _buildRegisterMilletTab(langProvider),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // TAB 1: CHECK RISK
  // ─────────────────────────────────────────

  Widget _buildCheckRiskTab(LanguageProvider langProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _inputField(
              controller: cropController,
              label: langProvider.translate('crop_name'),
              icon: Icons.eco),
          _inputField(
            controller: acresController,
            label: langProvider.translate('acres'),
            icon: Icons.landscape,
            type: TextInputType.number,
          ),
          _inputField(
              controller: seasonController,
              label: langProvider.translate('season_label'),
              icon: Icons.wb_sunny_outlined),
          _inputField(
            controller: dateController,
            label: langProvider.translate('harvest_date'),
            icon: Icons.calendar_today,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : checkCrop,
              icon: const Icon(Icons.search),
              label: isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(langProvider.translate('check_risk')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          if (result != null) _buildRiskCard(langProvider),
        ],
      ),
    );
  }

  Widget _buildRiskCard(LanguageProvider langProvider) {
    if (result!.containsKey("error")) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child:
            Text(result!["error"], style: const TextStyle(color: Colors.red)),
      );
    }

    final production =
        (result!["predicted_production_tons"] as num?)?.toDouble();
    final demand = (result!["predicted_demand_tons"] as num?)?.toDouble();
    final risk = result!["risk_level"] ?? "UNKNOWN";

    double surplus = 0;
    if (production != null && demand != null && demand > 0) {
      surplus = ((production - demand) / demand) * 100;
    }

    Color riskColor = risk == "HIGH"
        ? Colors.red
        : risk == "MEDIUM"
            ? Colors.orange
            : risk == "LOW"
                ? Colors.green
                : Colors.grey;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(langProvider.translate('ai_prediction'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            _statRow(Icons.agriculture, Colors.green,
                "${langProvider.translate('production')}: ${production?.toStringAsFixed(2) ?? 'N/A'} MT"),
            const SizedBox(height: 8),
            _statRow(Icons.bar_chart, Colors.blue,
                "${langProvider.translate('demand')}: ${demand?.toStringAsFixed(2) ?? 'N/A'} MT"),
            const SizedBox(height: 8),
            _statRow(Icons.trending_up, Colors.purple,
                "${langProvider.translate('surplus')}: ${surplus.toStringAsFixed(2)} %"),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: riskColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${langProvider.translate('risk_level')}: $risk",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: riskColor),
              ),
            ),

            // ── SUGGESTED CROPS BUTTON — shown for all risk levels ──
            if (risk != "UNKNOWN") ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isLoadingSuggestions ? null : fetchSuggestions,
                    icon: isLoadingSuggestions
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.lightbulb_outline,
                            color: Color(0xFF0B5D1E)),
                    label: Text(
                      isLoadingSuggestions
                          ? langProvider.translate('loading_suggestions')
                          : "🌾 ${langProvider.translate('see_suggested_crops')}",
                      style: const TextStyle(color: Color(0xFF0B5D1E)),
                    ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF0B5D1E)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],

            // ── SUGGESTIONS LIST ──
            if (showSuggestions && suggestionsData != null) ...[
              const SizedBox(height: 16),
              Text("✨ ${langProvider.translate('proactive_suggestions')}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF0B5D1E))),
              const SizedBox(height: 10),
              if ((suggestionsData!['suggestions'] as List).isEmpty)
                Text(
                  suggestionsData!['message']?.toString() ??
                      langProvider.translate('no_suggestions'),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                )
              else
                ...(suggestionsData!['suggestions'] as List).map((s) {
                  Color c = s['risk_level'] == 'LOW'
                      ? Colors.green
                      : s['risk_level'] == 'MEDIUM'
                          ? Colors.orange
                          : Colors.red;
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: c.withValues(alpha: 0.07),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    child: ListTile(
                      leading: CircleAvatar(
                          backgroundColor: c.withValues(alpha: 0.2),
                          child: Icon(Icons.grass, color: c)),
                      title: Text(s['commodity'],
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          "Risk: ${s['risk_level']}  •  Demand: ${s['demand_tons']} MT",
                          style: const TextStyle(fontSize: 12)),
                      trailing: Icon(Icons.arrow_forward_ios, size: 14, color: c),
                      onTap: () {
                        cropController.text = s['commodity'];
                        setState(() {
                          showSuggestions = false;
                          suggestionsData = null;
                          result = null;
                        });
                        checkCrop();
                      },
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // TAB 2: REGISTER MILLET
  // ─────────────────────────────────────────

  Widget _buildRegisterMilletTab(LanguageProvider langProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(langProvider.translate('register_millet'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _inputField(
              controller: milletNameController,
              label: langProvider.translate('millet_name_label'),
              icon: Icons.eco),
          _inputField(
              controller: milletVarietyController,
              label: langProvider.translate('millet_variety'),
              icon: Icons.category_outlined),
          _inputField(
            controller: regAcresController,
            label: langProvider.translate('acres'),
            icon: Icons.landscape,
            type: TextInputType.number,
          ),
          _inputField(
            controller: harvestDateController,
            label: langProvider.translate('harvest_date'),
            icon: Icons.calendar_today,
          ),
          const SizedBox(height: 10),

          // ── PHOTO PICKER ──
          Text(langProvider.translate('planting_photo'),
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: pickImage,
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF2E7D32), width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Colors.green.shade50,
              ),
              child: _pickedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(_pickedImage!, fit: BoxFit.cover))
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.camera_alt,
                            size: 48, color: Color(0xFF2E7D32)),
                        const SizedBox(height: 8),
                        Text(langProvider.translate('tap_photo'),
                            style: const TextStyle(color: Color(0xFF2E7D32))),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          if (registerMessage != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: registerSuccess
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: registerSuccess ? Colors.green : Colors.red),
              ),
              child: Text(
                registerMessage!,
                style: TextStyle(
                    color: registerSuccess
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                    fontWeight: FontWeight.w500),
              ),
            ),

          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isRegistering ? null : registerMillet,
              icon: isRegistering
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(isRegistering
                  ? langProvider.translate('registering')
                  : langProvider.translate('register_millet')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // HELPER WIDGETS
  // ─────────────────────────────────────────

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: Color(0xFF2E7D32), width: 2),
          ),
        ),
      ),
    );
  }

  Widget _statRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 15)),
      ],
    );
  }
}
