class Usuario {
  final int? id;
  final String celular;
  final String fechaRegistro;
  final int utilizado;

  Usuario({
    this.id,
    required this.celular,
    required this.fechaRegistro,
    this.utilizado = 0,
  });

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'] as int?,
      celular: map['celular'] as String,
      fechaRegistro: map['fechaRegistro'] as String,
      utilizado: map['Utilizado'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'celular': celular,
      'fechaRegistro': fechaRegistro,
      'Utilizado': utilizado,
    };
  }
}