import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_chip.dart';
import 'package:exploradores_multiverso/presentation/widgets/imagen_personaje.dart';
import 'package:flutter/material.dart';
class TarjetaPersonaje extends StatelessWidget {
  final Personaje personaje;
  final VoidCallback onTap;
  final Widget? accion;

  const TarjetaPersonaje({
    super.key,
    required this.personaje,
    required this.onTap,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    final p = personaje;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImagenPersonaje(personaje: p),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppColores.superficie],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: EstadoChip(estado: p.estado, compacto: true),
                  ),
                  if (accion != null)
                    Positioned(top: 4, right: 4, child: accion!),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColores.texto,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.especie,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColores.cianRick, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
const SliverGridDelegate cuadriculaPersonajes = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  childAspectRatio: 0.74,
);
