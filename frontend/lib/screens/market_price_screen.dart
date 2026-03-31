import 'package:flutter/material.dart';
import '../services/market_service.dart';

class MarketPriceScreen extends StatefulWidget {
  const MarketPriceScreen({Key? key}) : super(key: key);

  @override
  State<MarketPriceScreen> createState() => _MarketPriceScreenState();
}

class _MarketPriceScreenState extends State<MarketPriceScreen> {
  TextEditingController cropController = TextEditingController();
  Map<String, dynamic>? marketData;
  bool isLoading = false;

  void fetchMarket(String crop) async {
    if (crop.isEmpty) return;

    setState(() => isLoading = true);

    try {
      final data = await MarketService().getMarketPrices(crop, "Maharashtra");

      setState(() {
        marketData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // ✅ SAFE PRICE CARD
  Widget priceCard(String title, dynamic value, Color color) {
    int safeValue = value == null ? 0 : int.tryParse(value.toString()) ?? 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title),
            const SizedBox(height: 5),
            Text(
              safeValue == 0 ? "Price Not Available" : "₹$safeValue",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Market Price"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Crop Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: cropController,
                    decoration: InputDecoration(
                      hintText: "Enter Millet ",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    fetchMarket(cropController.text);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text("Search"),
                )
              ],
            ),

            const SizedBox(height: 20),

            if (isLoading) const CircularProgressIndicator(),

            // ✅ AVG / HIGH / LOW
            if (marketData != null && !isLoading)
              Row(
                children: [
                  Expanded(
                    child: priceCard("Avg", marketData!["avg"], Colors.green),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: priceCard("High", marketData!["high"], Colors.green),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: priceCard("Low", marketData!["low"], Colors.red),
                  ),
                ],
              ),

            const SizedBox(height: 20),

            // ✅ MARKET LIST
            if (marketData != null &&
                !isLoading &&
                marketData!["markets"] != null)
              Expanded(
                child: marketData!["markets"].isEmpty
                    ? const Center(
                        child: Text(
                          "For today No market data available for this millet",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    : ListView.builder(
                        itemCount: marketData!["markets"].length,
                        itemBuilder: (context, index) {
                          final m = marketData!["markets"][index];

                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              title: Text(
                                m["market"] ?? "Unknown Market",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "${m["district"] ?? "Unknown"} • ${m["date"] ?? ""}\n"
                                "Min: ${m["min_price"] == null ? "N/A" : "₹${m["min_price"]}"}",
                              ),
                              trailing: Text(
                                m["modal_price"] == null
                                    ? "N/A"
                                    : "₹${m["modal_price"]}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              )
          ],
        ),
      ),
    );
  }
}
