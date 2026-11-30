import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import 'boton_favorito.dart';
import 'etiqueta_stock.dart';
import 'imagen_moto.dart';
import 'texto_precio.dart';

/// Tarjeta grande del catálogo: portada, marca, modelo, precio y stock.
class TarjetaCatalogo extends StatelessWidget {
  final Moto moto;
  final VoidCallback alTocar;

  const TarjetaCatalogo({super.key, required this.moto, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: alTocar,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'moto-${moto.id}',
                      child: ImagenMoto(imagen: moto.imagen),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: BotonFavorito(moto: moto),
                  ),
                  if (moto.tipo != null)
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Chip(
                        label: Text(moto.tipo!),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    moto.marca.nombre.toUpperCase(),
                    style: textos.labelMedium?.copyWith(
                      letterSpacing: 1.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    moto.modelo,
                    style: textos.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextoPrecio(precio: moto.precio)),
                      EtiquetaStock(stock: moto.stock),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
