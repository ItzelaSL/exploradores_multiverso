import 'package:exploradores_multiverso/core/config/config.dart';
import 'package:exploradores_multiverso/core/models/episodio_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';

class EpisodioService {
  final ApiClient _api = ApiClient();

  Future<({List<Episodio> resultados, bool hayMas})> obtenerEpisodios({
    int pagina = 1,
  }) async {
    final data = await _api.get(ApiConfig.episodios, {'page': pagina});
    if (data == null) return (resultados: <Episodio>[], hayMas: false);

    return (
      resultados: _api.lista(data, Episodio.fromJson),
      hayMas: _api.hayMas(data),
    );
  }

  Future<List<Episodio>> obtenerPorIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final data = await _api.getVarios('${ApiConfig.episodios}/${ids.join(',')}');
    return data.map(Episodio.fromJson).toList();
  }
}