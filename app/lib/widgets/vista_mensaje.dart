import 'package:flutter/material.dart';

class VistaMensaje extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final String? textoBoton;
  final VoidCallback? alPresionar;

  const VistaMensaje({
    super.key,
    required this.icono,
    required this.mensaje,
    this.textoBoton,
    this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            if (textoBoton != null && alPresionar != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: alPresionar, child: Text(textoBoton!)),
            ],
          ],
        ),
      ),
    );
  }
}
