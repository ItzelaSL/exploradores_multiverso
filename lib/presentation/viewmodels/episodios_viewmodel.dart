import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/episodio_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/episodio_service.dart';

class EpisodiosViewModel extends ChangeNotifier {
  final EpisodioService _service;

  EpisodiosViewModel(this._service);

  List<Episodio> episodios = [];
  bool cargando = false;
  bool cargandoMas = false;
  bool hayMas = true;
  bool sinConexion = false;
  String? mensajeError;
  String? errorCargarMas;

  int _pagina = 1;

  bool get vacio => !cargando && mensajeError == null && episodios.isEmpty;

  Future<void> cargarInicial() async {
    _pagina = 1;
    hayMas = true;
    episodios = [];
    mensajeError = null;
    errorCargarMas = null;
    sinConexion = false;
    cargando = true;
    notifyListeners();

    try {
      final respuesta = await _service.obtenerEpisodios(pagina: 1);
      episodios = respuesta.resultados;
      hayMas = respuesta.hayMas;
      _pagina = 2;
    } on ApiException catch (e) {
      mensajeError = e.mensaje;
      sinConexion = e.sinConexion;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> cargarMas() async {
    if (cargando || cargandoMas || !hayMas || mensajeError != null) return;

    cargandoMas = true;
    errorCargarMas = null;
    notifyListeners();

    try {
      final respuesta = await _service.obtenerEpisodios(pagina: _pagina);
      episodios = [...episodios, ...respuesta.resultados];
      hayMas = respuesta.hayMas;
      _pagina++;
    } on ApiException catch (e) {
      errorCargarMas = e.mensaje;
    } finally {
      cargandoMas = false;
      notifyListeners();
    }
  }
}