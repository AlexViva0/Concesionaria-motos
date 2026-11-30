import 'package:flutter/material.dart';

import '../modelos/moto.dart';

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
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.two_wheeler)),
        title: Text('${moto.marca.nombre} ${moto.modelo}'),
        subtitle: Text(
          '${moto.anio} · ${moto.cilindrada} cc · '
          '\$${moto.precio.toStringAsFixed(0)} · '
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
