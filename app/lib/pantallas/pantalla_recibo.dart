import 'package:flutter/material.dart';

import '../modelos/compra.dart';
import '../servicios/sesion.dart';
import '../utilidades/formato.dart';
import '../widgets/boton_principal.dart';
import '../widgets/imagen_moto.dart';

/// Comprobante que aparece después de una compra exitosa.
/// También se abre desde "Mis compras" (entonces conFelicitacion es false).
class PantallaRecibo extends StatelessWidget {
  final Compra compra;
  final bool conFelicitacion;

  const PantallaRecibo({
    super.key,
    required this.compra,
    this.conFelicitacion = true,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recibo'),
        automaticallyImplyLeading: !conFelicitacion,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (conFelicitacion) ...[
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, valor, hijo) =>
                  Transform.scale(scale: valor, child: hijo),
              child: const CircleAvatar(
                radius: 44,
                backgroundColor: Colors.green,
                child: Icon(Icons.check, size: 52, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Compra exitosa!',
              textAlign: TextAlign.center,
              style: textos.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Te esperamos en la sucursal para entregarte tu moto.',
              textAlign: TextAlign.center,
              style: textos.bodyMedium?.copyWith(
                color: colores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
          ],
          Card(
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ImagenMoto(imagen: compra.moto.imagen),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _fila('Folio', compra.folio, negrita: true),
                      _fila('Moto', compra.moto.nombreCompleto),
                      _fila('Año', '${compra.moto.anio}'),
                      _fila(
                        'Comprador',
                        Sesion.instancia.usuario?.nombre ?? '',
                      ),
                      _fila('Método de pago', compra.metodoPago),
                      _fila('Fecha', formatoFecha(compra.fecha)),
                      const Divider(height: 24),
                      _fila(
                        'Total pagado',
                        formatoPrecio(compra.precio),
                        negrita: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: conFelicitacion
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: BotonPrincipal(
                  texto: 'Volver al catálogo',
                  icono: Icons.storefront_outlined,
                  alPresionar: () =>
                      Navigator.popUntil(context, (ruta) => ruta.isFirst),
                ),
              ),
            )
          : null,
    );
  }

  Widget _fila(String etiqueta, String valor, {bool negrita = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(etiqueta)),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: negrita ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
