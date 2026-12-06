import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';
class DatoFila extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final Color color;
  final VoidCallback? alTocar;

  const DatoFila({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
    this.color = AppColores.cianRick,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final fila = Padding(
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
          if (alTocar != null)
            const Icon(Icons.chevron_right, color: AppColores.textoSuave),
        ],
      ),
    );
    if (alTocar == null) return fila;
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(12),
      child: fila,
    );
  }
}

class TituloSeccion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;
  final Widget? accion;

  const TituloSeccion({
    super.key,
    required this.icono,
    required this.texto,
    this.color = AppColores.verdePortal,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        if (accion != null) accion!,
      ],
    );
  }
}
