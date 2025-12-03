import 'package:flutter/material.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:finditt/models/objeto_perdido.dart';

class AdminPapeleraScreen extends StatelessWidget {
  const AdminPapeleraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Papelera de Reciclaje"), automaticallyImplyLeading: false, backgroundColor: Colors.grey[800]),
      body: StreamBuilder<List<ObjetoPerdido>>(
        stream: FirestoreService().getPapelera(), // <--- Usamos el stream de papelera
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final objetos = snapshot.data!;

          if (objetos.isEmpty) return const Center(child: Text("La papelera está vacía"));

          return ListView.builder(
            itemCount: objetos.length,
            itemBuilder: (context, index) {
              final obj = objetos[index];
              return Card(
                child: ListTile(
                  title: Text(obj.titulo, style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)),
                  subtitle: Text("Eliminado el: ${obj.fecha}"), // Aquí idealmente guardarías fecha de eliminación
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.restore, color: Colors.blue),
                        tooltip: 'Restaurar',
                        onPressed: () {
                          FirestoreService().restaurarObjeto(obj.id!);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.red),
                        tooltip: 'Eliminar DEFINITIVO',
                        onPressed: () {
                          // Diálogo de confirmación
                          showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("¿Eliminar para siempre?"),
                                content: const Text("Esta acción no se puede deshacer."),
                                actions: [
                                  TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text("Cancelar")),
                                  TextButton(onPressed: () {
                                    FirestoreService().eliminarDefinitivo(obj.id!);
                                    Navigator.pop(ctx);
                                  }, child: const Text("ELIMINAR", style: TextStyle(color: Colors.red))),
                                ],
                              )
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}