import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/detalle_personaje_page.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:exploradores_multiverso/presentation/widgets/tarjeta_personaje.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritosViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null && vm.favoritos.isEmpty) {
      return EstadoMensaje(
        icono: Icons.error_outline,
        color: AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargar,
      );
    }

    if (vm.favoritos.isEmpty) {
      return const EstadoMensaje(
        icono: Icons.favorite_border,
        color: AppColores.muerto,
        mensaje: 'Aún no tienes favoritos.\nToca el corazón en el detalle de un personaje para guardarlo.',
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Row(
              children: [
                const Icon(Icons.offline_pin_outlined, color: AppColores.verdePortal, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${vm.favoritos.length} guardados · disponibles sin conexión',
                    style: const TextStyle(color: AppColores.textoSuave, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid.builder(
            gridDelegate: cuadriculaPersonajes,
            itemCount: vm.favoritos.length,
            itemBuilder: (context, index) {
              final p = vm.favoritos[index];
              return TarjetaPersonaje(
                personaje: p,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetallePersonajePage(personaje: p),
                  ),
                ),
                accion: Material(
                  color: const Color(0x88000000),
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(Icons.favorite, color: AppColores.muerto),
                    tooltip: 'Quitar de favoritos',
                    onPressed: vm.guardando ? null : () => vm.alternar(p),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
