import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finditt/services/firestore_service.dart';
import 'chat_screen.dart';

class ListaChatsScreen extends StatelessWidget {
  const ListaChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final miId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Mensajes')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getMisChats(miId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final chats = snapshot.data!.docs;

          if (chats.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text('No tienes conversaciones activas'),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (ctx, i) => const Divider(),
            itemBuilder: (context, index) {
              final chatData = chats[index].data() as Map<String, dynamic>;
              final chatId = chats[index].id;

              // Identificar al "otro" usuario
              final participantes = List<String>.from(chatData['participantes'] ?? []);
              final otroUsuarioId = participantes.firstWhere((id) => id != miId, orElse: () => 'Desconocido');

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                    chatData['tituloObjeto'] ?? 'Objeto sin nombre',
                    style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                subtitle: Text(
                    chatData['ultimoMensaje'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        chatId: chatId,
                        objetoId: chatData['objetoId'],
                        otroUsuarioId: otroUsuarioId,
                        tituloObjeto: chatData['tituloObjeto'] ?? 'Chat',
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}