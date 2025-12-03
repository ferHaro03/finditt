import 'package:flutter/material.dart';

class CategoriasConfig {
  static final Map<String, IconData> iconos = {
    'Llaves': Icons.vpn_key,
    'Mochila': Icons.backpack,
    'Cartera': Icons.account_balance_wallet,
    'Celular': Icons.smartphone,
    'Audífonos': Icons.headphones,
    'Ropa': Icons.checkroom,
    'Documentos': Icons.description,
    'Mascota': Icons.pets,
    'Otros': Icons.category,
  };

  // Lista solo de nombres para los Dropdowns
  static List<String> get listaNombres => iconos.keys.toList();

  static IconData getIcono(String categoria) {
    return iconos[categoria] ?? Icons.category;
  }
}