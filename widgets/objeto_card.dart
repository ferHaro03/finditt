import 'package:flutter/material.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/config/categorias_config.dart';

class ObjetoCard extends StatelessWidget {
  final ObjetoPerdido objeto;
  final VoidCallback? onTap;

  const ObjetoCard({super.key, required this.objeto, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // --- LÓGICA DE ETIQUETAS ---
    String textoEtiqueta;
    Color colorEtiqueta;

    if (objeto.estado == 'resuelto') {
      // CASO 1: YA SE RECLAMÓ (VERDE)
      textoEtiqueta = '¡ENCONTRADO!';
      colorEtiqueta = colors.tertiary; // Verde
    } else if (objeto.tipo == 'perdida') {
      // CASO 2: ALGUIEN LO PERDIÓ (NARANJA)
      textoEtiqueta = 'PERDIDO';
      colorEtiqueta = colors.error; // Naranja
    } else {
      // CASO 3: ALGUIEN LO ENCONTRÓ Y BUSCA AL DUEÑO (AZUL)
      textoEtiqueta = 'BUSCO DUEÑO';
      colorEtiqueta = colors.primary; // Azul
    }

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FOTO / ICONO
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  image: objeto.fotoUrl != null && objeto.fotoUrl!.isNotEmpty
                      ? DecorationImage(
                      image: NetworkImage(objeto.fotoUrl!), fit: BoxFit.cover)
                      : null,
                ),
                child: objeto.fotoUrl == null || objeto.fotoUrl!.isEmpty
                    ? Icon(CategoriasConfig.getIcono(objeto.categoria),
                    size: 40, color: colors.primary.withValues(alpha: 0.5))
                    : null,
              ),
              const SizedBox(width: 16),

              // INFO
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            objeto.titulo,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // ETIQUETA DINÁMICA
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorEtiqueta,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            textoEtiqueta,
                            style: const TextStyle(
                                fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    // ... Resto de la tarjeta (descripción y ubicación) igual ...
                    const SizedBox(height: 4),
                    Text(objeto.descripcion, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: colors.primary),
                        const SizedBox(width: 4),
                        Expanded(child: Text(objeto.ubicacion, style: TextStyle(fontSize: 12, color: colors.primary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
