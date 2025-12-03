import 'package:flutter/material.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/services/firestore_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Panel Administrativo")),
      body: StreamBuilder<List<ObjetoPerdido>>(
        stream: FirestoreService().getObjetos(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final objetos = snapshot.data!;

          // Cálculos
          final total = objetos.length;
          final perdidos = objetos.where((o) => o.tipo == 'perdida').length; // Usamos tu campo 'tipo'
          final encontrados = objetos.where((o) => o.tipo == 'hallazgo').length;
          final resueltos = objetos.where((o) => o.estado == 'resuelto').length;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Resumen General", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                // TARJETAS KPI
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildKpiCard("Total Activos", total.toString(), Colors.blue),
                    _buildKpiCard("Perdidos", perdidos.toString(), Colors.orange),
                    _buildKpiCard("Encontrados", encontrados.toString(), Colors.teal),
                    _buildKpiCard("Resueltos", resueltos.toString(), Colors.green),
                  ],
                ),

                const SizedBox(height: 40),
                const Text("Acciones Rápidas", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.list),
                  label: const Text("Gestionar Todos los Objetos"),
                  onPressed: () {
                  },
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiCard(String titulo, String valor, Color color) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 8),
          Text(valor, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}