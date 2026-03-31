import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import 'crop_suggestion_screen.dart';
import 'equipment_home_screen.dart';
import 'warehouse_screen.dart';
import 'market_price_screen.dart';
import 'register_millet_screen.dart';
import 'subsidy_screen.dart';

///////////////////////////////////////////////////////////
/// MAIN DASHBOARD
///////////////////////////////////////////////////////////

class FarmerDashboardScreen extends StatefulWidget {
  final Map farmerData;
  final String token;

  const FarmerDashboardScreen({
    super.key,
    required this.farmerData,
    required this.token,
  });

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> get _pages => [
        HomeScreen(
          farmerData: widget.farmerData,
          token: widget.token,
        ),
        const MarketPriceScreen(),
        const WarehouseScreen(),
        const EquipmentHomeScreen(),
        SubsidyScreen(farmerData: widget.farmerData),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF0B5D1E),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.show_chart), label: "Market"),
          BottomNavigationBarItem(
              icon: Icon(Icons.warehouse), label: "Storage"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Equipment"),
          BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism), label: "Subsidy"),
        ],
      ),
    );
  }
}

///////////////////////////////////////////////////////////
/// HOME SCREEN
///////////////////////////////////////////////////////////

class HomeScreen extends StatefulWidget {
  final Map farmerData;
  final String token;

  const HomeScreen({
    super.key,
    required this.farmerData,
    required this.token,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  Map<String, dynamic>? weather;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  void loadWeather() async {
    final data =
        await _weatherService.getWeather(widget.farmerData["district"]);

    setState(() {
      weather = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hello, ${widget.farmerData["name"]} 👋",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            /// WEATHER SECTION
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : weather == null
                    ? const Text("Weather not available")
                    : Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E8E3E), Color(0xFF0B5D1E)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Live Weather - ${widget.farmerData["district"]}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${weather!["temperature"]}°C",
                              style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Humidity: ${weather!["humidity"]}%",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              "Rainfall: ${weather!["rainfall"]} mm",
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),

            const SizedBox(height: 30),

            const Text("Quick Access",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            /// QUICK ACCESS GRID
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CropSuggestionScreen(
                          farmerData: widget.farmerData,
                        ),
                      ),
                    );
                  },
                  child: const ServiceCard(
                      icon: Icons.agriculture, title: "Crop Suggestion"),
                ),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MarketPriceScreen(),
                      ),
                    );
                  },
                  child: const ServiceCard(
                      icon: Icons.show_chart, title: "Market Price"),
                ),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WarehouseScreen(),
                      ),
                    );
                  },
                  child: const ServiceCard(
                      icon: Icons.warehouse, title: "Warehouse"),
                ),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EquipmentHomeScreen(),
                      ),
                    );
                  },
                  child: const ServiceCard(
                      icon: Icons.build, title: "Equipment Exchange"),
                ),

                /// 🆕 NEW SELL MILLET CARD
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegisterMilletScreen(
                          token: widget.token,
                        ),
                      ),
                    );
                  },
                  child: const ServiceCard(
                      icon: Icons.store, title: "Sell Millet Online"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

///////////////////////////////////////////////////////////
/// SERVICE CARD
///////////////////////////////////////////////////////////

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const ServiceCard({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: const Color(0xFF0B5D1E)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600))
        ],
      ),
    );
  }
}
