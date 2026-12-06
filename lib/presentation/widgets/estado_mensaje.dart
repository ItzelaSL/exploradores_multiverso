import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';

class EstadoMensaje extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final String? accion;
  final VoidCallback? alPresionar;
  final Color color;

  const EstadoMensaje({
    super.key,
    required this.icono,
    required this.mensaje,
    this.accion,
    this.alPresionar,
    this.color = AppColores.verdePortal,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: 0.30),
                    color.withValues(alpha: 0.04),
                  ],
                ),
                border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
              ),
              child: Icon(icono, size: 52, color: color),
            ),
            const SizedBox(height: 20),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColores.textoSuave,
                    height: 1.4,
                  ),
            ),
            if (accion != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: alPresionar,
                icon: const Icon(Icons.refresh),
                label: Text(accion!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
