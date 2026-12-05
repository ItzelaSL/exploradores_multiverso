import 'package:flutter/material.dart';

class EstadoMensaje extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final String? accion;
  final VoidCallback? alPresionar;

  const EstadoMensaje({
    super.key,
    required this.icono,
    required this.mensaje,
    this.accion,
    this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            if (accion != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: alPresionar, child: Text(accion!)),
            ],
          ],
        ),
      ),
    );
  }
}