import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/models/mensaje.dart';

class FirestoreService {
  final CollectionReference _collection =
  FirebaseFirestore.instance.collection('objetos');

  Stream<List<ObjetoPerdido>> getObjetos() {
    return _collection
        //.where('eliminado', isEqualTo: false)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      final lista = snapshot.docs.map((doc) {
        return ObjetoPerdido.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      return lista.where((objeto) => objeto.eliminado == false).toList();
    });
  }

  Stream<List<ObjetoPerdido>> getPapelera() {
    return _collection
        .where('eliminado', isEqualTo: true)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ObjetoPerdido.fromMap(d.data() as Map<String, dynamic>, d.id)).toList());
  }

  Future<void> moverAPapelera(String id) {
    return _collection.doc(id).update({'eliminado': true});
  }

  Future<void> restaurarObjeto(String id) {
    return _collection.doc(id).update({'eliminado': false});
  }

  Future<void> eliminarDefinitivo(String id) {
    return _collection.doc(id).delete();
  }

  // Guardar un nuevo reporte
  Future<void> agregarObjeto(ObjetoPerdido objeto) {
    return _collection.add(objeto.toMap());
  }

  // Eliminar un reporte (Solo Admin o Dueño)
  Future<void> eliminarObjeto(String id) {
    return _collection.doc(id).delete();
  }

  // Cambiar estado a 'resuelto'
  Future<void> marcarComoEncontrado(String id) {
    return FirebaseFirestore.instance.collection('objetos').doc(id).update({
      'estado': 'resuelto'
    });
  }

  // --- SECCIÓN DE CHAT ---

  // Un chat se define por el Objeto + El Interesado.
  // Así el dueño puede tener chats separados con distintas personas por el mismo objeto.
  String getChatId(String objetoId, String interesadoId) {
    return '${objetoId}_$interesadoId';
  }

  // Enviar Mensaje
  Future<void> enviarMensaje(
      String chatId,
      Mensaje mensaje,
      String objetoId,
      List<String> participantes,
      String tituloObjeto // <--- NUEVO
      ) async {
    final chatRef = FirebaseFirestore.instance.collection('chats').doc(chatId);

    await chatRef.set({
      'objetoId': objetoId,
      'participantes': participantes,
      'ultimoMensaje': mensaje.texto,
      'fechaUltimo': mensaje.fecha.toIso8601String(),
      'tituloObjeto': tituloObjeto,
      'ultimoSenderId': mensaje.senderId,
    }, SetOptions(merge: true));

    await chatRef.collection('mensajes').add(mensaje.toMap());
  }

  // Obtener mis conversaciones
  Stream<QuerySnapshot> getMisChats(String userId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('participantes', arrayContains: userId)
        .orderBy('fechaUltimo', descending: true)
        .snapshots();
  }

  // Leer Mensajes (Stream)
  Stream<List<Mensaje>> getMensajes(String chatId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('mensajes')
        .orderBy('fecha', descending: false) // Orden cronológico (antiguos arriba)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Mensaje.fromMap(doc.data())).toList();
    });
  }

}