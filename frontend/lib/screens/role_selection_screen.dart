import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _langButton(context, langProvider, 'EN', 'en'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'हिं', 'hi'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'मरा', 'mr'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'తే', 'te'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'த', 'ta'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'ગુજ', 'gu'),
                    const SizedBox(width: 8),
                    _langButton(context, langProvider, 'मार', 'mwr'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.agriculture,
                      size: 80,
                      color: Color(0xFF0B5D1E),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      langProvider.translate('quick_access'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B5D1E),
                      ),
                    ),
                    const SizedBox(height: 50),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, "/farmer-auth");
                        },
                        icon: const Icon(Icons.agriculture),
                        label: const Text(
                          "Farmer Portal",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, "/government-login");
                        },
                        icon: const Icon(Icons.account_balance),
                        label: const Text(
                          "Government Portal",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, "/buyer-auth");
                        },
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text(
                          "Buyer Portal",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langButton(BuildContext context, LanguageProvider provider,
      String label, String code) {
    bool isSelected = provider.currentLocale.languageCode == code;
    return GestureDetector(
      onTap: () => provider.setLanguage(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0B5D1E) : Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF0B5D1E)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF0B5D1E),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
