import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/episodio_model.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/episodio_service.dart';
import 'package:exploradores_multiverso/core/services/personaje_service.dart';

class EpisodiosPersonajeViewModel extends ChangeNotifier {
  final PersonajeService _personajes;
  final EpisodioService _episodios;

  EpisodiosPersonajeViewModel(this._personajes, this._episodios);

  List<Episodio> episodios = [];
  bool cargando = false;
  bool sinConexion = false;
  String? mensajeError;
  Personaje? _personaje;
  int _solicitud = 0;

  Future<void> cargar(Personaje personaje) async {
    final solicitud = ++_solicitud;
    _personaje = personaje;
    episodios = [];
    mensajeError = null;
    sinConexion = false;
    cargando = true;
    notifyListeners();

    try {
      var ids = personaje.idsEpisodios;
      if (ids.isEmpty && personaje.totalEpisodios > 0) {
        final desdeApi = await _personajes.obtenerPorIds([personaje.id]);
        if (desdeApi.isNotEmpty) ids = desdeApi.first.idsEpisodios;
      }
      final resultado = await _episodios.obtenerPorIds(ids);
      if (solicitud != _solicitud) return;
      episodios = resultado;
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

  Future<void> reintentar() async {
    final p = _personaje;
    if (p != null) await cargar(p);
  }
}
