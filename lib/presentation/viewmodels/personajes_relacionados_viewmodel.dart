import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/personaje_service.dart';

class PersonajesRelacionadosViewModel extends ChangeNotifier {
  final PersonajeService _service;

  PersonajesRelacionadosViewModel(this._service);

  List<Personaje> personajes = [];
  bool cargando = false;
  bool sinConexion = false;
  String? mensajeError;
  List<int> _ids = [];
  int _solicitud = 0;

  Future<void> cargar(List<int> ids) async {
    final solicitud = ++_solicitud;
    _ids = ids;
    personajes = [];
    mensajeError = null;
    sinConexion = false;
    cargando = true;
    notifyListeners();

    try {
      final resultado = await _service.obtenerPorIds(ids);
      if (solicitud != _solicitud) return;
      personajes = resultado;
    } on ApiException catch (e) {
      if (solicitud != _solicitud) return;
      mensajeError = e.mensaje;
      sinConexion = e.sinConexion;
    } finally {
      if (solicitud == _solicitud) {
        cargando = false;
        notifyListeners();
      }
    }
  }

  Future<void> reintentar() => cargar(_ids);
}
