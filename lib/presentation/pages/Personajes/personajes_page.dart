import 'package:exploradores_multiverso/presentation/pages/Personajes/detalle_personaje_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_viewmodel.dart';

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
          padding: const EdgeInsets.all(12),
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
              border: const OutlineInputBorder(),
            ),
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
      return _Estado(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargarInicial,
      );
    }

    if (vm.vacio) {
      return _Estado(
        icono: Icons.search_off,
        mensaje: vm.busqueda.isEmpty
            ? 'No hay personajes para mostrar.'
            : 'No se encontraron personajes con "${vm.busqueda}".',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarInicial,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: vm.personajes.length + 1,
        itemBuilder: (context, index) {
          if (index == vm.personajes.length) return _pie(vm);

          final p = vm.personajes[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(p.imagenUrl),
              onBackgroundImageError: (_, __) {},
            ),
            title: Text(p.nombre),
            subtitle: Text('${p.especie} · ${p.estado}'),
            trailing: const Icon(Icons.chevron_right),
            
              onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetallePersonajePage(personaje: p),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _pie(PersonajesViewModel vm) {
    if (vm.cargandoMas) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorCargarMas != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(vm.errorCargarMas!, textAlign: TextAlign.center),
            TextButton(onPressed: vm.cargarMas, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (!vm.hayMas) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('No hay más personajes.')),
      );
    }

    return const SizedBox(height: 16);
  }
}

class _Estado extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final String? accion;
  final VoidCallback? alPresionar;

  const _Estado({
    required this.icono,
    required this.mensaje,
    this.accion,
    this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            if (accion != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: alPresionar, child: Text(accion!)),
            ],
          ],
        ),
      ),
    );
  }
}