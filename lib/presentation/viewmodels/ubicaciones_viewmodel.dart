import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/ubicacion_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/ubicaciones_service.dart';

class UbicacionesViewModel extends ChangeNotifier {
  final UbicacionService _service;

  UbicacionesViewModel(this._service);

  List<Ubicacion> ubicaciones = [];
  bool cargando = false;
  bool cargandoMas = false;
  bool hayMas = true;
  bool sinConexion = false;
  String? mensajeError;
  String? errorCargarMas;

  int _pagina = 1;

  bool get vacio => !cargando && mensajeError == null && ubicaciones.isEmpty;

  Future<void> cargarInicial() async {
    _pagina = 1;
    hayMas = true;
    ubicaciones = [];
    mensajeError = null;
    errorCargarMas = null;
    sinConexion = false;
    cargando = true;
    notifyListeners();

    try {
      final respuesta = await _service.obtenerUbicaciones(pagina: 1);
      ubicaciones = respuesta.resultados;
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
      final respuesta = await _service.obtenerUbicaciones(pagina: _pagina);
      ubicaciones = [...ubicaciones, ...respuesta.resultados];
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