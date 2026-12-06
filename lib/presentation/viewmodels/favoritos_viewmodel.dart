import 'dart:io';
import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';

class FavoritosViewModel extends ChangeNotifier {
  final LocalDatabaseService _db;
  final ApiClient _api;
  final PreferenciasUsuario _prefs = PreferenciasUsuario();

  FavoritosViewModel(this._db, this._api);

  List<Personaje> favoritos = [];
  Set<int> _ids = {};
  bool cargando = false;
  bool guardando = false;
  String? mensajeError;

  bool esFavorito(int idPersonaje) => _ids.contains(idPersonaje);

  Future<void> cargar() async {
    cargando = true;
    mensajeError = null;
    notifyListeners();

    try {
      favoritos = await _db.obtenerFavoritos(_prefs.idUsuario);
      _ids = favoritos.map((p) => p.id).toSet();
    } catch (_) {
      mensajeError = 'No se pudieron cargar los favoritos.';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> alternar(Personaje personaje) async {
    if (guardando) return;
    guardando = true;
    mensajeError = null;
    notifyListeners();

    final idUsuario = _prefs.idUsuario;

    try {
      if (esFavorito(personaje.id)) {
        await _db.eliminarFavorito(idUsuario, personaje.id);
        _ids.remove(personaje.id);
        favoritos.removeWhere((p) => p.id == personaje.id);
      } else {
        var aGuardar = personaje;
        final local = personaje.imagenLocal;
        if (local == null || !File(local).existsSync()) {
          final ruta = await _api.descargarImagen(
            personaje.imagenUrl,
            'personaje_${personaje.id}.jpeg',
          );
          if (ruta != null) aGuardar = personaje.copyWith(imagenLocal: ruta);
        }
        await _db.agregarFavorito(idUsuario, aGuardar);
        _ids.add(aGuardar.id);
        favoritos.insert(0, aGuardar);
      }
    } catch (_) {
      mensajeError = 'No se pudo actualizar el favorito.';
    } finally {
      guardando = false;
      notifyListeners();
    }
  }
}