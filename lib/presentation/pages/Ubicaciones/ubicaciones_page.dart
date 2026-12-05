import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/ubicaciones_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';

class UbicacionesPage extends StatefulWidget {
  const UbicacionesPage({super.key});

  @override
  State<UbicacionesPage> createState() => _UbicacionesPageState();
}

class _UbicacionesPageState extends State<UbicacionesPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final posicion = _scrollController.position;
      if (posicion.pixels >= posicion.maxScrollExtent - 200) {
        context.read<UbicacionesViewModel>().cargarMas();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<UbicacionesViewModel>();
      if (vm.ubicaciones.isEmpty) vm.cargarInicial();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UbicacionesViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargarInicial,
      );
    }

    if (vm.vacio) {
      return const EstadoMensaje(
        icono: Icons.public,
        mensaje: 'No hay ubicaciones para mostrar.',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarInicial,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: vm.ubicaciones.length + 1,
        itemBuilder: (context, index) {
          if (index == vm.ubicaciones.length) {
            if (vm.cargandoMas) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (vm.errorCargarMas != null) {
              return TextButton(
                onPressed: vm.cargarMas,
                child: Text('${vm.errorCargarMas!} Reintentar'),
              );
            }
            return const SizedBox(height: 16);
          }

          final u = vm.ubicaciones[index];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.public)),
            title: Text(u.nombre),
            subtitle: Text('${u.tipo} · ${u.dimension}'),
            trailing: Text('${u.totalResidentes} res.'),
          );
        },
      ),
    );
  }
}