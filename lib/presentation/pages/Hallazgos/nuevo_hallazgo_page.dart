import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/hallazgos_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/nuevo_hallazgo_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/dato_fila.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_chip.dart';
import 'package:exploradores_multiverso/presentation/widgets/imagen_personaje.dart';

class NuevoHallazgoPage extends StatefulWidget {
  final Personaje personaje;

  const NuevoHallazgoPage({super.key, required this.personaje});

  @override
  State<NuevoHallazgoPage> createState() => _NuevoHallazgoPageState();
}

class _NuevoHallazgoPageState extends State<NuevoHallazgoPage> with WidgetsBindingObserver {
  final _notaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NuevoHallazgoViewModel>().iniciar(widget.personaje);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<NuevoHallazgoViewModel>().alVolverALaApp();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _guardar(NuevoHallazgoViewModel vm) async {
    final ok = await vm.guardar(_notaController.text);
    if (!mounted) return;
    if (ok) {
      context.read<HallazgosViewModel>().cargar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hallazgo registrado')),
      );
      Navigator.pop(context, true);
    } else if (vm.mensajeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.mensajeError!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NuevoHallazgoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo hallazgo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  AvatarPersonaje(personaje: widget.personaje, tamano: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Personaje del hallazgo',
                          style: TextStyle(color: AppColores.textoSuave, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.personaje.nombre,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        EstadoChip(estado: widget.personaje.estado, compacto: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _seccionUbicacion(vm),
          const SizedBox(height: 12),
          _seccionFoto(vm),
          const SizedBox(height: 16),
          TextField(
            controller: _notaController,
            maxLines: 3,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Nota (opcional)',
              alignLabelWithHint: true,
              prefixIcon: Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: Icon(Icons.notes),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: vm.puedeGuardar ? () => _guardar(vm) : null,
            icon: vm.guardando
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColores.espacio),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Guardar hallazgo'),
          ),
          if (!vm.puedeGuardar && !vm.guardando)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Para guardar se necesita la ubicación y una foto.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColores.textoSuave, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _seccionUbicacion(NuevoHallazgoViewModel vm) {
    Widget contenido;

    if (vm.obteniendoUbicacion) {
      contenido = const Row(
        children: [
          SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Text('Obteniendo ubicación...', style: TextStyle(color: AppColores.textoSuave)),
        ],
      );
    } else if (vm.posicion != null) {
      final pos = vm.posicion!;
      contenido = Column(
        children: [
          DatoFila(
            icono: Icons.my_location,
            titulo: 'Coordenadas',
            valor: '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}',
            color: AppColores.verdePortal,
          ),
          DatoFila(
            icono: Icons.gps_fixed,
            titulo: 'Precisión',
            valor: '± ${pos.accuracy.toStringAsFixed(0)} m',
            color: AppColores.verdePortal,
          ),
        ],
      );
    } else {
      contenido = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Aviso(texto: vm.errorUbicacion ?? 'Sin ubicación.'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: vm.obtenerUbicacion,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
              if (vm.ubicacionDesactivada)
                FilledButton(
                  onPressed: vm.abrirAjustesUbicacion,
                  child: const Text('Activar ubicación'),
                ),
              if (vm.ubicacionRequiereAjustes)
                FilledButton(
                  onPressed: vm.abrirAjustesApp,
                  child: const Text('Abrir ajustes'),
                ),
            ],
          ),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TituloSeccion(
              icono: Icons.location_on_outlined,
              texto: 'Ubicación',
              accion: vm.posicion != null
                  ? const Icon(Icons.check_circle, color: AppColores.verdePortal)
                  : null,
            ),
            const SizedBox(height: 12),
            contenido,
          ],
        ),
      ),
    );
  }

  Widget _seccionFoto(NuevoHallazgoViewModel vm) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TituloSeccion(
              icono: Icons.photo_camera_outlined,
              texto: 'Evidencia fotográfica',
              color: AppColores.cianRick,
              accion: vm.fotoTemporal != null
                  ? const Icon(Icons.check_circle, color: AppColores.verdePortal)
                  : null,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: vm.fotoTemporal != null
                    ? Image.file(File(vm.fotoTemporal!), fit: BoxFit.cover)
                    : const ColoredBox(
                        color: AppColores.superficieAlta,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                size: 44, color: AppColores.textoSuave),
                            SizedBox(height: 8),
                            Text(
                              'Toma o elige una foto',
                              style: TextStyle(color: AppColores.textoSuave),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: vm.guardando ? null : vm.tomarFoto,
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: vm.guardando ? null : vm.elegirFoto,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),
            if (vm.errorFoto != null) ...[
              const SizedBox(height: 8),
              _Aviso(texto: vm.errorFoto!),
              if (vm.fotoRequiereAjustes)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: vm.abrirAjustesApp,
                    child: const Text('Abrir ajustes'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String texto;

  const _Aviso({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColores.amarilloMorty.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColores.amarilloMorty.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColores.amarilloMorty, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto, style: const TextStyle(color: AppColores.texto)),
          ),
        ],
      ),
    );
  }
}
