import 'package:flutter/material.dart';

import '../pages/Auth/data/models/auth_model.dart';
import '../pages/Auth/presentation/screens/Login/login_splash.dart';
import '../pages/Auth/presentation/screens/login.dart';
import '../pages/Auth/presentation/screens/register.dart';
import '../pages/BottomBar/presentation/screens/bottombar.dart';
import '../pages/Home/presentation/screens/Profile/profile.dart';
import '../pages/Home/presentation/screens/Profile/route_details.dart';
import '../pages/Home/presentation/screens/add_driver.dart';
import '../pages/Home/presentation/screens/assign_driver.dart';
import '../pages/Home/presentation/screens/track_order.dart';
import '../pages/Intro/intro_screen.dart';
import '../pages/SplashScreen/splash_screen.dart';
import 'package:geocoding/geocoding.dart' as geocoding;


// Define your routes in a separate file
class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/SplashScreen':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/IntroScreen':
        return MaterialPageRoute(
          builder: (_) => const IntroScreen(),
        );
      case '/LoginScreen':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );
      case '/RegisterScreen':
        final args = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => RegisterScreen(phoneNumber: args),
        );
      case '/LoginSplash':
        return MaterialPageRoute(
          builder: (_) => LoginSplash(), // Pass the vehicleCode to LoginSplash
        );
      case '/BottomBar':
        return MaterialPageRoute(
          builder: (_) => BottomBar(), // Pass the vehicleCode to BottomBar
        );
      case '/AddDriver':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddDriver(
          ),
        );
      case '/AssignDriver':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AssignDriver(
          ),
        );

      case '/RouteDetails':
        final args = settings.arguments as Map<String, dynamic>?;
        final bookingDetails = args?['bookingDetails'];
        return MaterialPageRoute(
          builder: (_) => RouteDetails(
          ),
        );
      case '/TrackOrder':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => TrackOrder(),
        );
      case '/profile':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => Profile(),
        );
      case '/profile':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => Profile(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Route not found')),
          ),
        );
    }
  }

  // Redirect to login screen
  MaterialPageRoute _redirectToLogin() {
    return MaterialPageRoute(builder: (_) => const LoginScreen());
  }
}
