import 'dart:async';
import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/personaje_service.dart';

class PersonajesViewModel extends ChangeNotifier {
  final PersonajeService _service;

  PersonajesViewModel(this._service);

  List<Personaje> personajes = [];
  bool cargando = false;
  bool cargandoMas = false;
  bool hayMas = true;
  bool sinConexion = false;
  String? mensajeError;
  String? errorCargarMas;
  String busqueda = '';

  int _pagina = 1;
  int _solicitud = 0;
  Timer? _debounce;

  bool get vacio => !cargando && mensajeError == null && personajes.isEmpty;

  Future<void> cargarInicial() async {
    final solicitud = ++_solicitud;
    _pagina = 1;
    hayMas = true;
    personajes = [];
    mensajeError = null;
    errorCargarMas = null;
    sinConexion = false;
    cargando = true;
    notifyListeners();

    try {
      final respuesta = await _service.obtenerPersonajes(pagina: 1, nombre: busqueda);
      if (solicitud != _solicitud) return;
      personajes = respuesta.resultados;
      hayMas = respuesta.hayMas;
      _pagina = 2;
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

  Future<void> cargarMas() async {
    if (cargando || cargandoMas || !hayMas || mensajeError != null) return;

    final solicitud = _solicitud;
    cargandoMas = true;
    errorCargarMas = null;
    notifyListeners();

    try {
      final respuesta = await _service.obtenerPersonajes(pagina: _pagina, nombre: busqueda);
      if (solicitud != _solicitud) return;
      personajes = [...personajes, ...respuesta.resultados];
      hayMas = respuesta.hayMas;
      _pagina++;
    } on ApiException catch (e) {
      if (solicitud != _solicitud) return;
      errorCargarMas = e.mensaje;
    } finally {
      cargandoMas = false;
      notifyListeners();
    }
  }

  void buscar(String texto) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      busqueda = texto.trim();
      cargarInicial();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}