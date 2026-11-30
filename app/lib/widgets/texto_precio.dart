import 'package:flutter/material.dart';

import '../utilidades/formato.dart';

/// Precio en pesos con formato, por ejemplo "$179,900 MXN".
class TextoPrecio extends StatelessWidget {
  final double precio;
  final double tamano;

  const TextoPrecio({super.key, required this.precio, this.tamano = 18});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: formatoPrecio(precio),
            style: TextStyle(
              fontSize: tamano,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          TextSpan(
            text: ' MXN',
            style: TextStyle(
              fontSize: tamano * 0.6,
              color: colores.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
