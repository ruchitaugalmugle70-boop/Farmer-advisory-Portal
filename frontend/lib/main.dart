import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/language_provider.dart';

// Screens
import 'screens/role_selection_screen.dart';
import 'screens/farmer_auth_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/government_login_screen.dart';
import 'screens/government_screen.dart';
import 'screens/buyer_auth_screen.dart';
import 'screens/buyer_login_screen.dart';
import 'screens/buyer_register_screen.dart';
import 'screens/ml/ml_dashboard_screen.dart';
import 'screens/ml/crop_recommendation_screen.dart';
import 'screens/ml/yield_prediction_screen.dart';
import 'screens/ml/commodity_analysis_screen.dart';
import 'screens/ml/millet_registration_screen.dart';
import 'screens/ml/millet_tracking_screen.dart';
import 'screens/connection_test_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env file
  await dotenv.load(fileName: ".env");

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Crop Intelligence',
      locale: languageProvider.currentLocale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('mr'),
        Locale('te'),
        Locale('ta'),
        Locale('gu'),
        Locale('mwr'),
      ],
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8FAF7),
        primaryColor: const Color(0xFF0B5D1E),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: "/",
      routes: {
        "/": (context) => RoleSelectionScreen(),
        "/farmer-auth": (context) => FarmerAuthScreen(),
        "/login": (context) => LoginScreen(),
        "/register": (context) => RegisterScreen(),
        "/government-login": (context) => GovernmentLoginScreen(),
        "/government-panel": (context) => GovernmentScreen(),

        // Buyer Routes
        "/buyer-auth": (context) => BuyerAuthScreen(),
        "/buyer-login": (context) => BuyerLoginScreen(),
        "/buyer-register": (context) => BuyerRegisterScreen(),

        // ML Routes
        "/ml-dashboard": (context) => MLDashboardScreen(),
        "/ml-crop-recommendation": (context) => CropRecommendationScreen(),
        "/ml-yield-prediction": (context) => YieldPredictionScreen(),
        "/ml-commodity-analysis": (context) => CommodityAnalysisScreen(),
        "/ml-millet-registration": (context) =>
            MilletRegistrationScreen(token: '', farmerId: ''),
        "/ml-millet-tracking": (context) =>
            MilletTrackingScreen(token: '', state: ''),
        "/connection-test": (context) => ConnectionTestScreen(),
      },
    );
  }
}
