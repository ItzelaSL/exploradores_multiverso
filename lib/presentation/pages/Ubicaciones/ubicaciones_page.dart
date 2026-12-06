import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/models/ubicacion_model.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/personajes_relacionados_page.dart';
import 'package:exploradores_multiverso/core/utils/textos.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_chip.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/widgets/pie_lista.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/ubicaciones_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/estado_mensaje.dart';

class UbicacionesPage extends StatefulWidget {
  const UbicacionesPage({super.key});

  @override
  State<UbicacionesPage> createState() => _UbicacionesPageState();
}

class _UbicacionesPageState extends State<UbicacionesPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final posicion = _scrollController.position;
      if (posicion.pixels >= posicion.maxScrollExtent - 200) {
        context.read<UbicacionesViewModel>().cargarMas();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<UbicacionesViewModel>();
      if (vm.ubicaciones.isEmpty) vm.cargarInicial();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UbicacionesViewModel>();

    if (vm.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.mensajeError != null) {
      return EstadoMensaje(
        icono: vm.sinConexion ? Icons.wifi_off : Icons.error_outline,
        color: vm.sinConexion ? AppColores.amarilloMorty : AppColores.muerto,
        mensaje: vm.mensajeError!,
        accion: 'Reintentar',
        alPresionar: vm.cargarInicial,
      );
    }

    if (vm.vacio) {
      return const EstadoMensaje(
        icono: Icons.public,
        color: AppColores.cianRick,
        mensaje: 'No hay ubicaciones para mostrar.',
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarInicial,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        itemCount: vm.ubicaciones.length + 1,
        itemBuilder: (context, index) {
          if (index == vm.ubicaciones.length) {
            return PieLista(
              cargandoMas: vm.cargandoMas,
              error: vm.errorCargarMas,
              alReintentar: vm.cargarMas,
            );
          }

          final u = vm.ubicaciones[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _verPersonajes(u),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColores.verdePortal.withValues(alpha: 0.35),
                              AppColores.verdePortal.withValues(alpha: 0.08),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.public,
                          color: AppColores.verdePortal,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.nombre,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Textos.noDisponible(u.dimension),
                              style: const TextStyle(
                                color: AppColores.cianRick,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Etiqueta(
                                  texto: Textos.noDisponible(u.tipo),
                                  color: AppColores.verdePortal,
                                ),
                                Etiqueta(
                                  texto:
                                      '${u.totalResidentes} ${u.totalResidentes == 1 ? 'residente' : 'residentes'}',
                                  color: AppColores.amarilloMorty,
                                  icono: Icons.people_outline,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColores.textoSuave,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _verPersonajes(Ubicacion u) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PersonajesRelacionadosPage(
          titulo: u.nombre,
          subtitulo:
              '${Textos.noDisponible(u.tipo)} · ${u.totalResidentes} '
              '${u.totalResidentes == 1 ? 'residente' : 'residentes'}',
          ids: u.idsResidentes,
          mensajeVacio: 'Esta ubicación no tiene residentes registrados.',
        ),
      ),
    );
  }
}
