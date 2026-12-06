import 'dart:io';
import 'package:exploradores_multiverso/presentation/pages/Hallazgos/detalle_hallazgo_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/hallazgos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';

class HallazgosPage extends StatelessWidget {
  const HallazgosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HallazgosViewModel>();
    final formato = DateFormat('dd/MM/yyyy HH:mm');

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: Icons.error_outline,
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
        itemCount: vm.hallazgos.length,
        itemBuilder: (context, index) {
          final h = vm.hallazgos[index];
          final fecha = DateTime.tryParse(h.fecha);
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(h.fotoRuta),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            title: Text(h.personaje?.nombre ?? 'Personaje #${h.idPersonaje}'),
            subtitle: Text(
              '${fecha != null ? formato.format(fecha) : h.fecha}\n'
              '${h.latitud.toStringAsFixed(4)}, ${h.longitud.toStringAsFixed(4)}',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetalleHallazgoPage(hallazgo: h)),
            ),
          );
        },
      ),
    );
  }
}