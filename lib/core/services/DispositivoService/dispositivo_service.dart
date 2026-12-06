import 'dart:io';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum EstadoPermiso { concedido, denegado, denegadoPermanente }

class DispositivoService {
  final ImagePicker _picker = ImagePicker();

  Future<EstadoPermiso> permisoCamara() => _solicitar(Permission.camera);

  Future<EstadoPermiso> permisoUbicacion() => _solicitar(Permission.locationWhenInUse);

  Future<EstadoPermiso> estadoPermisoUbicacion() => _estado(Permission.locationWhenInUse);

  Future<bool> ubicacionActivada() => Geolocator.isLocationServiceEnabled();

  Future<Position?> obtenerUbicacion() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<XFile?> tomarFoto() => _elegir(ImageSource.camera);

  Future<XFile?> elegirDeGaleria() => _elegir(ImageSource.gallery);

  Future<XFile?> recuperarFotoPerdida() async {
    if (!Platform.isAndroid) return null;
    try {
      final respuesta = await _picker.retrieveLostData();
      return respuesta.isEmpty ? null : respuesta.file;
    } catch (_) {
      return null;
    }
  }

  Future<String> guardarFoto(XFile foto) async {
    final directorio = await getApplicationDocumentsDirectory();
    final carpeta = Directory(p.join(directorio.path, 'hallazgos'));
    if (!await carpeta.exists()) {
      await carpeta.create(recursive: true);
    }
    final extension = p.extension(foto.path).isEmpty ? '.jpg' : p.extension(foto.path);
    final nombre = 'hallazgo_${DateTime.now().millisecondsSinceEpoch}$extension';
    final destino = p.join(carpeta.path, nombre);
    await File(foto.path).copy(destino);
    return destino;
  }

  Future<bool> abrirAjustesApp() => openAppSettings();

  Future<bool> abrirAjustesUbicacion() => Geolocator.openLocationSettings();

  Future<XFile?> _elegir(ImageSource origen) async {
    try {
      return await _picker.pickImage(
        source: origen,
        imageQuality: 70,
        maxWidth: 1600,
      );
    } on PlatformException {
      return null;
    }
  }

  Future<EstadoPermiso> _estado(Permission permiso) async {
    final estado = await permiso.status;
    return _convertir(estado);
  }

  Future<EstadoPermiso> _solicitar(Permission permiso) async {
    final actual = await permiso.status;
    if (actual.isGranted || actual.isLimited) return EstadoPermiso.concedido;
    if (actual.isPermanentlyDenied || actual.isRestricted) {
      return EstadoPermiso.denegadoPermanente;
    }
    final nuevo = await permiso.request();
    return _convertir(nuevo);
  }

  EstadoPermiso _convertir(PermissionStatus estado) {
    if (estado.isGranted || estado.isLimited) return EstadoPermiso.concedido;
    if (estado.isPermanentlyDenied || estado.isRestricted) {
      return EstadoPermiso.denegadoPermanente;
    }
    return EstadoPermiso.denegado;
  }
}