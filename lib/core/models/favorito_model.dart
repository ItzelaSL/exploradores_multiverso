import 'package:exploradores_multiverso/core/models/personaje_model.dart';

class Favorito {
  final int? id;
  final int idUsuario;
  final int idPersonaje;
  final String fecha;
  final Personaje? personaje;

  Favorito({
    this.id,
    required this.idUsuario,
    required this.idPersonaje,
    required this.fecha,
    this.personaje,
  });

  factory Favorito.fromMap(Map<String, dynamic> map, {Personaje? personaje}) {
    return Favorito(
      id: map['id'] as int?,
      idUsuario: map['idUsuario'] as int,
      idPersonaje: map['idPersonaje'] as int,
      fecha: map['fecha'] as String,
      personaje: personaje,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'idUsuario': idUsuario,
      'idPersonaje': idPersonaje,
      'fecha': fecha,
    };
  }
}