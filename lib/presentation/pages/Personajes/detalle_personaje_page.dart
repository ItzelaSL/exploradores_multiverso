import 'package:exploradores_multiverso/presentation/pages/Episodios/episodios_personaje_page.dart';
import 'package:exploradores_multiverso/presentation/pages/Hallazgos/nuevo_hallazgo_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/utils/textos.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/favoritos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/dato_fila.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_chip.dart';
import 'package:exploradores_multiverso/presentation/widgets/imagen_personaje.dart';

class DetallePersonajePage extends StatelessWidget {
  final Personaje personaje;

  const DetallePersonajePage({super.key, required this.personaje});

  @override
  Widget build(BuildContext context) {
    final p = personaje;
    final favoritos = context.watch<FavoritosViewModel>();
    final esFavorito = favoritos.esFavorito(p.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColores.espacio,
            leading: const _BotonCircular(child: BackButton()),
            actions: [
              _BotonCircular(
                child: IconButton(
                  icon: Icon(esFavorito ? Icons.favorite : Icons.favorite_border),
                  color: esFavorito ? AppColores.muerto : AppColores.texto,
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
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ImagenPersonaje(personaje: p),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.25, 0.6, 1.0],
                        colors: [
                          Color(0x99000000),
                          Colors.transparent,
                          Colors.transparent,
                          AppColores.espacio,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList.list(
              children: [
                Text(
                  p.nombre,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColores.texto,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    EstadoChip(estado: p.estado),
                    Etiqueta(
                      texto: p.especie,
                      color: AppColores.cianRick,
                      icono: Icons.pets_outlined,
                    ),
                    Etiqueta(
                      texto: Textos.genero(p.genero),
                      color: AppColores.amarilloMorty,
                      icono: Icons.wc,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        if (p.tipo.isNotEmpty)
                          DatoFila(
                            icono: Icons.category_outlined,
                            titulo: 'Tipo',
                            valor: p.tipo,
                          ),
                        DatoFila(
                          icono: Icons.home_outlined,
                          titulo: 'Origen',
                          valor: Textos.noDisponible(p.origen),
                          color: AppColores.verdePortal,
                        ),
                        DatoFila(
                          icono: Icons.location_on_outlined,
                          titulo: 'Última ubicación',
                          valor: Textos.noDisponible(p.ubicacion),
                          color: AppColores.verdePortal,
                        ),
                        DatoFila(
                          icono: Icons.movie_outlined,
                          titulo: 'Episodios',
                          valor: 'Aparece en ${p.totalEpisodios} '
                              '${p.totalEpisodios == 1 ? 'episodio' : 'episodios'}',
                          color: AppColores.amarilloMorty,
                          alTocar: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EpisodiosPersonajePage(personaje: p),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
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
          ),
        ],
      ),
    );
  }
}
class _BotonCircular extends StatelessWidget {
  final Widget child;

  const _BotonCircular({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0x88000000),
          shape: BoxShape.circle,
        ),
        child: IconTheme(
          data: const IconThemeData(color: AppColores.texto),
          child: child,
        ),
      ),
    );
  }
}
