import 'package:flutter/material.dart';

import '../modelos/marca.dart';

/// Fila de chips para filtrar el catálogo por marca.
/// null significa "Todas".
class FiltroMarcas extends StatelessWidget {
  final List<Marca> marcas;
  final int? seleccionada;
  final ValueChanged<int?> alCambiar;

  const FiltroMarcas({
    super.key,
    required this.marcas,
    required this.seleccionada,
    required this.alCambiar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip('Todas', seleccionada == null, () => alCambiar(null)),
          for (final marca in marcas)
            _chip(
              marca.nombre,
              seleccionada == marca.id,
              () => alCambiar(marca.id),
            ),
        ],
      ),
    );
  }

  Widget _chip(String texto, bool activo, VoidCallback alTocar) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: activo,
        onSelected: (_) => alTocar(),
        showCheckmark: false,
      ),
    );
  }
}
