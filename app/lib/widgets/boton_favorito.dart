import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../servicios/sesion.dart';

/// Corazón para agregar o quitar una moto de favoritos.
/// Escucha a la Sesion, así se actualiza en todas las pantallas a la vez.
class BotonFavorito extends StatelessWidget {
  final Moto moto;
  final bool conFondo;

  const BotonFavorito({super.key, required this.moto, this.conFondo = true});

  Future<void> _alternar(BuildContext context) async {
    try {
      await Sesion.instancia.alternarFavorito(moto);
    } catch (e) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el favorito')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Sesion.instancia,
      builder: (context, _) {
        final favorito = Sesion.instancia.esFavorito(moto);
        return IconButton(
          tooltip: favorito ? 'Quitar de favoritos' : 'Agregar a favoritos',
          style: conFondo
              ? IconButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.85),
                )
              : null,
          onPressed: () => _alternar(context),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (hijo, animacion) =>
                ScaleTransition(scale: animacion, child: hijo),
            child: Icon(
              favorito ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(favorito),
              color: favorito ? Colors.red : null,
            ),
          ),
        );
      },
    );
  }
}
