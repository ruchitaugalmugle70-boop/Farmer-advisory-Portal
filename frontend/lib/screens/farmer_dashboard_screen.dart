import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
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
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF0B5D1E),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home), label: langProvider.translate('home')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.show_chart),
              label: langProvider.translate('market')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.warehouse),
              label: langProvider.translate('storage')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.build),
              label: langProvider.translate('equipment')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.volunteer_activism),
              label: langProvider.translate('subsidy')),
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
    final langProvider = Provider.of<LanguageProvider>(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${langProvider.translate('hello')}, ${widget.farmerData["name"]} 👋",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            /// WEATHER SECTION
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : weather == null
                    ? Text(langProvider.translate('weather_not_available'))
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
                              "${langProvider.translate('live_weather')} - ${widget.farmerData["district"]}",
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
                              "${langProvider.translate('humidity')}: ${weather!["humidity"]}%",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              "${langProvider.translate('rainfall')}: ${weather!["rainfall"]} mm",
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),

            const SizedBox(height: 30),

            Text(langProvider.translate('quick_access'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                  child: ServiceCard(
                      icon: Icons.agriculture,
                      title: langProvider.translate('crop_suggestion')),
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
                  child: ServiceCard(
                      icon: Icons.show_chart,
                      title: langProvider.translate('market_price')),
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
                  child: ServiceCard(
                      icon: Icons.warehouse,
                      title: langProvider.translate('warehouse')),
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
                  child: ServiceCard(
                      icon: Icons.build,
                      title: langProvider.translate('equipment_exchange')),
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
                  child: ServiceCard(
                      icon: Icons.store,
                      title: langProvider.translate('sell_millet')),
                ),

                /// 📞 HELP & SUPPORT CARD
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Helpline: 1800-123-456 (Toll Free)"),
                      ),
                    );
                  },
                  child: const ServiceCard(
                    icon: Icons.headset_mic,
                    title: "Help & Support",
                  ),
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
