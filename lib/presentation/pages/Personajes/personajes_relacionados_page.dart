import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/detalle_personaje_page.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/personajes_relacionados_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';
import 'package:exploradores_multiverso/presentation/widgets/tarjeta_personaje.dart';

class PersonajesRelacionadosPage extends StatefulWidget {
  final String titulo;
  final String subtitulo;
  final List<int> ids;
  final String mensajeVacio;

  const PersonajesRelacionadosPage({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.ids,
    required this.mensajeVacio,
  });

  @override
  State<PersonajesRelacionadosPage> createState() =>
      _PersonajesRelacionadosPageState();
}

class _PersonajesRelacionadosPageState
    extends State<PersonajesRelacionadosPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PersonajesRelacionadosViewModel>().cargar(widget.ids);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PersonajesRelacionadosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              widget.subtitulo,
              style: const TextStyle(
                color: AppColores.textoSuave,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: _contenido(vm),
    );
  }

  Widget _contenido(PersonajesRelacionadosViewModel vm) {
    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        color: vm.sinConexion ? AppColores.amarilloMorty : AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.reintentar,
      );
    }

    if (vm.personajes.isEmpty) {
      return EstadoMensaje(
        icono: Icons.person_off_outlined,
        color: AppColores.cianRick,
        mensaje: widget.mensajeVacio,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: cuadriculaPersonajes,
      itemCount: vm.personajes.length,
      itemBuilder: (context, index) {
        final p = vm.personajes[index];
        return TarjetaPersonaje(
          personaje: p,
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
