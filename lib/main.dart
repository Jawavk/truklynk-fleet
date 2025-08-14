import 'package:fleet/services/background_location_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';


import 'config/theme.dart';
import 'pages/BottomBar/presentation/screens/bottombar.dart';
import 'routes/app_router.dart';
import 'services/fire_base_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FireBaseService fireBaseService = FireBaseService();

  await fireBaseService.firebaseInit();

  await BackgroundLocationService.initializeService();


  runApp(
    MultiProvider(
      providers: [
        // ChangeNotifierProvider(create: (context) => OrderDataProvider()),
        Provider<FireBaseService>(create: (_) => fireBaseService),
      ],
      child: const MyApp(),
    ),
  );
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'vehicle',
      initialRoute:  '/SplashScreen',
      home: BottomBar(),
      onGenerateRoute: AppRouter.generateRoute,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: AppTheme.primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.primaryColor,
          brightness: Brightness.dark,
        ),
      ),
    );
  }
}


