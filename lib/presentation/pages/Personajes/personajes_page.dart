import 'package:exploradores_multiverso/presentation/pages/Personajes/detalle_personaje_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:exploradores_multiverso/presentation/widgets/tarjeta_personaje.dart';

class PersonajesPage extends StatefulWidget {
  const PersonajesPage({super.key});

  @override
  State<PersonajesPage> createState() => _PersonajesPageState();
}

class _PersonajesPageState extends State<PersonajesPage> {
  final _scrollController = ScrollController();
  final _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_alHacerScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<PersonajesViewModel>();
      if (vm.personajes.isEmpty) vm.cargarInicial();
    });
  }

  void _alHacerScroll() {
    final posicion = _scrollController.position;
    if (posicion.pixels >= posicion.maxScrollExtent - 200) {
      context.read<PersonajesViewModel>().cargarMas();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PersonajesViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: _busquedaController,
            onChanged: vm.buscar,
            decoration: InputDecoration(
              hintText: 'Buscar personaje por nombre',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _busquedaController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _busquedaController.clear();
                        vm.buscar('');
                      },
                    ),
            ),
          ),
        ),
        if (vm.sinConexion && !vm.cargando && vm.mensajeError == null)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Icon(Icons.wifi_off, size: 16, color: AppColores.amarilloMorty),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sin conexión: se muestran los personajes guardados',
                    style: TextStyle(color: AppColores.amarilloMorty, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        Expanded(child: _contenido(vm)),
      ],
    );
  }

  Widget _contenido(PersonajesViewModel vm) {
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
      return EstadoMensaje(
        icono: Icons.search_off,
        color: AppColores.cianRick,
        mensaje: vm.busqueda.isEmpty
            ? 'No hay personajes para mostrar.'
            : 'No se encontraron personajes con "${vm.busqueda}".',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarInicial,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: cuadriculaPersonajes,
              itemCount: vm.personajes.length,
              itemBuilder: (context, index) {
                final p = vm.personajes[index];
                return TarjetaPersonaje(
                  personaje: p,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetallePersonajePage(personaje: p),
                    ),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: _pie(vm)),
        ],
      ),
    );
  }

  Widget _pie(PersonajesViewModel vm) {
    if (vm.cargandoMas) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorCargarMas != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              vm.errorCargarMas!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColores.textoSuave),
            ),
            TextButton.icon(
              onPressed: vm.cargarMas,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (!vm.hayMas) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No hay más personajes.',
            style: TextStyle(color: AppColores.textoSuave),
          ),
        ),
      );
    }

    return const SizedBox(height: 24);
  }
}
