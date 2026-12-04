import 'package:exploradores_multiverso/core/models/personaje_model.dart';

class Hallazgo {
  static const String origenCamara = 'camara';
  static const String origenGaleria = 'galeria';

  final int? id;
  final int idUsuario;
  final int idPersonaje;
  final double latitud;
  final double longitud;
  final double? precision;
  final String fotoRuta;
  final String origenFoto;
  final String fecha;
  final String? nota;
  final Personaje? personaje;

  Hallazgo({
    this.id,
    required this.idUsuario,
    required this.idPersonaje,
    required this.latitud,
    required this.longitud,
    this.precision,
    required this.fotoRuta,
    required this.origenFoto,
    required this.fecha,
    this.nota,
    this.personaje,
  });

  factory Hallazgo.fromMap(Map<String, dynamic> map, {Personaje? personaje}) {
    return Hallazgo(
      id: map['id'] as int?,
      idUsuario: map['idUsuario'] as int,
      idPersonaje: map['idPersonaje'] as int,
      latitud: (map['latitud'] as num).toDouble(),
      longitud: (map['longitud'] as num).toDouble(),
      precision: (map['precision'] as num?)?.toDouble(),
      fotoRuta: map['fotoRuta'] as String,
      origenFoto: map['origenFoto'] as String,
      fecha: map['fecha'] as String,
      nota: map['nota'] as String?,
      personaje: personaje,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'idUsuario': idUsuario,
      'idPersonaje': idPersonaje,
      'latitud': latitud,
      'longitud': longitud,
      'precision': precision,
      'fotoRuta': fotoRuta,
      'origenFoto': origenFoto,
      'fecha': fecha,
      'nota': nota,
    };
  }
}