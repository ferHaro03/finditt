import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:finditt/firebase_options.dart';
import 'config/theme/app_theme.dart';
import 'screens/client/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth/login_screen.dart';
//import 'screens/client/home_screen.dart';
import 'package:finditt/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'screens/admin/admin_shell.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().init();
  runApp(const FindITTApp());
}

class FindITTApp extends StatelessWidget {
  const FindITTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FindITT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme().getTheme(),

      // EL GUARDIA DE SEGURIDAD (StreamBuilder)
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          // 2. Si hay datos (Usuario logueado) -> Home
          if (snapshot.hasData) {
            if (kIsWeb) {
              return const AdminShell();
            } else {
              return const HomeScreen();
            }
          }

          // 3. Si no hay datos (Nadie logueado) -> Login
          return const LoginScreen();
        },
      ),
    );
  }
}

