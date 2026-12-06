import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/providers/app_providers.dart';
import 'package:exploradores_multiverso/core/services/LocalDatabaseService/localDataBase_service.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';
import 'package:exploradores_multiverso/presentation/pages/Inicio/home_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Login/login_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferenciasUsuario.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final db = LocalDatabaseService();

    return MultiProvider(
      providers: appProviders(db),
      child: MaterialApp(
        title: 'Exploradores del Multiverso',
        debugShowCheckedModeBanner: false,
        theme: AppTema.oscuro,
        initialRoute: PreferenciasUsuario().haySesion ? '/inicio' : '/login',
        routes: {
          '/login': (_) => const LoginPage(),
          '/inicio': (_) => const InicioPage(),
        },
      ),
    );
  }
}