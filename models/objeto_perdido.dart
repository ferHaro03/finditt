class ObjetoPerdido {
  final String? id;
  final String titulo;
  final String descripcion;
  final String fecha;
  final String ubicacion;
  final String contacto;
  final String? fotoUrl;
  final String categoria;
  final String userId;
  final String tipo;
  final String estado;
  final double? latitud;
  final double? longitud;
  final bool eliminado;

  ObjetoPerdido({
    this.id,
    required this.titulo,
    required this.descripcion,
    required this.fecha,
    required this.ubicacion,
    required this.contacto,
    this.fotoUrl,
    this.categoria = 'Otros',
    required this.userId,
    required this.tipo,
    this.estado = 'pendiente',
    this.latitud,
    this.longitud,
    this.eliminado = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha': fecha,
      'ubicacion': ubicacion,
      'contacto': contacto,
      'fotoUrl': fotoUrl,
      'categoria': categoria,
      'userId': userId,
      'tipo': tipo,
      'estado': estado,
      'latitud': latitud,
      'longitud': longitud,
      'eliminado': eliminado,
    };
  }

  factory ObjetoPerdido.fromMap(Map<String, dynamic> map, String docId) {
    return ObjetoPerdido(
      id: docId,
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      fecha: map['fecha'] ?? '',
      ubicacion: map['ubicacion'] ?? '',
      contacto: map['contacto'] ?? '',
      fotoUrl: map['fotoUrl'],
      categoria: map['categoria'] ?? 'Otros',
      userId: map['userId'] ?? '',
      tipo: map['tipo'] ?? 'perdida',
      estado: map['estado'] ?? 'pendiente',
      latitud: map['latitud'],
      longitud: map['longitud'],
      eliminado: map['eliminado'] ?? false,
    );
  }
}