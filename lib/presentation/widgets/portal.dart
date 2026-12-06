import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:flutter/material.dart';

class Portal extends StatelessWidget {
  final double tamano;
  final IconData icono;

  const Portal({super.key, this.tamano = 140, this.icono = Icons.travel_explore});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            AppColores.verdeBrillo,
            AppColores.verdePortal,
            Color(0xFF3F7D1E),
            AppColores.espacio,
          ],
          stops: [0.0, 0.45, 0.8, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColores.verdePortal.withValues(alpha: 0.45),
            blurRadius: 40,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Icon(icono, size: tamano * 0.42, color: AppColores.espacio),
    );
  }
}
