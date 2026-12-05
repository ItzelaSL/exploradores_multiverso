import 'dart:math';

import 'package:exploradores_multiverso/core/models/auth_model.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';
import 'package:flutter/material.dart';

class LoginViewModel extends ChangeNotifier {

  final LocalDatabaseService _db ;
  final PreferenciasUsuario _preferenciasUsuario = PreferenciasUsuario();

  LoginViewModel(this._db);

  bool cargando = false;
  bool codigoEnviado = false;
  String? mensajeError;
  String celular = '';
  String? codigoSimulado = '';

  void enviarCodigo(String numero) async {
    final limpio = numero.trim();
    if (!RegExp(r'^\d{10}$').hasMatch(limpio)) {
      mensajeError = 'Ingresa un número de celular válido (10 dígitos)';
      notifyListeners();
      return;
    }

    celular = limpio;
    codigoSimulado = Random().nextInt(9000).toString().padLeft(4, '0');
    codigoEnviado = true;
    mensajeError = null;
    notifyListeners();
    
  }

  Future<bool> verificarCodigo(String codigoVerificacion ) async {

    if (codigoVerificacion.trim().isEmpty) {
      mensajeError = 'Ingresa el código enviado';
      notifyListeners();
      return false;
    }

    if (codigoVerificacion.trim() != codigoSimulado) {
      mensajeError = 'El código ingresado es inválido';
      notifyListeners();
      return false;
    }

    cargando = true;
    mensajeError = null;
    notifyListeners();

    try{

      var usuario = await _db.obtenerUsuarioPorCelular(celular);
      int id;

      if (usuario == null) {
        id = await _db.insertarUsuario(Usuario(celular: celular, fechaRegistro: DateTime.now().toIso8601String()));
      } else {
        id = usuario.id!;
      }

      _preferenciasUsuario.idUsuario = id;
      _preferenciasUsuario.celular = celular;

      return true; 

    }catch (e){
      mensajeError = 'No se pudo iniciar sesion. Intenta de nuevo';
      return false;

    } finally {
      cargando = false; 
      notifyListeners();
    }


  }
  

  void cambiarNumero () {
    codigoEnviado = false;
    codigoSimulado = '';
    mensajeError = '';
    notifyListeners();
  }

}