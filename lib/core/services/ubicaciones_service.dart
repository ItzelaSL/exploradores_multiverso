import 'package:exploradores_multiverso/core/config/config.dart';
import 'package:exploradores_multiverso/core/models/ubicacion_model.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';

class UbicacionService {
  final ApiClient _api = ApiClient();

  Future<({List<Ubicacion> resultados, bool hayMas})> obtenerUbicaciones({
    int pagina = 1,
  }) async {
    final data = await _api.get(ApiConfig.ubicaciones, {'page': pagina});
    if (data == null) return (resultados: <Ubicacion>[], hayMas: false);

    return (
      resultados: _api.lista(data, Ubicacion.fromJson),
      hayMas: _api.hayMas(data),
    );
  }
}