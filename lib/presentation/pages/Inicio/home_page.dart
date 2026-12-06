import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/personajes_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Episodios/episodios_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Ubicaciones/ubicaciones_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Favoritos/favoritos_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Hallazgos/hallazgos_page.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/hallazgos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/login_viewmodel.dart';

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int _indice = 0;

  static const _titulos = ['Personajes', 'Episodios', 'Ubicaciones', 'Favoritos', 'Hallazgos'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritosViewModel>().cargar();
      context.read<HallazgosViewModel>().cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indice]),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (opcion) async {
              await context.read<LoginViewModel>().salir(
                    mantenerSesion: opcion == 'cambiar',
                  );
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'cambiar',
                child: ListTile(
                  leading: Icon(Icons.switch_account_outlined),
                  title: Text('Cambiar de cuenta'),
                ),
              ),
              PopupMenuItem(
                value: 'cerrar',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _indice,
        children: const [
          PersonajesPage(),
          EpisodiosPage(),
          UbicacionesPage(),
          FavoritosPage(),
          HallazgosPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Personajes'),
          NavigationDestination(icon: Icon(Icons.movie_outlined), label: 'Episodios'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Ubicaciones'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Favoritos'),
          NavigationDestination(icon: Icon(Icons.place_outlined), label: 'Hallazgos'),
        ],
      ),
    );
  }
}