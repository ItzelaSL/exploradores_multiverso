import 'package:exploradores_multiverso/presentation/pages/Personajes/personajes_page.dart';
import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/preferences/ref_usuarios.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = PreferenciasUsuario();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await prefs.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
     body: const PersonajesPage(),
    );
  }
}