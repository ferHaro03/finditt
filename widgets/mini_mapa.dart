import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:finditt/models/objeto_perdido.dart';

class MiniMapaITT extends StatefulWidget {
  // Opcional: Recibir lista de objetos para mostrar pines
  final List<ObjetoPerdido> objetos;

  const MiniMapaITT({super.key, this.objetos = const []});

  @override
  State<MiniMapaITT> createState() => _MiniMapaITTState();
}

class _MiniMapaITTState extends State<MiniMapaITT> {
  // Coordenada del ITT
  final LatLng ittLocation = const LatLng(21.478764003531623, -104.86534876489499);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: ittLocation,
            initialZoom: 16.0,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'mx.edu.ittepic.finditt',
            ),
            MarkerLayer(
              markers: [
                // 1. Marcador del ITT (Fijo)
                Marker(
                  point: ittLocation,
                  width: 80,
                  height: 80,
                  child: Column(
                    children: [
                      const Icon(Icons.school, color: Colors.indigo, size: 40),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [BoxShadow(blurRadius: 2, color: Colors.black26)],
                        ),
                        child: const Text("ITT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                    ],
                  ),
                ),
                // 2. Marcadores dinámicos de los objetos perdidos
                ...widget.objetos.map((obj) {
                  if (obj.latitud == null || obj.longitud == null) return null;
                  final esPerdido = obj.estado == 'perdido';
                  return Marker(
                    point: LatLng(obj.latitud!, obj.longitud!),
                    width: 40,
                    height: 40,
                    child: Icon(
                        Icons.location_on,
                        color: esPerdido ? Colors.red : Colors.green,
                        size: 30
                    ),
                  );
                }).whereType<Marker>(), // Filtramos los nulos
              ],
            ),
          ],
        ),
      ),
    );
  }
}