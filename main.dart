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
import 'screens/admin/acceso_denegado_screen.dart';
import 'screens/auth/admin_login_screen.dart';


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

          // 2. ¿Hay usuario conectado?
          if (snapshot.hasData) {
            final user = snapshot.data!;

            // --- LÓGICA DE SEGURIDAD ---

            // CASO A: Estamos en WEB
            if (kIsWeb) {
              // VERIFICACIÓN DE ADMIN:
              if (user.email == 'admin@ittepic.edu.mx') {
                return const AdminShell();
              } else {
                return const AccesoDenegadoScreen();
              }
            }

            // CASO B: Estamos en MÓVIL
            else {
              // Los usuarios normales van al Home del celular
              return const HomeScreen();
            }
          }

          // 3. Nadie logueado -> Login
          if (kIsWeb) {
            return const AdminLoginScreen();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}

