import 'dart:io';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/core/models/personaje_model.dart';
import 'package:flutter/material.dart';
class ImagenPersonaje extends StatelessWidget {
  final Personaje personaje;
  final BoxFit fit;

  const ImagenPersonaje({super.key, required this.personaje, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final local = personaje.imagenLocal;
    if (local != null && File(local).existsSync()) {
      return Image.file(File(local), fit: fit, errorBuilder: _error);
    }
    return Image.network(
      personaje.imagenUrl,
      fit: fit,
      errorBuilder: _error,
      loadingBuilder: (context, child, progreso) {
        if (progreso == null) return child;
        return const ColoredBox(color: AppColores.superficieAlta);
      },
    );
  }

  Widget _error(BuildContext context, Object error, StackTrace? stack) {
    return const ColoredBox(
      color: AppColores.superficieAlta,
      child: Center(
        child: Icon(Icons.person_outline, color: AppColores.textoSuave, size: 40),
      ),
    );
  }
}

class AvatarPersonaje extends StatelessWidget {
  final Personaje personaje;
  final double tamano;

  const AvatarPersonaje({super.key, required this.personaje, this.tamano = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColores.verdePortal, width: 2),
      ),
      child: ClipOval(child: ImagenPersonaje(personaje: personaje)),
    );
  }
}
