import 'package:exploradores_multiverso/core/config/config.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';

class PersonajeService {
  final ApiClient _api = ApiClient();

  Future<({List<Personaje> resultados, bool hayMas})> obtenerPersonajes({
    int pagina = 1,
    String? nombre,
  }) async {
    final params = <String, dynamic>{'page': pagina};
    if (nombre != null && nombre.trim().isNotEmpty) {
      params['name'] = nombre.trim();
    }

    final data = await _api.get(ApiConfig.personajes, params);
    if (data == null) return (resultados: <Personaje>[], hayMas: false);

    return (
      resultados: _api.lista(data, Personaje.fromJson),
      hayMas: _api.hayMas(data),
    );
  }

  Future<List<Personaje>> obtenerPorIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final data = await _api.getVarios('${ApiConfig.personajes}/${ids.join(',')}');
    return data.map(Personaje.fromJson).toList();
  }
}