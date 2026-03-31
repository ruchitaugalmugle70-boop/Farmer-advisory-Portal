import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Millet Marketplace"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔎 FILTER SECTION
            TextField(
              controller: nameController,
              decoration:
                  const InputDecoration(labelText: "Filter by Millet Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: varietyController,
              decoration: const InputDecoration(labelText: "Filter by Variety"),
            ),
            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: fetchMillets,
              child: const Text("Apply Filter"),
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
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                        "Variety: ${millet["millet_variety"] ?? ""}"),
                                    Text("₹${millet["price_per_kg"]} per kg"),
                                    Text("Available: ${millet["quantity"]} kg"),
                                    Text(
                                        "Farmer: ${millet["farmer_name"] ?? ""}"),
                                    Text(
                                        "Location: ${millet["location"] ?? ""}"),
                                    Text(
                                        "Storage: ${millet["storage_method"] ?? ""}"),

                                    const SizedBox(height: 8),

                                    /// ✅ HARDWARE VERIFIED BADGE
                                    if (millet["storage_method"] ==
                                        "Fumigation")
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: millet["hardware_verified"] ==
                                                  true
                                              ? Colors.green
                                              : Colors.red,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          millet["hardware_verified"] == true
                                              ? "Hardware Verified"
                                              : "Not Hardware Verified",
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),

                                    const SizedBox(height: 10),

                                    /// 🖼 SHOW REPORT IMAGE
                                    if (millet["hardware_report"] != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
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

                                    const SizedBox(height: 15),

                                    /// 🛒 BUY BUTTON
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            buyMillet(millet["id"]),
                                        child: const Text("Buy Now"),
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
}
