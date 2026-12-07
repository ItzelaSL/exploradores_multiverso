import 'package:exploradores_multiverso/core/services/DispositivoService/dispositivo_service.dart';
import 'package:exploradores_multiverso/core/services/apiException_service.dart';
import 'package:exploradores_multiverso/core/services/episodio_service.dart';
import 'package:exploradores_multiverso/core/services/personaje_service.dart';
import 'package:exploradores_multiverso/core/services/ubicaciones_service.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/episodios_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/episodios_personaje_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/hallazgos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/nuevo_hallazgo_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_relacionados_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/ubicaciones_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/login_viewmodel.dart';

List<SingleChildWidget> appProviders(LocalDatabaseService db) {
  return [
    ChangeNotifierProvider(create: (_) => LoginViewModel(db)),
    ChangeNotifierProvider(create: (_) => PersonajesViewModel(PersonajeService(), db)),
    ChangeNotifierProvider(create: (_) => PersonajesRelacionadosViewModel(PersonajeService())),
    ChangeNotifierProvider(create: (_) => EpisodiosViewModel(EpisodioService())),
    ChangeNotifierProvider(create: (_) => EpisodiosPersonajeViewModel(PersonajeService(), EpisodioService())),
    ChangeNotifierProvider(create: (_) => UbicacionesViewModel(UbicacionService())),
    ChangeNotifierProvider(create: (_) => FavoritosViewModel(db, ApiClient())),
    ChangeNotifierProvider(create: (_) => NuevoHallazgoViewModel(db, DispositivoService(), ApiClient())),
    ChangeNotifierProvider(create: (_) => HallazgosViewModel(db)),
  ];
}