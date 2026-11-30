import 'package:flutter/material.dart';

/// Opción seleccionable para el método de pago.
class OpcionPago extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final bool seleccionada;
  final VoidCallback alTocar;

  const OpcionPago({
    super.key,
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.seleccionada,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: seleccionada
            ? colores.primaryContainer
            : colores.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: seleccionada ? colores.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: alTocar,
          leading: Icon(icono, color: colores.primary),
          title: Text(
            titulo,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(descripcion),
          trailing: Icon(
            seleccionada ? Icons.check_circle : Icons.circle_outlined,
            color: seleccionada ? colores.primary : colores.outline,
          ),
        ),
      ),
    );
  }
}
