import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';
class Textos {
  static String estado(String valor) {
    switch (valor.toLowerCase()) {
      case 'alive':
        return 'Vivo';
      case 'dead':
        return 'Muerto';
      default:
        return 'Desconocido';
    }
  }

  static Color colorEstado(String valor) {
    switch (valor.toLowerCase()) {
      case 'alive':
        return AppColores.vivo;
      case 'dead':
        return AppColores.muerto;
      default:
        return AppColores.desconocido;
    }
  }

  static String genero(String valor) {
    switch (valor.toLowerCase()) {
      case 'female':
        return 'Femenino';
      case 'male':
        return 'Masculino';
      case 'genderless':
        return 'Sin género';
      default:
        return 'Desconocido';
    }
  }

  static String noDisponible(String valor) {
    if (valor.trim().isEmpty || valor.toLowerCase() == 'unknown') {
      return 'Desconocido';
    }
    return valor;
  }
}
