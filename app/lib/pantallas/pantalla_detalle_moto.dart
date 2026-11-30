import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../widgets/boton_favorito.dart';
import '../widgets/boton_principal.dart';
import '../widgets/dato_tecnico.dart';
import '../widgets/etiqueta_stock.dart';
import '../widgets/imagen_moto.dart';
import '../widgets/texto_precio.dart';
import 'pantalla_compra.dart';

class PantallaDetalleMoto extends StatelessWidget {
  final Moto moto;

  const PantallaDetalleMoto({super.key, required this.moto});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            // Botón de regresar con fondo, para que se vea sobre cualquier foto.
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            actions: [
              BotonFavorito(moto: moto),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'moto-${moto.id}',
                child: ImagenMoto(imagen: moto.imagen, tamanoIcono: 96),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                Text(
                  '${moto.marca.nombre.toUpperCase()} · ${moto.marca.pais}',
                  style: textos.labelLarge?.copyWith(
                    letterSpacing: 1.2,
                    color: colores.onSurfaceVariant,
                  ),
                ),
                Text(
                  moto.modelo,
                  style: textos.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextoPrecio(precio: moto.precio, tamano: 24),
                    ),
                    EtiquetaStock(stock: moto.stock),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Ficha técnica',
                  style: textos.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.4,
                  children: [
                    DatoTecnico(
                      icono: Icons.calendar_month,
                      valor: '${moto.anio}',
                      etiqueta: 'Modelo (año)',
                    ),
                    DatoTecnico(
                      icono: Icons.settings,
                      valor: '${moto.cilindrada} cc',
                      etiqueta: 'Cilindrada',
                    ),
                    DatoTecnico(
                      icono: Icons.speed,
                      valor: moto.potencia == null
                          ? '—'
                          : '${moto.potencia} hp',
                      etiqueta: 'Potencia',
                    ),
                    DatoTecnico(
                      icono: Icons.category_outlined,
                      valor: moto.tipo ?? '—',
                      etiqueta: 'Tipo',
                    ),
                  ],
                ),
                if (moto.descripcion != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Descripción',
                    style: textos.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    moto.descripcion!,
                    style: textos.bodyLarge?.copyWith(height: 1.5),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: BotonPrincipal(
            texto: moto.disponible ? 'Comprar' : 'Agotada',
            icono: Icons.shopping_bag_outlined,
            alPresionar: moto.disponible
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PantallaCompra(moto: moto),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
