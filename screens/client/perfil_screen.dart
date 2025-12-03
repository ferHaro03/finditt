import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:finditt/widgets/objeto_card.dart';
import 'detalle_objeto_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        elevation: 0,
      ),
      body: StreamBuilder<List<ObjetoPerdido>>(
        stream: FirestoreService().getObjetos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) return const Center(child: Text('Sin datos'));

          final misObjetos = snapshot.data!
              .where((obj) => obj.userId == user.uid)
              .toList();

          final total = misObjetos.length;
          final resueltos = misObjetos.where((obj) => obj.estado == 'resuelto').length;
          final activos = total - resueltos;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Text(
                        user.email?.substring(0, 1).toUpperCase() ?? 'U',
                        style: TextStyle(fontSize: 40, color: colors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      user.email ?? 'Usuario',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard('Publicados', total.toString(), Colors.blue.shade100, colors.primary),
                        _buildStatCard('Activos', activos.toString(), Colors.orange.shade100, Colors.orange.shade800),
                        _buildStatCard('Resueltos', resueltos.toString(), Colors.green.shade100, Colors.green.shade800),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Mis Publicaciones ($total)",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              Expanded(
                child: misObjetos.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_edu, size: 60, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      const Text('Aún no tienes reportes.'),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: misObjetos.length,
                  itemBuilder: (context, index) {
                    final objeto = misObjetos[index];
                    return ObjetoCard(
                      objeto: objeto,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetalleObjetoScreen(objeto: objeto),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color bgColor, Color textColor) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
          Text(label, style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.8))),
        ],
      ),
    );
  }
}