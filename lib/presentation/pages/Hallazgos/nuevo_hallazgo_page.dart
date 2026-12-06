import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/nuevo_hallazgo_viewmodel.dart';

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
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundImage: NetworkImage(widget.personaje.imagenUrl),
              onBackgroundImageError: (_, __) {},
            ),
            title: Text(widget.personaje.nombre),
            subtitle: const Text('Personaje del hallazgo'),
          ),
          const SizedBox(height: 8),
          _seccionUbicacion(vm),
          const SizedBox(height: 16),
          _seccionFoto(vm),
          const SizedBox(height: 16),
          TextField(
            controller: _notaController,
            maxLines: 3,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Nota (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: vm.puedeGuardar ? () => _guardar(vm) : null,
            icon: vm.guardando
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: const Text('Guardar hallazgo'),
          ),
          if (!vm.puedeGuardar && !vm.guardando)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Para guardar se necesita la ubicación y una foto.',
                textAlign: TextAlign.center,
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
          Text('Obteniendo ubicación...'),
        ],
      );
    } else if (vm.posicion != null) {
      final pos = vm.posicion!;
      contenido = Text(
        'Lat: ${pos.latitude.toStringAsFixed(6)}\n'
        'Lon: ${pos.longitude.toStringAsFixed(6)}\n'
        'Precisión: ${pos.accuracy.toStringAsFixed(0)} m',
      );
    } else {
      contenido = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vm.errorUbicacion ?? 'Sin ubicación.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: vm.obtenerUbicacion,
                child: const Text('Reintentar'),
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
            const Row(
              children: [
                Icon(Icons.location_on_outlined),
                SizedBox(width: 8),
                Text('Ubicación'),
              ],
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
            const Row(
              children: [
                Icon(Icons.photo_camera_outlined),
                SizedBox(width: 8),
                Text('Evidencia fotográfica'),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: vm.fotoTemporal != null
                    ? Image.file(File(vm.fotoTemporal!), fit: BoxFit.cover)
                    : const ColoredBox(
                        color: Colors.black12,
                        child: Icon(Icons.image_outlined, size: 48),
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
              Text(
                vm.errorFoto!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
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