import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'models/internship_model.dart';
import 'providers/auth_provider.dart';
import 'providers/internship_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/application_provider.dart';
import 'providers/provider_listings_provider.dart';
import 'routes/app_routes.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/seeker/seeker_main.dart';
import 'screens/provider/provider_main.dart';
import 'screens/seeker/home/internship_detail_screen.dart';
import 'screens/provider/listings/add_internship_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const InternGoApp());
}

class InternGoApp extends StatelessWidget {
  const InternGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => InternshipProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => ProviderListingsProvider()),
      ],
      child: MaterialApp(
        title: 'InternGo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppRoutes.splash:
              return MaterialPageRoute(settings: settings, builder: (_) => const SplashScreen());
            case AppRoutes.onboarding:
              return MaterialPageRoute(settings: settings, builder: (_) => const OnboardingScreen());
            case AppRoutes.login:
              return MaterialPageRoute(settings: settings, builder: (_) => const LoginScreen());
            case AppRoutes.signup:
              return MaterialPageRoute(settings: settings, builder: (_) => const SignupScreen());
            case AppRoutes.roleSelection:
              return MaterialPageRoute(settings: settings, builder: (_) => const RoleSelectionScreen());
            case AppRoutes.seekerMain:
              return MaterialPageRoute(settings: settings, builder: (_) => const SeekerMain());
            case AppRoutes.providerMain:
              return MaterialPageRoute(settings: settings, builder: (_) => const ProviderMain());
            case AppRoutes.internshipDetail:
              return MaterialPageRoute(
                settings: settings, // FIX: Pass settings here to keep arguments intact!
                builder: (_) => const InternshipDetailScreen(),
              );
            case AppRoutes.addInternship:
              final arg = settings.arguments;
              InternshipModel? existing;
              if (arg is InternshipModel) existing = arg;
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => AddInternshipScreen(existingInternship: existing),
              );
            default:
              return MaterialPageRoute(settings: settings, builder: (_) => const SplashScreen());
          }
        },
      ),
    );
  }
}