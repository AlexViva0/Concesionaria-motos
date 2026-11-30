import 'package:flutter/material.dart';

/// Portada de una moto. Busca el archivo en assets/motos/ y, si todavía
/// no existe, dibuja un recuadro con el ícono de una moto.
class ImagenMoto extends StatelessWidget {
  final String? imagen;
  final double radio;
  final double tamanoIcono;

  const ImagenMoto({
    super.key,
    required this.imagen,
    this.radio = 0,
    this.tamanoIcono = 56,
  });

  @override
  Widget build(BuildContext context) {
    final reemplazo = _Reemplazo(tamanoIcono: tamanoIcono);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: imagen == null || imagen!.isEmpty
          ? reemplazo
          : Image.asset(
              'assets/motos/$imagen',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, pila) => reemplazo,
            ),
    );
  }
}

class _Reemplazo extends StatelessWidget {
  final double tamanoIcono;

  const _Reemplazo({required this.tamanoIcono});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colores.primaryContainer, colores.tertiaryContainer],
        ),
      ),
      child: Icon(
        Icons.two_wheeler,
        size: tamanoIcono,
        color: colores.onPrimaryContainer.withValues(alpha: 0.6),
      ),
    );
  }
}
