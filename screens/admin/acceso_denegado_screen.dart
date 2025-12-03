import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccesoDenegadoScreen extends StatelessWidget {
  const AccesoDenegadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              'Acceso Restringido',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            const Text('Esta cuenta no tiene permisos de administrador.'),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              onPressed: () {
                FirebaseAuth.instance.signOut();
                // Al salir, el main.dart te redirigirá al Login automáticamente
              },
            ),
          ],
        ),
      ),
    );
  }
}