import 'package:flutter/material.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_screen.dart';
import 'ver_ubicacion_screen.dart';

class DetalleObjetoScreen extends StatelessWidget {
  final ObjetoPerdido objeto;

  const DetalleObjetoScreen({super.key, required this.objeto});

  // Función para borrar (Solo dueño)
  void _eliminarReporte(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar reporte?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && objeto.id != null) {
      await FirestoreService().eliminarObjeto(objeto.id!);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte eliminado')),
        );
      }
    }
  }

  // Función para marcar como RESUELTO (Solo dueño)
  void _marcarResuelto(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Caso Cerrado?'),
        content: const Text(
            'El estado cambiará a RESUELTO y la comunidad sabrá que este caso finalizó con éxito.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, Cerrar Caso'),
          ),
        ],
      ),
    );

    if (confirm == true && objeto.id != null) {
      // Importante: Asegúrate que tu FirestoreService().marcarComoEncontrado actualice el estado a 'resuelto'
      await FirestoreService().marcarComoEncontrado(objeto.id!);

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Excelente noticia! Caso resuelto.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Lógica de Estado
    final isResuelto = objeto.estado == 'resuelto';
    final isPerdida = objeto.tipo == 'perdida'; // true = Perdí algo, false = Encontré algo

    // Lógica de Propiedad (Seguridad)
    final currentUser = FirebaseAuth.instance.currentUser;
    final esDueno = currentUser != null && currentUser.uid == objeto.userId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Reporte'),
        actions: [
          // Solo mostramos la opción de borrar si eres el dueño
          if (esDueno)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar reporte',
              onPressed: () => _eliminarReporte(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. IMAGEN GRANDE (Hero Animation)
            Hero(
              tag: objeto.id ?? 'foto',
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  image: objeto.fotoUrl != null && objeto.fotoUrl!.isNotEmpty
                      ? DecorationImage(
                    image: NetworkImage(objeto.fotoUrl!),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: objeto.fotoUrl == null || objeto.fotoUrl!.isEmpty
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_not_supported, size: 60, color: Colors.grey.shade500),
                    const SizedBox(height: 10),
                    Text('Sin foto disponible', style: TextStyle(color: Colors.grey.shade600)),
                  ],
                )
                    : null,
              ),
            ),

            // 2. CONTENIDO
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ETIQUETA DE ESTADO SUPERIOR
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(
                          // Lógica de texto inteligente
                          isResuelto
                              ? '¡CASO RESUELTO!'
                              : (isPerdida ? 'PERDIDO' : 'BUSCO DUEÑO'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        // Lógica de color inteligente
                        backgroundColor: isResuelto
                            ? colors.tertiary // Verde (Resuelto)
                            : (isPerdida ? colors.error : colors.primary), // Naranja o Azul
                      ),
                      Text(
                        objeto.fecha.length > 10 ? objeto.fecha.substring(0, 10) : objeto.fecha,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // TÍTULO
                  Text(
                    objeto.titulo,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // UBICACIÓN
                  Row(
                    children: [
                      Icon(Icons.location_on, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: objeto.latitud != null
                            ? InkWell(
                          onTap: () {
                            // NAVEGACIÓN REAL AL MAPA
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VerUbicacionScreen(
                                  latitud: objeto.latitud!,
                                  longitud: objeto.longitud!,
                                  titulo: objeto.titulo,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "Ver ubicación en el mapa",
                            style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.bold
                            ),
                          ),
                        )
                            : Text(
                          objeto.ubicacion,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 30),

                  // DESCRIPCIÓN
                  Text(
                    "Descripción",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    objeto.descripcion,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 30),

                  // SECCIÓN DE CONTACTO
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colors.primary,
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Contacto del Reporte", style: TextStyle(fontSize: 12)),
                              Text(
                                objeto.contacto,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // BOTÓN DE ACCIÓN (SOLO DUEÑO Y SI NO ESTÁ RESUELTO)
                  if (!isResuelto && esDueno)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.tertiary, // Verde Éxito
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _marcarResuelto(context),
                        icon: const Icon(Icons.check_circle),
                        label: Text(
                          isPerdida ? "¡YA LO RECUPERÉ!" : "¡YA LO ENTREGUÉ!",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  else if (!esDueno && !isResuelto)
                  // Mensaje para visitantes
                    Center(
                      child: Text(
                        "¿Tienes información? ¡Contacta al usuario arriba!",
                        style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                      ),
                    ),

                  const SizedBox(height: 50),

                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: (!esDueno && !isResuelto)
          ? FloatingActionButton.extended(
        onPressed: () {
          final miId = currentUser!.uid;
          final chatId = FirestoreService().getChatId(objeto.id!, miId);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                chatId: chatId,
                objetoId: objeto.id!,
                otroUsuarioId: objeto.userId, // El dueño
                tituloObjeto: objeto.titulo,
              ),
            ),
          );
        },
        icon: const Icon(Icons.chat),
        label: const Text('Contactar al Dueño'),
        backgroundColor: colors.primary,
      )
          : null,
    );
  }
}