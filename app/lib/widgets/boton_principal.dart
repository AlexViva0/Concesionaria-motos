import 'package:flutter/material.dart';

/// Botón grande con ícono que muestra un indicador mientras carga.
class BotonPrincipal extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback? alPresionar;
  final bool cargando;

  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.icono,
    required this.alPresionar,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: cargando ? null : alPresionar,
        icon: cargando
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icono),
        label: Text(texto),
      ),
    );
  }
}
