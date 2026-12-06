import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/detalle_personaje_page.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  ImageProvider _imagen(Personaje p) {
    final local = p.imagenLocal;
    if (local != null && File(local).existsSync()) {
      return FileImage(File(local));
    }
    return NetworkImage(p.imagenUrl);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritosViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null && vm.favoritos.isEmpty) {
      return EstadoMensaje(
        icono: Icons.error_outline,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargar,
      );
    }

    if (vm.favoritos.isEmpty) {
      return const EstadoMensaje(
        icono: Icons.favorite_border,
        mensaje: 'Aún no tienes favoritos.\nToca el corazón en el detalle de un personaje para guardarlo.',
      );
    }

    return ListView.builder(
      itemCount: vm.favoritos.length,
      itemBuilder: (context, index) {
        final p = vm.favoritos[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: _imagen(p),
            onBackgroundImageError: (_, __) {},
          ),
          title: Text(p.nombre),
          subtitle: Text('${p.especie} · ${p.estado}'),
          trailing: IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            tooltip: 'Quitar de favoritos',
            onPressed: vm.guardando ? null : () => vm.alternar(p),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetallePersonajePage(personaje: p),
            ),
          ),
        );
      },
    );
  }
}