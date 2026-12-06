class Episodio {
  final int id;
  final String nombre;
  final String fechaEmision;
  final String codigo;
  final int totalPersonajes;
  final List<int> idsPersonajes;

  Episodio({
    required this.id,
    required this.nombre,
    required this.fechaEmision,
    required this.codigo,
    required this.totalPersonajes,
    this.idsPersonajes = const [],
  });

  factory Episodio.fromJson(Map<String, dynamic> json) {
    return Episodio(
      id: json['id'] as int,
      nombre: json['name'] as String? ?? '',
      fechaEmision: json['air_date'] as String? ?? '',
      codigo: json['episode'] as String? ?? '',
      totalPersonajes: (json['characters'] as List?)?.length ?? 0,
      idsPersonajes: idsDesdeUrls(json['characters'] as List?),
    );
  }
}

List<int> idsDesdeUrls(List? urls) {
  return (urls ?? [])
      .map((url) => int.tryParse(url.toString().split('/').last))
      .whereType<int>()
      .toList();
}