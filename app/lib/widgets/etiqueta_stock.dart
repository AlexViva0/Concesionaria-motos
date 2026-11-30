import 'package:flutter/material.dart';

/// Etiqueta de color que dice cuántas unidades quedan.
class EtiquetaStock extends StatelessWidget {
  final int stock;

  const EtiquetaStock({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    final (texto, color) = switch (stock) {
      <= 0 => ('Agotada', Colors.red),
      <= 2 => ('Últimas $stock', Colors.orange),
      _ => ('$stock disponibles', Colors.green),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color.shade700,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
