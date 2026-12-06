import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/episodios_personaje_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:exploradores_multiverso/presentation/widgets/tarjeta_episodio.dart';

class EpisodiosPersonajePage extends StatefulWidget {
  final Personaje personaje;

  const EpisodiosPersonajePage({super.key, required this.personaje});

  @override
  State<EpisodiosPersonajePage> createState() => _EpisodiosPersonajePageState();
}

class _EpisodiosPersonajePageState extends State<EpisodiosPersonajePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EpisodiosPersonajeViewModel>().cargar(widget.personaje);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EpisodiosPersonajeViewModel>();
    final total = widget.personaje.totalEpisodios;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.personaje.nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Aparece en $total ${total == 1 ? 'episodio' : 'episodios'}',
              style: const TextStyle(
                color: AppColores.textoSuave,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: _contenido(vm),
    );
  }

  Widget _contenido(EpisodiosPersonajeViewModel vm) {
    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        color: vm.sinConexion ? AppColores.amarilloMorty : AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.reintentar,
      );
    }

    if (vm.episodios.isEmpty) {
      return const EstadoMensaje(
        icono: Icons.movie_outlined,
        color: AppColores.cianRick,
        mensaje: 'Este personaje no tiene episodios registrados.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: vm.episodios.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TarjetaEpisodio(episodio: vm.episodios[index]),
      ),
    );
  }
}
