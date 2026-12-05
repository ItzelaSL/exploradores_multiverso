import 'package:exploradores_multiverso/core/services/personaje_service.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/login_viewmodel.dart';

List<SingleChildWidget> appProviders(LocalDatabaseService db) {
  return [
    ChangeNotifierProvider(create: (_) => LoginViewModel(db)),
    ChangeNotifierProvider(create: (_) => PersonajesViewModel(PersonajeService())),
  ];
}