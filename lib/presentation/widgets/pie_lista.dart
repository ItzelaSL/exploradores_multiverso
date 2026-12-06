import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';

class PieLista extends StatelessWidget {
  final bool cargandoMas;
  final String? error;
  final VoidCallback alReintentar;

  const PieLista({
    super.key,
    required this.cargandoMas,
    required this.error,
    required this.alReintentar,
  });

  @override
  Widget build(BuildContext context) {
    if (cargandoMas) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColores.textoSuave),
            ),
            TextButton.icon(
              onPressed: alReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}
