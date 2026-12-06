import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';

class HallazgosViewModel extends ChangeNotifier {
  final LocalDatabaseService _db;
  final PreferenciasUsuario _prefs = PreferenciasUsuario();

  HallazgosViewModel(this._db);

  List<Hallazgo> hallazgos = [];
  bool cargando = false;
  String? mensajeError;

  Future<void> cargar() async {
    cargando = true;
    mensajeError = null;
    notifyListeners();

    try {
      hallazgos = await _db.obtenerHallazgos(_prefs.idUsuario);
    } catch (_) {
      mensajeError = 'No se pudieron cargar los hallazgos.';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }
}