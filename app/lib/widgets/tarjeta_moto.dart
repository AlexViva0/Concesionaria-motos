import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../utilidades/formato.dart';
import 'imagen_moto.dart';

/// Fila del inventario (pantalla del administrador).
class TarjetaMoto extends StatelessWidget {
  final Moto moto;
  final VoidCallback alTocar;
  final VoidCallback alEliminar;

  const TarjetaMoto({
    super.key,
    required this.moto,
    required this.alTocar,
    required this.alEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
        leading: SizedBox(
          width: 72,
          height: 48,
          child: ImagenMoto(imagen: moto.imagen, radio: 10, tamanoIcono: 28),
        ),
        title: Text(
          '${moto.marca.nombre} ${moto.modelo}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${moto.anio} · ${moto.cilindrada} cc · '
          '${formatoPrecio(moto.precio)} · '
          'Stock: ${moto.stock}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: alEliminar,
        ),
        onTap: alTocar,
      ),
    );
  }
}
