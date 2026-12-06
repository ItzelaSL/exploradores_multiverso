import 'package:exploradores_multiverso/core/utils/textos.dart';
import 'package:flutter/material.dart';
class EstadoChip extends StatelessWidget {
  final String estado;
  final bool compacto;

  const EstadoChip({super.key, required this.estado, this.compacto = false});

  @override
  Widget build(BuildContext context) {
    final color = Textos.colorEstado(estado);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 8 : 12,
        vertical: compacto ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compacto ? 7 : 9,
            height: compacto ? 7 : 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: compacto ? 5 : 7),
          Text(
            Textos.estado(estado),
            style: TextStyle(
              color: color,
              fontSize: compacto ? 11 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
class Etiqueta extends StatelessWidget {
  final String texto;
  final Color color;
  final IconData? icono;

  const Etiqueta({super.key, required this.texto, required this.color, this.icono});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            texto,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
