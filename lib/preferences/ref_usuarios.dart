import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasUsuario {
  static final PreferenciasUsuario _instancia = PreferenciasUsuario._internal();

  factory PreferenciasUsuario() => _instancia;

  PreferenciasUsuario._internal();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  int get idUsuario => _prefs?.getInt('idUsuario') ?? 0;

  set idUsuario(int value) {
    _prefs?.setInt('idUsuario', value);
  }

  String get celular => _prefs?.getString('celular') ?? '';

  set celular(String value) {
    _prefs?.setString('celular', value);
  }

  bool get haySesion => idUsuario > 0;

  Future<void> cerrarSesion() async {
    await _prefs?.remove('idUsuario');
    await _prefs?.remove('celular');
  }
}