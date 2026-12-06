import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';
class DatoFila extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final Color color;

  const DatoFila({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
    this.color = AppColores.cianRick,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(color: AppColores.textoSuave, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    color: AppColores.texto,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
