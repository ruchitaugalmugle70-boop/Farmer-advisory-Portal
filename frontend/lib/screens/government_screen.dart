import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/government_service.dart';
import '../config/api_config.dart';

class GovernmentScreen extends StatefulWidget {
  const GovernmentScreen({super.key});

  @override
  State<GovernmentScreen> createState() => _GovernmentScreenState();
}

class _GovernmentScreenState extends State<GovernmentScreen>
    with SingleTickerProviderStateMixin {
  final GovernmentService _service = GovernmentService();

  List farmers = [];
  List subsidies = [];
  Map stats = {};
  bool isLoading = true;
  bool isLoadingSubsidies = true;
  String searchDistrict = "";

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    loadData();
    loadSubsidies();
  }

  void loadData() async {
    final farmerData = await _service.getFarmers();
    final statData = await _service.getStats();
    setState(() {
      farmers = farmerData;
      stats = statData;
      isLoading = false;
    });
  }

  void loadSubsidies() async {
    setState(() => isLoadingSubsidies = true);
    final data = await _service.getSubsidyRequests();
    setState(() {
      subsidies = data;
      isLoadingSubsidies = false;
    });
  }

  void search() async {
    final data = await _service.getFarmers(district: searchDistrict);
    setState(() => farmers = data);
  }

  void approve(String id) async {
    await _service.approveFarmer(id);
    loadData();
  }

  void reject(String id) async {
    await _service.rejectFarmer(id);
    loadData();
  }

  void approveSubsidy(String id) async {
    await _service.approveSubsidy(id);
    loadSubsidies();
  }

  void rejectSubsidy(String id) async {
    await _service.rejectSubsidy(id);
    loadSubsidies();
  }

  Future<void> openFile(String path) async {
    if (path.isEmpty) return;

    final base = ApiConfig.baseUrl.replaceAll('/api', '');
    final url = "$base/$path";

    await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  }

  Widget statCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 5),
              Text(value,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white))
            ],
          ),
        ),
      ),
    );
  }

  Widget buildApprovalTab() {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Row(
                children: [
                  statCard("Total", stats["total_farmers"]?.toString() ?? "0",
                      Colors.blue),
                  statCard(
                      "Approved",
                      stats["approved_farmers"]?.toString() ?? "0",
                      Colors.green),
                  statCard(
                      "Pending",
                      stats["pending_farmers"]?.toString() ?? "0",
                      Colors.orange),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                            hintText: "Search by District"),
                        onChanged: (value) => searchDistrict = value,
                      ),
                    ),
                    IconButton(
                      onPressed: search,
                      icon: const Icon(Icons.search),
                    )
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: farmers.length,
                  itemBuilder: (context, index) {
                    final farmer = farmers[index];

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              farmer["name"],
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 5),
                            Text("District: ${farmer["district"]}"),
                            Text("Mobile: ${farmer["mobile"]}"),
                            Text("Land: ${farmer["area"]} acres"),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              children: [
                                TextButton(
                                    onPressed: () =>
                                        openFile(farmer["aadhar_path"]),
                                    child: const Text("Aadhar")),
                                TextButton(
                                    onPressed: () =>
                                        openFile(farmer["land_record_path"]),
                                    child: const Text("Land Record")),
                                TextButton(
                                    onPressed: () =>
                                        openFile(farmer["crop_photo_path"]),
                                    child: const Text("Farm photo")),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (farmer["approved"] == true)
                                  const Chip(
                                    label: Text("Approved"),
                                    backgroundColor: Colors.green,
                                  )
                                else ...[
                                  ElevatedButton(
                                    onPressed: () => approve(farmer["_id"]),
                                    child: const Text("Approve"),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red),
                                    onPressed: () => reject(farmer["_id"]),
                                    child: const Text("Reject"),
                                  ),
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }

  Widget buildSubsidyTab() {
    if (isLoadingSubsidies) return const Center(child: CircularProgressIndicator());
    if (subsidies.isEmpty) {
      return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              const Text("No subsidy applications yet",
                  style: TextStyle(color: Colors.grey)),
            ],
          ));
    }

    final baseUrl = ApiConfig.baseUrl.replaceFirst('/api', '');

    return RefreshIndicator(
      onRefresh: () async => loadSubsidies(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: subsidies.length,
        itemBuilder: (context, index) {
          final sub = subsidies[index];
          final status = sub["status"] ?? "pending";

          Color statusColor = status == "approved"
              ? Colors.green
              : status == "rejected"
                  ? Colors.red
                  : Colors.orange;

          final photoPath = sub["crop_photo_path"] ?? "";
          final billPath = sub["seed_bill_path"] ?? "";
          final photoUrl = photoPath.isNotEmpty ? "$baseUrl/uploads/$photoPath" : null;
          final billUrl = billPath.isNotEmpty ? "$baseUrl/uploads/$billPath" : null;

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Damage Photo
                if (photoUrl != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    child: Image.network(
                      photoUrl,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 80,
                        color: Colors.grey.shade200,
                        child: const Center(
                            child: Text("Photo unavailable",
                                style: TextStyle(color: Colors.grey))),
                      ),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              sub["name"] ?? "Unknown",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: statusColor),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                          "${sub['district'] ?? ''}, ${sub['state'] ?? ''}",
                          style: TextStyle(color: Colors.grey.shade600)),
                      if (billUrl != null) ...[  
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final uri = Uri.parse(billUrl);
                            // ignore: deprecated_member_use
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          },
                          child: Row(
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 16, color: Colors.indigo.shade400),
                              const SizedBox(width: 4),
                              Text("View Seed Bill",
                                  style: TextStyle(
                                      color: Colors.indigo.shade400,
                                      decoration: TextDecoration.underline)),
                            ],
                          ),
                        ),
                      ],
                      if (status == "pending") ...[  
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => approveSubsidy(sub["_id"]),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text("Approve"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => rejectSubsidy(sub["_id"]),
                                icon: const Icon(Icons.close, size: 16),
                                label: const Text("Reject"),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildCropTab() {
    return const Center(
      child: Text(
        "All Registered Crops Will Appear Here",
        style: TextStyle(fontSize: 18),
      ),
    );
  }

  Widget buildSuggestionTab() {
    return const Center(
      child: Text(
        "AI Farm Suggestion Monitoring Panel",
        style: TextStyle(fontSize: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Government Dashboard"),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: "Approvals"),
            Tab(icon: Icon(Icons.monetization_on), text: "Subsidies"),
            Tab(icon: Icon(Icons.grass), text: "Crops"),
            Tab(icon: Icon(Icons.auto_awesome), text: "AI"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildApprovalTab(),
          buildSubsidyTab(),
          buildCropTab(),
          buildSuggestionTab(),
        ],
      ),
    );
  }
}
