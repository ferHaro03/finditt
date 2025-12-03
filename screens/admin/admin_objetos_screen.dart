import 'package:flutter/material.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:finditt/models/objeto_perdido.dart';

class AdminObjetosScreen extends StatelessWidget {
  const AdminObjetosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gestión de Objetos"), automaticallyImplyLeading: false),
      body: StreamBuilder<List<ObjetoPerdido>>(
        stream: FirestoreService().getObjetos(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final objetos = snapshot.data!;

          if (objetos.isEmpty) return const Center(child: Text("No hay objetos activos"));

          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Título')),
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Acciones')),
                ],
                rows: objetos.map((obj) {
                  return DataRow(
                    cells: [
                      DataCell(Text(obj.titulo, style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(Text(obj.fecha.substring(0, 10))), // Solo fecha corta
                      DataCell(
                          Chip(
                            label: Text(obj.estado.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                            backgroundColor: obj.estado == 'resuelto' ? Colors.green : Colors.orange,
                          )
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Mover a Papelera',
                          onPressed: () {
                            // Acción de Papelera
                            if(obj.id != null) {
                              FirestoreService().moverAPapelera(obj.id!);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Movido a papelera')));
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}