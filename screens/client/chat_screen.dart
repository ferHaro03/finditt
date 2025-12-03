import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finditt/models/mensaje.dart';
import 'package:finditt/services/firestore_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String objetoId;
  final String otroUsuarioId; // ID del dueño (o del interesado si eres el dueño)
  final String tituloObjeto;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.objetoId,
    required this.otroUsuarioId,
    required this.tituloObjeto,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _mensajeController = TextEditingController();
  final _auth = FirebaseAuth.instance;

  void _enviar() {
    if (_mensajeController.text.trim().isEmpty) return;

    final miId = _auth.currentUser!.uid;
    final msg = Mensaje(
      senderId: miId,
      texto: _mensajeController.text.trim(),
      fecha: DateTime.now(),
    );

    final participantes = [miId, widget.otroUsuarioId];

    FirestoreService().enviarMensaje(
        widget.chatId,
        msg,
        widget.objetoId,
        participantes,
        widget.tituloObjeto
    );

    _mensajeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final miId = _auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chat', style: TextStyle(fontSize: 16)),
            Text(widget.tituloObjeto, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
          ],
        ),
      ),
      body: Column(
        children: [
          // ÁREA DE MENSAJES
          Expanded(
            child: StreamBuilder<List<Mensaje>>(
              stream: FirestoreService().getMensajes(widget.chatId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final mensajes = snapshot.data!;
                if (mensajes.isEmpty) {
                  return const Center(child: Text("Inicia la conversación..."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: mensajes.length,
                  itemBuilder: (context, index) {
                    final msg = mensajes[index];
                    final esMio = msg.senderId == miId;

                    return Align(
                      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: esMio ? Theme.of(context).primaryColor : Colors.grey.shade300,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(12),
                            topRight: const Radius.circular(12),
                            bottomLeft: esMio ? const Radius.circular(12) : Radius.zero,
                            bottomRight: esMio ? Radius.zero : const Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          msg.texto,
                          style: TextStyle(color: esMio ? Colors.white : Colors.black87),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ÁREA DE ESCRITURA
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mensajeController,
                    decoration: InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _enviar,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}