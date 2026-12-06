import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exploradores_multiverso/core/config/config.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ApiException implements Exception {
  final String mensaje;
  final bool sinConexion;

  ApiException(this.mensaje, {this.sinConexion = false});

  @override
  String toString() => mensaje;
}

class ApiClient {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.timeout,
      receiveTimeout: ApiConfig.timeout,
    ),
  );

  Future<Map<String, dynamic>?> get(
    String ruta,
    Map<String, dynamic> params,
  ) async {
    try {
      final respuesta = await _dio.get(ruta, queryParameters: params);
      return respuesta.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _convertirError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getVarios(String ruta) async {
    try {
      final respuesta = await _dio.get(ruta);
      final data = respuesta.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
      if (data is Map<String, dynamic>) return [data];
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return [];
      throw _convertirError(e);
    }
  }

  List<T> lista<T>(
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) convertir,
  ) {
    final resultados = data['results'] as List? ?? [];
    return resultados.map((e) => convertir(e as Map<String, dynamic>)).toList();
  }

  bool hayMas(Map<String, dynamic> data) {
    final info = data['info'] as Map<String, dynamic>?;
    return info?['next'] != null;
  }

  ApiException _convertirError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('La consulta tardó demasiado. Intenta de nuevo.');
      case DioExceptionType.connectionError:
        return ApiException('Sin conexión a internet.', sinConexion: true);
      case DioExceptionType.badResponse:
        final codigo = e.response?.statusCode ?? 0;
        if (codigo == 429) {
          return ApiException('Ocurrio un error. Espera unos segundos e intenta de nuevo.'); /// error de too many requests
        }
        if (codigo >= 500) {
          return ApiException('El servidor no está disponible. Intenta más tarde.');
        }
        return ApiException('No se pudo completar la consulta ($codigo).');
      default:
        return ApiException('Ocurrió un error inesperado.');
    }
  }

    Future<String?> descargarImagen(String url, String nombreArchivo) async {
    try {
      final directorio = await getApplicationDocumentsDirectory();
      final carpeta = Directory(p.join(directorio.path, 'personajes'));
      if (!await carpeta.exists()) {
        await carpeta.create(recursive: true);
      }
      final ruta = p.join(carpeta.path, nombreArchivo);
      await _dio.download(url, ruta);
      return ruta;
    } catch (_) {
      return null;
    }
  }
}