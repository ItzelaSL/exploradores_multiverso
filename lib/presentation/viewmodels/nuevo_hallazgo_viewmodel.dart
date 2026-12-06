import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/DispositivoService/dispositivo_service.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';

class NuevoHallazgoViewModel extends ChangeNotifier {
  final LocalDatabaseService _db;
  final DispositivoService _dispositivo;
  final ApiClient _api;
  final PreferenciasUsuario _prefs = PreferenciasUsuario();

  NuevoHallazgoViewModel(this._db, this._dispositivo, this._api);

  Personaje? personaje;

  String? fotoTemporal;
  String? origenFoto;
  String? errorFoto;
  bool fotoRequiereAjustes = false;

  Position? posicion;
  bool obteniendoUbicacion = false;
  String? errorUbicacion;
  bool ubicacionDesactivada = false;
  bool ubicacionRequiereAjustes = false;

  bool guardando = false;
  String? mensajeError;

  bool get puedeGuardar => posicion != null && fotoTemporal != null && !guardando;

  void iniciar(Personaje p) {
    personaje = p;
    fotoTemporal = null;
    origenFoto = null;
    errorFoto = null;
    fotoRequiereAjustes = false;
    posicion = null;
    errorUbicacion = null;
    ubicacionDesactivada = false;
    ubicacionRequiereAjustes = false;
    guardando = false;
    mensajeError = null;
    notifyListeners();
    obtenerUbicacion();
    _recuperarFoto();
  }

  Future<void> _recuperarFoto() async {
    final foto = await _dispositivo.recuperarFotoPerdida();
    if (foto != null && fotoTemporal == null) {
      _asignarFoto(foto, Hallazgo.origenCamara);
    }
  }

  Future<void> obtenerUbicacion() async {
    if (obteniendoUbicacion) return;
    obteniendoUbicacion = true;
    errorUbicacion = null;
    ubicacionDesactivada = false;
    ubicacionRequiereAjustes = false;
    notifyListeners();

    try {
      if (!await _dispositivo.ubicacionActivada()) {
        errorUbicacion = 'La ubicación del dispositivo está desactivada. Actívala para registrar el hallazgo.';
        ubicacionDesactivada = true;
        return;
      }

      final permiso = await _dispositivo.permisoUbicacion();
      if (permiso == EstadoPermiso.denegado) {
        errorUbicacion = 'Se necesita permiso de ubicación para registrar dónde ocurrió el hallazgo.';
        return;
      }
      if (permiso == EstadoPermiso.denegadoPermanente) {
        errorUbicacion = 'El permiso de ubicación está bloqueado. Actívalo desde los ajustes de la app.';
        ubicacionRequiereAjustes = true;
        return;
      }

      final resultado = await _dispositivo.obtenerUbicacion();
      if (resultado == null) {
        errorUbicacion = 'No se pudo obtener la ubicación. Intenta de nuevo.';
        return;
      }
      posicion = resultado;
    } finally {
      obteniendoUbicacion = false;
      notifyListeners();
    }
  }

  Future<void> tomarFoto() async {
    errorFoto = null;
    fotoRequiereAjustes = false;

    final permiso = await _dispositivo.permisoCamara();
    if (permiso == EstadoPermiso.denegado) {
      errorFoto = 'Se necesita permiso de cámara para tomar la foto.';
      notifyListeners();
      return;
    }
    if (permiso == EstadoPermiso.denegadoPermanente) {
      errorFoto = 'El permiso de cámara está bloqueado. Actívalo desde los ajustes o elige una foto de la galería.';
      fotoRequiereAjustes = true;
      notifyListeners();
      return;
    }

    final foto = await _dispositivo.tomarFoto();
    _asignarFoto(foto, Hallazgo.origenCamara);
  }

  Future<void> elegirFoto() async {
    errorFoto = null;
    fotoRequiereAjustes = false;
    final foto = await _dispositivo.elegirDeGaleria();
    _asignarFoto(foto, Hallazgo.origenGaleria);
  }

  void _asignarFoto(XFile? foto, String origen) {
    if (foto != null) {
      fotoTemporal = foto.path;
      origenFoto = origen;
    }
    notifyListeners();
  }

  Future<void> alVolverALaApp() async {
    if (posicion == null && !obteniendoUbicacion) {
      await obtenerUbicacion();
    }
  }

  Future<void> abrirAjustesApp() => _dispositivo.abrirAjustesApp();

  Future<void> abrirAjustesUbicacion() => _dispositivo.abrirAjustesUbicacion();

  Future<bool> guardar(String nota) async {
    final p = personaje;
    final pos = posicion;
    final foto = fotoTemporal;
    if (p == null || pos == null || foto == null || guardando) return false;

    guardando = true;
    mensajeError = null;
    notifyListeners();

    try {
      final rutaFoto = await _dispositivo.guardarFoto(XFile(foto));

      var aGuardar = p;
      final local = p.imagenLocal;
      if (local == null || !File(local).existsSync()) {
        final ruta = await _api.descargarImagen(p.imagenUrl, 'personaje_${p.id}.jpeg');
        if (ruta != null) aGuardar = p.copyWith(imagenLocal: ruta);
      }

      final hallazgo = Hallazgo(
        idUsuario: _prefs.idUsuario,
        idPersonaje: p.id,
        latitud: pos.latitude,
        longitud: pos.longitude,
        precision: pos.accuracy,
        fotoRuta: rutaFoto,
        origenFoto: origenFoto ?? Hallazgo.origenGaleria,
        fecha: DateTime.now().toIso8601String(),
        nota: nota.trim().isEmpty ? null : nota.trim(),
      );

      await _db.insertarHallazgo(hallazgo, aGuardar);
      return true;
    } catch (_) {
      mensajeError = 'No se pudo guardar el hallazgo. Intenta de nuevo.';
      return false;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }
}