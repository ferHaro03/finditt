import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:finditt/config/categorias_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:latlong2/latlong.dart';
import 'seleccionar_ubicacion_screen.dart';

class CrearObjetoScreen extends StatefulWidget {
  const CrearObjetoScreen({super.key});

  @override
  State<CrearObjetoScreen> createState() => _CrearObjetoScreenState();
}

class _CrearObjetoScreenState extends State<CrearObjetoScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _esPerdida = true; // true = Perdí, false = Encontré

  final _tituloController = TextEditingController();
  final _descController = TextEditingController();
  final _ubicacionController = TextEditingController();
  String _categoriaSeleccionada = 'Otros';

  File? _imagenSeleccionada;
  final ImagePicker _picker = ImagePicker();

  double? _latitudSeleccionada;
  double? _longitudSeleccionada;

  Future<void> _seleccionarFoto(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagenSeleccionada = File(pickedFile.path);
      });
    }
  }

  Future<String?> _subirFotoAFirebase(File imagen) async {
    try {
      final String nombreFoto = DateTime.now().millisecondsSinceEpoch.toString();

      final Reference ref = FirebaseStorage.instance
          .ref()
          .child('objetos')
          .child('$nombreFoto.jpg');
      final UploadTask uploadTask = ref.putFile(imagen);
      final TaskSnapshot snapshot = await uploadTask;

      final String url = await snapshot.ref.getDownloadURL();
      return url;
    } catch (e) {
      print("Error subiendo foto: $e");
      return null;
    }
  }

  Future<void> _guardarObjeto() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');

      String? urlFoto;

      if (_imagenSeleccionada != null) {
        // Subimos la foto y esperamos la URL
        urlFoto = await _subirFotoAFirebase(_imagenSeleccionada!);
        if (urlFoto == null) throw Exception('Falló la subida de la imagen');
      }

      final nuevoObjeto = ObjetoPerdido(
        titulo: _tituloController.text,
        descripcion: _descController.text,
        fecha: DateTime.now().toIso8601String(),
        ubicacion: _ubicacionController.text,
        latitud: _latitudSeleccionada,
        longitud: _longitudSeleccionada,
        contacto: 'ChatApp',
        estado: 'pendiente', // Siempre nace pendiente
        tipo: _esPerdida ? 'perdida' : 'hallazgo',
        fotoUrl: urlFoto, // Guardamos la URL de la nube
        categoria: _categoriaSeleccionada,
        userId: user.uid,
      );

      await FirestoreService().agregarObjeto(nuevoObjeto);

      if (mounted) {
        final mensaje = _esPerdida
            ? 'Reporte publicado con foto. ¡Ojalá aparezca pronto!'
            : '¡Gracias por reportar! Tu foto ayudará mucho.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensaje), backgroundColor: _esPerdida ? Colors.orange : Colors.teal),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Reporte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("¿Cuál es la situación?", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildTipoButton(titulo: "Perdí algo", esPerdida: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTipoButton(titulo: "Encontré algo", esPerdida: false)),
                ],
              ),
              const SizedBox(height: 20),

              // ÁREA DE FOTO
              GestureDetector(
                onTap: () => _mostrarOpcionesFoto(context),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                    image: _imagenSeleccionada != null
                        ? DecorationImage(image: FileImage(_imagenSeleccionada!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _imagenSeleccionada == null
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 40, color: Colors.grey.shade600),
                      const SizedBox(height: 8),
                      const Text('Agregar Foto (Recomendado)'),
                    ],
                  )
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // CATEGORÍA
              DropdownButtonFormField<String>(
                value: _categoriaSeleccionada,
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(
                    CategoriasConfig.getIcono(_categoriaSeleccionada),
                    color: Theme.of(context).primaryColor,
                    size: 24,
                  ),
                ),
                items: CategoriasConfig.listaNombres.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(cat),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _categoriaSeleccionada = val!),
              ),
              const SizedBox(height: 15),

              // FORMULARIO
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(
                    labelText: _esPerdida ? '¿Qué perdiste?' : '¿Qué encontraste?',
                    prefixIcon: const Icon(Icons.title)
                ),
                validator: (val) => val!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 15),
              //UBICACIÓN
              InkWell(
                onTap: () async {
                  final LatLng? resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SeleccionarUbicacionScreen()),
                  );

                  if (resultado != null) {
                    setState(() {
                      _latitudSeleccionada = resultado.latitude;
                      _longitudSeleccionada = resultado.longitude;
                      // CAMBIO: Texto más amigable
                      _ubicacionController.text = "Ubicación Guardada ✓";
                    });
                  }
                },
                child: AbsorbPointer( // Evita que salga el teclado al tocar
                  child: TextFormField(
                    controller: _ubicacionController,
                    decoration: InputDecoration(
                      labelText: 'Ubicación (Toca para abrir mapa)',
                      prefixIcon: const Icon(Icons.map, color: Colors.blue),
                      suffixIcon: _latitudSeleccionada != null
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) => val!.isEmpty ? 'Selecciona una ubicación' : null,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const SizedBox(height: 15),
              TextFormField(
                controller: _ubicacionController,
                decoration: InputDecoration(
                    labelText: _esPerdida ? '¿Dónde lo viste por última vez?' : '¿Dónde lo encontraste?',
                    prefixIcon: const Icon(Icons.pin_drop_outlined)
                ),
                validator: (val) => val!.isEmpty ? 'La ubicación es clave' : null,
              ),
              const SizedBox(height: 30),

              // BOTÓN GUARDAR
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _guardarObjeto,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _esPerdida
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.tertiary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Icon(_esPerdida ? Icons.campaign : Icons.volunteer_activism),
                label: Text(
                  _isLoading ? 'Subiendo foto...' : (_esPerdida ? 'REPORTAR PÉRDIDA' : 'REPORTAR HALLAZGO'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipoButton({required String titulo, required bool esPerdida}) {
    final isSelected = _esPerdida == esPerdida;
    final colorActivo = esPerdida
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.tertiary;

    return InkWell(
      onTap: () => setState(() => _esPerdida = esPerdida),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? colorActivo.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorActivo : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              esPerdida ? Icons.search_off : Icons.check_circle_outline,
              color: isSelected ? colorActivo : Colors.grey,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              titulo,
              style: TextStyle(
                color: isSelected ? colorActivo : Colors.grey.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarOpcionesFoto(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar Foto'),
              onTap: () { Navigator.pop(ctx); _seleccionarFoto(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de Galería'),
              onTap: () { Navigator.pop(ctx); _seleccionarFoto(ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }
}