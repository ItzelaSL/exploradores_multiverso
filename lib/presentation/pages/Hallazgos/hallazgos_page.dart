import 'dart:io';
import 'package:exploradores_multiverso/presentation/pages/Hallazgos/detalle_hallazgo_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/hallazgos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:exploradores_multiverso/presentation/widgets/imagen_personaje.dart';

class HallazgosPage extends StatelessWidget {
  const HallazgosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HallazgosViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: Icons.error_outline,
        color: AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargar,
      );
    }

    if (vm.hallazgos.isEmpty) {
      return const EstadoMensaje(
        icono: Icons.add_location_alt_outlined,
        mensaje: 'Aún no tienes hallazgos.\nRegistra uno desde el detalle de un personaje.',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: vm.hallazgos.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _TarjetaHallazgo(hallazgo: vm.hallazgos[index]),
        ),
      ),
    );
  }
}

class _TarjetaHallazgo extends StatelessWidget {
  final Hallazgo hallazgo;

  const _TarjetaHallazgo({required this.hallazgo});

  @override
  Widget build(BuildContext context) {
    final h = hallazgo;
    final fecha = DateTime.tryParse(h.fecha);
    final p = h.personaje;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetalleHallazgoPage(hallazgo: h)),
        ),
        child: SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 112,
                child: Image.file(
                  File(h.fotoRuta),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColores.superficieAlta,
                    child: Icon(Icons.broken_image_outlined, color: AppColores.textoSuave),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (p != null) ...[
                            AvatarPersonaje(personaje: p, tamano: 28),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              p?.nombre ?? 'Personaje #${h.idPersonaje}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      _Linea(
                        icono: Icons.schedule,
                        texto: fecha != null
                            ? DateFormat('dd/MM/yyyy HH:mm').format(fecha)
                            : h.fecha,
                        color: AppColores.amarilloMorty,
                      ),
                      _Linea(
                        icono: Icons.location_on_outlined,
                        texto: '${h.latitud.toStringAsFixed(4)}, '
                            '${h.longitud.toStringAsFixed(4)}',
                        color: AppColores.verdePortal,
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.chevron_right, color: AppColores.textoSuave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;

  const _Linea({required this.icono, required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColores.textoSuave, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
