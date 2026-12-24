import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_outfit/Looma%20App/splash.dart';
import 'package:flutter_outfit/providers/auth_provider.dart';
import 'package:flutter_outfit/providers/closet_provider.dart';
import 'package:flutter_outfit/providers/home_provider.dart';
import 'package:flutter_outfit/providers/notification_provider.dart';
import 'package:flutter_outfit/providers/profile_provider.dart';
import 'package:flutter_outfit/providers/scan_provider.dart';

void main() {
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ClosetProvider()),
        ChangeNotifierProvider(create: (_) => ScanProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'poppins',
        ),
        home: const LoomaSplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
