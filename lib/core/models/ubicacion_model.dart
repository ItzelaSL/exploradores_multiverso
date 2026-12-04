class Ubicacion {
  final int id;
  final String nombre;
  final String tipo;
  final String dimension;
  final int totalResidentes;

  Ubicacion({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.dimension,
    required this.totalResidentes,
  });

  factory Ubicacion.fromJson(Map<String, dynamic> json) {
    return Ubicacion(
      id: json['id'] as int,
      nombre: json['name'] as String? ?? '',
      tipo: json['type'] as String? ?? '',
      dimension: json['dimension'] as String? ?? '',
      totalResidentes: (json['residents'] as List?)?.length ?? 0,
    );
  }
}