import 'dart:io';
import 'package:exploradores_multiverso/presentation/pages/Hallazgos/nuevo_hallazgo_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';

class DetallePersonajePage extends StatelessWidget {
  final Personaje personaje;

  const DetallePersonajePage({super.key, required this.personaje});

  @override
  Widget build(BuildContext context) {
    final p = personaje;
    final favoritos = context.watch<FavoritosViewModel>();
    final esFavorito = favoritos.esFavorito(p.id);
    final local = p.imagenLocal;
    final tieneLocal = local != null && File(local).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(p.nombre),
        actions: [
          IconButton(
            icon: Icon(esFavorito ? Icons.favorite : Icons.favorite_border),
            color: esFavorito ? Colors.red : null,
            tooltip: esFavorito ? 'Quitar de favoritos' : 'Agregar a favoritos',
            onPressed: favoritos.guardando
                ? null
                : () async {
                    await favoritos.alternar(p);
                    if (!context.mounted) return;
                    final mensaje = favoritos.mensajeError ??
                        (favoritos.esFavorito(p.id)
                            ? 'Agregado a favoritos'
                            : 'Quitado de favoritos');
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(mensaje)));
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: tieneLocal
                  ? Image.file(File(local), fit: BoxFit.cover)
                  : Image.network(
                      p.imagenUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Colors.black12,
                        child: Icon(Icons.image_not_supported, size: 64),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.nombre, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          _Dato(titulo: 'Estado', valor: p.estado),
          _Dato(titulo: 'Especie', valor: p.especie),
          if (p.tipo.isNotEmpty) _Dato(titulo: 'Tipo', valor: p.tipo),
          _Dato(titulo: 'Género', valor: p.genero),
          _Dato(titulo: 'Origen', valor: p.origen),
          _Dato(titulo: 'Última ubicación', valor: p.ubicacion),
          _Dato(titulo: 'Episodios', valor: '${p.totalEpisodios}'),
                    const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NuevoHallazgoPage(personaje: p),
              ),
            ),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Registrar hallazgo'),
          ),
        ],
      ),
      
    );
  }
}

class _Dato extends StatelessWidget {
  final String titulo;
  final String valor;

  const _Dato({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(titulo, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}