import 'package:flutter/material.dart';
import 'crear_objeto_screen.dart';
import 'package:finditt/models/objeto_perdido.dart';
import 'package:finditt/services/firestore_service.dart';
import 'package:finditt/widgets/objeto_card.dart';
import 'detalle_objeto_screen.dart';
import 'package:finditt/config/categorias_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'perfil_screen.dart';
import 'lista_chats_screen.dart';
import 'package:finditt/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _busqueda = '';
  String _filtroEstado = 'todos';
  String _filtroCategoria = 'Todas';

  // Controlador de Foco para la barra de búsqueda
  final FocusNode _searchFocus = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() { setState(() {}); });
    _escucharMensajesEntrantes();
  }

  // --- FUNCIÓN ESPÍA DE MENSAJES ---
  void _escucharMensajesEntrantes() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Escuchamos la colección 'chats' donde yo participo
    FirebaseFirestore.instance
        .collection('chats')
        .where('participantes', arrayContains: user.uid)
        .snapshots()
        .listen((snapshot) {

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final data = change.doc.data();
          if (data == null) continue;

          final ultimoMensaje = data['ultimoMensaje'] as String;
          final fechaUltimo = data['fechaUltimo'] as String;
          final ultimoSenderId = data['ultimoSenderId'] ?? '';

          if (ultimoSenderId == user.uid) continue;

          NotificationService().mostrarNotificacion(
            id: 1,
            titulo: 'Nuevo Mensaje en FindITT',
            cuerpo: 'Alguien escribió: "$ultimoMensaje"',
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        elevation: 0,
        title: _buildAnimatedSearchBar(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              _buildFilterChips(),
              _buildCategoryList(),
            ],
          ),
        ),
      ),

      body: StreamBuilder<List<ObjetoPerdido>>(
        stream: FirestoreService().getObjetos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay objetos reportados aún.'));
          }

          final todosLosObjetos = snapshot.data!;
          final objetosFiltrados = todosLosObjetos.where((obj) {
            if (_filtroEstado != 'todos' && obj.estado.toLowerCase() != _filtroEstado) return false;
            if (_filtroCategoria != 'Todas' && obj.categoria != _filtroCategoria) return false;
            if (_busqueda.isNotEmpty) {
              final texto = _busqueda.toLowerCase();
              return obj.titulo.toLowerCase().contains(texto) ||
                  obj.descripcion.toLowerCase().contains(texto);
            }
            return true;
          }).toList();

          if (objetosFiltrados.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 60, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 10),
                  const Text('No hay resultados.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: objetosFiltrados.length,
            itemBuilder: (context, index) {
              final objeto = objetosFiltrados[index];
              return ObjetoCard(
                objeto: objeto,
                onTap: () {
                  _searchFocus.unfocus();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetalleObjetoScreen(objeto: objeto),
                    ),
                  );
                },
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _searchFocus.unfocus();
          Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CrearObjetoScreen())
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAnimatedSearchBar() {
    final isFocused = _searchFocus.hasFocus;
    final primaryColor = Theme.of(context).primaryColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 45, // Un poco más alta para que respire
      decoration: BoxDecoration(
        color: isFocused ? Colors.white : Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
        ),
      ),
      child: TextField(
        focusNode: _searchFocus,
        controller: _searchController,
        style: TextStyle(
            color: isFocused ? primaryColor : Colors.white,
            fontSize: 16
        ),
        cursorColor: isFocused ? primaryColor : Colors.white,
        decoration: InputDecoration(
          filled: false,
          hintText: 'Buscar...',
          hintStyle: TextStyle(
              color: isFocused ? primaryColor.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.7)
          ),
          prefixIcon: Icon(
              Icons.search,
              color: isFocused ? primaryColor : Colors.white70
          ),
          suffixIcon: _busqueda.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.close, color: isFocused ? primaryColor : Colors.white),
            onPressed: () {
              _searchController.clear();
              setState(() => _busqueda = '');
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        onChanged: (val) => setState(() => _busqueda = val),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _filterOption('Todos', 'todos'),
          const SizedBox(width: 10),
          _filterOption('Perdidos', 'perdido'),
          const SizedBox(width: 10),
          _filterOption('Encontrados', 'encontrado'),
        ],
      ),
    );
  }

  Widget _filterOption(String label, String valor) {
    final isSelected = _filtroEstado == valor;
    final primaryColor = Theme.of(context).primaryColor;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() => _filtroEstado = valor);
      },
      selectedColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? primaryColor : Colors.white,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      backgroundColor: primaryColor,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? Colors.transparent : Colors.white,
          width: 1,
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildCategoryList() {
    final listaCategorias = ['Todas', ...CategoriasConfig.listaNombres];
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      height: 60,
      color: primaryColor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: listaCategorias.length,
        itemBuilder: (context, index) {
          final categoria = listaCategorias[index];
          final isSelected = _filtroCategoria == categoria;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(categoria),
              avatar: categoria == 'Todas'
                  ? null
                  : Icon(
                  CategoriasConfig.getIcono(categoria),
                  size: 16,
                  color: isSelected ? primaryColor : Colors.white
              ),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() => _filtroCategoria = selected ? categoria : 'Todas');
              },
              backgroundColor: primaryColor,
              selectedColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? primaryColor : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: isSelected ? Colors.transparent : Colors.white,
                  width: 1,
                ),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawer() {
    final user = FirebaseAuth.instance.currentUser;
    final primaryColor = Theme.of(context).primaryColor;

    return Drawer(
      child: Column(
        children: [
          // CABECERA CON DATOS DEL USUARIO
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: primaryColor),
            accountName: const Text(
              "Bienvenido",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? 'Usuario invitado'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user?.email?.substring(0, 1).toUpperCase() ?? 'U',
                style: TextStyle(fontSize: 30, color: primaryColor),
              ),
            ),
          ),

          // OPCIONES DEL MENÚ
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Inicio'),
            onTap: () => Navigator.pop(context),
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mi Perfil'),
            enabled: true, // ¡Activado!
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PerfilScreen())
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Mis Mensajes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ListaChatsScreen()));
            },
          ),

          const Spacer(),
          const Divider(),

          // BOTÓN CERRAR SESIÓN
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

}