import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exploradores_multiverso/core/models/hallazgo_model.dart';

class DetalleHallazgoPage extends StatelessWidget {
  final Hallazgo hallazgo;

  const DetalleHallazgoPage({super.key, required this.hallazgo});

  @override
  Widget build(BuildContext context) {
    final h = hallazgo;
    final p = h.personaje;
    final fecha = DateTime.tryParse(h.fecha);
    final local = p?.imagenLocal;
    final tieneLocal = local != null && File(local).existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del hallazgo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.file(
                File(h.fotoRuta),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Colors.black12,
                  child: Icon(Icons.broken_image_outlined, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundImage: tieneLocal
                  ? FileImage(File(local))
                  : NetworkImage(p?.imagenUrl ?? '') as ImageProvider,
              onBackgroundImageError: (_, __) {},
            ),
            title: Text(p?.nombre ?? 'Personaje #${h.idPersonaje}'),
            subtitle: Text(p != null ? '${p.especie} · ${p.estado}' : ''),
          ),
          const Divider(),
          _Dato(
            titulo: 'Fecha',
            valor: fecha != null ? DateFormat('dd/MM/yyyy HH:mm').format(fecha) : h.fecha,
          ),
          _Dato(titulo: 'Latitud', valor: h.latitud.toStringAsFixed(6)),
          _Dato(titulo: 'Longitud', valor: h.longitud.toStringAsFixed(6)),
          if (h.precision != null)
            _Dato(titulo: 'Precisión', valor: '${h.precision!.toStringAsFixed(0)} m'),
          _Dato(
            titulo: 'Origen de la foto',
            valor: h.origenFoto == Hallazgo.origenCamara ? 'Cámara' : 'Galería',
          ),
          if (h.nota != null) _Dato(titulo: 'Nota', valor: h.nota!),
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