import 'package:flutter/material.dart';

class AppColors {
  // Colores institucionales
  static const Color verde = Color(0xFF007A3D);
  static const Color amarillo = Color(0xFFFFD700);
  static const Color rojo = Color(0xFFFF0000);

  // Colores de estado / urgencia
  static const Color urgente = Color(0xFFFF0000);   // rojo — hoy o vencida
  static const Color proximo = Color(0xFFFFD700);   // amarillo — mañana
  static const Color seguro = Color(0xFF007A3D);    // verde — varios días

  // Gradientes para tarjetas
  static const List<Color> gradienteVerde = [Color(0xFF007A3D), Color(0xFF00B85C)];
  static const List<Color> gradienteAmarillo = [Color(0xFFD4A800), Color(0xFFFFD700)];
  static const List<Color> gradienteRojo = [Color(0xFFCC0000), Color(0xFFFF4444)];
  static const List<Color> gradienteAzul = [Color(0xFF1565C0), Color(0xFF2196F3)];
  static const List<Color> gradienteMorado = [Color(0xFF6A1B9A), Color(0xFF9C27B0)];

  /// Dado un colorHex, devuelve el gradiente correspondiente
  static List<Color> gradientePara(String colorHex) {
    switch (colorHex) {
      case '0xFF007A3D': return gradienteVerde;
      case '0xFFFFD700': return gradienteAmarillo;
      case '0xFFFF0000': return gradienteRojo;
      case '0xFF2196F3': return gradienteAzul;
      case '0xFF9C27B0': return gradienteMorado;
      default: return gradienteVerde;
    }
  }

  /// Color de urgencia según días restantes
  static Color urgenciaPor(DateTime fechaEntrega) {
    final diff = fechaEntrega.difference(DateTime.now()).inDays;
    if (diff < 0) return urgente;
    if (diff == 0) return urgente;
    if (diff == 1) return proximo;
    return seguro;
  }

  /// Etiqueta de urgencia
  static String etiquetaUrgencia(DateTime fechaEntrega) {
    final diff = fechaEntrega.difference(DateTime.now()).inDays;
    if (diff < 0) return '¡Vencida!';
    if (diff == 0) return '¡Hoy!';
    if (diff == 1) return 'Mañana';
    return 'En $diff días';
  }
}
