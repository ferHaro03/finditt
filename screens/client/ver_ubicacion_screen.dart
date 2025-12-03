import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class VerUbicacionScreen extends StatelessWidget {
  final double latitud;
  final double longitud;
  final String titulo;

  const VerUbicacionScreen({
    super.key,
    required this.latitud,
    required this.longitud,
    required this.titulo,
  });

  @override
  Widget build(BuildContext context) {
    final punto = LatLng(latitud, longitud);

    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: punto,
          initialZoom: 16.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'mx.edu.ittepic.finditt', // Tu paquete
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: punto,
                width: 80,
                height: 80,
                child: Column(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 50),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
                      ),
                      child: const Text("Aquí", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}