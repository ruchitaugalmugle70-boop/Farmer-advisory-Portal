import 'package:flutter/material.dart';
import '../services/buyer_service.dart';
import 'buyer_dashboard_screen.dart';

class BuyerLoginScreen extends StatefulWidget {
  const BuyerLoginScreen({super.key});

  @override
  State<BuyerLoginScreen> createState() => _BuyerLoginScreenState();
}

class _BuyerLoginScreenState extends State<BuyerLoginScreen> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final BuyerService _service = BuyerService();

  bool isLoading = false;

  void login() async {
    setState(() => isLoading = true);

    final result = await _service.login(
      phoneController.text.trim(),
      passwordController.text.trim(),
    );

    setState(() => isLoading = false);

    if (result.containsKey("access_token")) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BuyerDashboardScreen(
            buyerData: result["buyer"],
            token: result["access_token"],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result["error"])));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buyer Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "Phone")),
            TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 30),
            isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: login,
                      child: const Text("Login"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
