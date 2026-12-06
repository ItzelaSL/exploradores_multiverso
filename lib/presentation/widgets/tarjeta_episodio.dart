import 'package:flutter/material.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/episodio_model.dart';
import 'package:exploradores_multiverso/presentation/pages/Personajes/personajes_relacionados_page.dart';

class TarjetaEpisodio extends StatelessWidget {
  final Episodio episodio;

  const TarjetaEpisodio({super.key, required this.episodio});

  @override
  Widget build(BuildContext context) {
    final e = episodio;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _verPersonajes(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColores.amarilloMorty.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      _temporada(e.codigo),
                      style: const TextStyle(
                        color: AppColores.amarilloMorty,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _episodio(e.codigo),
                      style: const TextStyle(
                        color: AppColores.amarilloMorty,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.nombre,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppColores.textoSuave,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            e.fechaEmision,
                            style: const TextStyle(
                              color: AppColores.textoSuave,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.people_outline,
                          size: 14,
                          color: AppColores.cianRick,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${e.totalPersonajes}',
                          style: const TextStyle(
                            color: AppColores.cianRick,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColores.textoSuave),
            ],
          ),
        ),
      ),
    );
  }

  String _temporada(String codigo) {
    final m = RegExp(r'S(\d+)').firstMatch(codigo);
    return m == null ? '' : 'T${int.parse(m.group(1)!)}';
  }

  String _episodio(String codigo) {
    final m = RegExp(r'E(\d+)').firstMatch(codigo);
    return m == null ? codigo : 'E${int.parse(m.group(1)!)}';
  }

  void _verPersonajes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PersonajesRelacionadosPage(
          titulo: episodio.nombre,
          subtitulo:
              '${episodio.codigo} · ${episodio.totalPersonajes} personajes',
          ids: episodio.idsPersonajes,
          mensajeVacio: 'Este episodio no tiene personajes registrados.',
        ),
      ),
    );
  }
}
