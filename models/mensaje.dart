class Mensaje {
  final String senderId;
  final String texto;
  final DateTime fecha;

  Mensaje({
    required this.senderId,
    required this.texto,
    required this.fecha
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'texto': texto,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory Mensaje.fromMap(Map<String, dynamic> map) {
    return Mensaje(
      senderId: map['senderId'] ?? '',
      texto: map['texto'] ?? '',
      fecha: DateTime.tryParse(map['fecha'] ?? '') ?? DateTime.now(),
    );
  }
}