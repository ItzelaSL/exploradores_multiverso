import 'package:exploradores_multiverso/core/models/episodio_model.dart';

class Personaje {
  final int id;
  final String nombre;
  final String estado;
  final String especie;
  final String tipo;
  final String genero;
  final String origen;
  final String ubicacion;
  final String imagenUrl;
  final String? imagenLocal;
  final int totalEpisodios;
  final List<int> idsEpisodios;
  final String? fechaActualizado;

  Personaje({
    required this.id,
    required this.nombre,
    required this.estado,
    required this.especie,
    required this.tipo,
    required this.genero,
    required this.origen,
    required this.ubicacion,
    required this.imagenUrl,
    this.imagenLocal,
    required this.totalEpisodios,
    this.idsEpisodios = const [],
    this.fechaActualizado,
  });

  factory Personaje.fromJson(Map<String, dynamic> json) {
    return Personaje(
      id: json['id'] as int,
      nombre: json['name'] as String? ?? '',
      estado: json['status'] as String? ?? 'unknown',
      especie: json['species'] as String? ?? '',
      tipo: json['type'] as String? ?? '',
      genero: json['gender'] as String? ?? 'unknown',
      origen: (json['origin'] as Map<String, dynamic>?)?['name'] as String? ?? '',
      ubicacion: (json['location'] as Map<String, dynamic>?)?['name'] as String? ?? '',
      imagenUrl: json['image'] as String? ?? '',
      totalEpisodios: (json['episode'] as List?)?.length ?? 0,
      idsEpisodios: idsDesdeUrls(json['episode'] as List?),
    );
  }

  factory Personaje.fromMap(Map<String, dynamic> map) {
    return Personaje(
      id: map['id'] as int,
      nombre: map['nombre'] as String? ?? '',
      estado: map['estado'] as String? ?? 'unknown',
      especie: map['especie'] as String? ?? '',
      tipo: map['tipo'] as String? ?? '',
      genero: map['genero'] as String? ?? 'unknown',
      origen: map['origen'] as String? ?? '',
      ubicacion: map['ubicacion'] as String? ?? '',
      imagenUrl: map['imagenURL'] as String? ?? '',
      imagenLocal: map['imagenLocal'] as String?,
      totalEpisodios: map['totalEpisodios'] as int? ?? 0,
      fechaActualizado: map['fechaActualizado'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'estado': estado,
      'especie': especie,
      'tipo': tipo,
      'genero': genero,
      'origen': origen,
      'ubicacion': ubicacion,
      'imagenURL': imagenUrl,
      'imagenLocal': imagenLocal,
      'totalEpisodios': totalEpisodios,
      'fechaActualizado': fechaActualizado ?? DateTime.now().toIso8601String(),
    };
  }

  Personaje copyWith({String? imagenLocal, String? fechaActualizado}) {
    return Personaje(
      id: id,
      nombre: nombre,
      estado: estado,
      especie: especie,
      tipo: tipo,
      genero: genero,
      origen: origen,
      ubicacion: ubicacion,
      imagenUrl: imagenUrl,
      imagenLocal: imagenLocal ?? this.imagenLocal,
      totalEpisodios: totalEpisodios,
      idsEpisodios: idsEpisodios,
      fechaActualizado: fechaActualizado ?? this.fechaActualizado,
    );
  }
}