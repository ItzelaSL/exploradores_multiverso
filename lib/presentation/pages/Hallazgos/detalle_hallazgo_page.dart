import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';
import 'package:exploradores_multiverso/presentation/widgets/dato_fila.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_chip.dart';
import 'package:exploradores_multiverso/presentation/widgets/imagen_personaje.dart';

class DetalleHallazgoPage extends StatelessWidget {
  final Hallazgo hallazgo;

  const DetalleHallazgoPage({super.key, required this.hallazgo});

  @override
  Widget build(BuildContext context) {
    final h = hallazgo;
    final p = h.personaje;
    final fecha = DateTime.tryParse(h.fecha);
    final esCamara = h.origenFoto == Hallazgo.origenCamara;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del hallazgo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTema.radio),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(h.fotoRuta),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: AppColores.superficieAlta,
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 64,
                        color: AppColores.textoSuave,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xAA000000),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Etiqueta(
                        texto: esCamara ? 'Cámara' : 'Galería',
                        color: AppColores.amarilloMorty,
                        icono: esCamara ? Icons.photo_camera : Icons.photo_library,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (p != null) AvatarPersonaje(personaje: p, tamano: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p?.nombre ?? 'Personaje #${h.idPersonaje}',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        if (p != null) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              EstadoChip(estado: p.estado, compacto: true),
                              Etiqueta(texto: p.especie, color: AppColores.cianRick),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  DatoFila(
                    icono: Icons.schedule,
                    titulo: 'Fecha',
                    valor: fecha != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(fecha)
                        : h.fecha,
                    color: AppColores.amarilloMorty,
                  ),
                  DatoFila(
                    icono: Icons.my_location,
                    titulo: 'Coordenadas',
                    valor: '${h.latitud.toStringAsFixed(6)}, '
                        '${h.longitud.toStringAsFixed(6)}',
                    color: AppColores.verdePortal,
                  ),
                  if (h.precision != null)
                    DatoFila(
                      icono: Icons.gps_fixed,
                      titulo: 'Precisión',
                      valor: '± ${h.precision!.toStringAsFixed(0)} m',
                      color: AppColores.verdePortal,
                    ),
                  if (h.nota != null)
                    DatoFila(
                      icono: Icons.notes,
                      titulo: 'Nota',
                      valor: h.nota!,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
