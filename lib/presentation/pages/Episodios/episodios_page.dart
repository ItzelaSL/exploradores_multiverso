import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/presentation/widgets/tarjeta_episodio.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/widgets/pie_lista.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/episodios_viewmodel.dart';

class EpisodiosPage extends StatefulWidget {
  const EpisodiosPage({super.key});

  @override
  State<EpisodiosPage> createState() => _EpisodiosPageState();
}

class _EpisodiosPageState extends State<EpisodiosPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final posicion = _scrollController.position;
      if (posicion.pixels >= posicion.maxScrollExtent - 200) {
        context.read<EpisodiosViewModel>().cargarMas();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<EpisodiosViewModel>();
      if (vm.episodios.isEmpty) vm.cargarInicial();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EpisodiosViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        color: vm.sinConexion ? AppColores.amarilloMorty : AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargarInicial,
      );
    }

    if (vm.vacio) {
      return const EstadoMensaje(
        icono: Icons.movie_outlined,
        color: AppColores.cianRick,
        mensaje: 'No hay episodios para mostrar.',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarInicial,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        itemCount: vm.episodios.length + 1,
        itemBuilder: (context, index) {
          if (index == vm.episodios.length) {
            return PieLista(
              cargandoMas: vm.cargandoMas,
              error: vm.errorCargarMas,
              alReintentar: vm.cargarMas,
            );
          }

          final e = vm.episodios[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TarjetaEpisodio(episodio: e),
          );
        },
      ),
    );
  }
}
