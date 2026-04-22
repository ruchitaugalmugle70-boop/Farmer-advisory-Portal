import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../services/buyer_service.dart';

class MarketplaceScreen extends StatefulWidget {
  final String token;

  const MarketplaceScreen({super.key, required this.token});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  List millets = [];
  bool isLoading = true;

  final nameController = TextEditingController();
  final varietyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchMillets();
  }

  Future<void> fetchMillets() async {
    setState(() => isLoading = true);

    millets = await BuyerService.getMarketplace(
      milletName: nameController.text,
      milletVariety: varietyController.text,
    );

    setState(() => isLoading = false);
  }

  Future<void> buyMillet(String id) async {
    final result = await BuyerService.buyMillet(widget.token, id, 1);

    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result["message"] ?? result["error"])));

    fetchMillets();
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 10.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.white));
                  },
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Text("Unable to load full image",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4), // Light green background
      appBar: AppBar(
        title: Text(langProvider.translate('marketplace_title')),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔎 FILTER SECTION
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _inputField(
                        controller: nameController,
                        label: langProvider.translate('filter_name'),
                        icon: Icons.eco),
                    _inputField(
                        controller: varietyController,
                        label: langProvider.translate('filter_variety'),
                        icon: Icons.category),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: fetchMillets,
                        icon: const Icon(Icons.search),
                        label: Text(langProvider.translate('apply_filter')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 📦 LIST SECTION
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : millets.isEmpty
                      ? const Center(child: Text("No millets available"))
                      : ListView.builder(
                          itemCount: millets.length,
                          itemBuilder: (context, index) {
                            final millet = millets[index];

                            return Card(
                              margin: const EdgeInsets.only(bottom: 15),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// 🌾 MILLET NAME
                                    Text(
                                      millet["millet_name"] ?? "",
                                      style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2E7D32)),
                                    ),

                                    const SizedBox(height: 12),

                                    _statRow(Icons.category_outlined,
                                        Colors.green, "${langProvider.translate('variety')}: ${millet["millet_variety"] ?? ""}"),
                                    const SizedBox(height: 8),
                                    _statRow(Icons.currency_rupee, Colors.amber,
                                        "₹${millet["price_per_kg"]} ${langProvider.translate('per_kg')}"),
                                    const SizedBox(height: 8),
                                    _statRow(Icons.inventory_2_outlined,
                                        Colors.blue, "${langProvider.translate('available')}: ${millet["quantity"]} kg"),
                                    const SizedBox(height: 8),
                                    _statRow(Icons.person_pin_circle_outlined,
                                        Colors.purple, "${langProvider.translate('farmer')}: ${millet["farmer_name"] ?? ""}"),
                                    const SizedBox(height: 8),
                                    _statRow(Icons.location_on_outlined,
                                        Colors.red, "${langProvider.translate('location')}: ${millet["location"] ?? ""}"),
                                    const SizedBox(height: 8),
                                    _statRow(Icons.warehouse_outlined,
                                        Colors.orange, "${langProvider.translate('storage_label')}: ${millet["storage_method"] ?? ""}"),

                                    const SizedBox(height: 16),

                                    /// ✅ HARDWARE VERIFIED BADGE
                                    if (millet["storage_method"] ==
                                        "Fumigation")
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: millet["hardware_verified"] ==
                                                  true
                                              ? Colors.green.withOpacity(0.15)
                                              : Colors.red.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              millet["hardware_verified"] ==
                                                      true
                                                  ? Icons.check_circle
                                                  : Icons.cancel,
                                              color: millet["hardware_verified"] ==
                                                      true
                                                  ? Colors.green
                                                  : Colors.red,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              millet["hardware_verified"] == true
                                                  ? langProvider.translate('hw_verified')
                                                  : langProvider.translate('hw_not_verified'),
                                              style: TextStyle(
                                                  color: millet["hardware_verified"] ==
                                                          true
                                                      ? Colors.green
                                                      : Colors.red,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),

                                    const SizedBox(height: 10),

                                    /// 🖼 SHOW REPORT IMAGE
                                    if (millet["hardware_report"] != null)
                                      Column(
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.network(
                                                millet["hardware_report"],
                                                height: 150,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Text(
                                                        "Unable to load report image"),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: () => _showFullImage(
                                                  millet["hardware_report"]),
                                              icon: const Icon(Icons.fullscreen,
                                                  color: Color(0xFF2E7D32)),
                                              label: Text(
                                                  langProvider.translate('view_report'),
                                                  style: const TextStyle(
                                                      color: Color(0xFF2E7D32))),
                                              style: OutlinedButton.styleFrom(
                                                side: const BorderSide(
                                                    color: Color(0xFF2E7D32)),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                    const SizedBox(height: 15),

                                    /// 🛒 BUY BUTTON
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.shopping_cart_outlined),
                                        onPressed: () =>
                                            buyMillet(millet["id"]),
                                        label: Text(langProvider.translate('buy_now')),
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
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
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
