import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/imagen_moto.dart';
import '../widgets/opcion_pago.dart';
import '../widgets/texto_precio.dart';
import 'pantalla_recibo.dart';

/// Resumen de la compra y elección del método de pago (simulado).
class PantallaCompra extends StatefulWidget {
  final Moto moto;

  const PantallaCompra({super.key, required this.moto});

  @override
  State<PantallaCompra> createState() => _PantallaCompraState();
}

class _PantallaCompraState extends State<PantallaCompra> {
  final ApiServicio _api = ApiServicio();
  String _metodo = 'Tarjeta';
  bool _comprando = false;

  static const _metodos = {
    'Tarjeta': (Icons.credit_card, 'Débito o crédito'),
    'Transferencia': (Icons.account_balance, 'SPEI desde tu banco'),
    'Efectivo': (Icons.payments_outlined, 'Pago en la sucursal'),
  };

  Future<void> _confirmar() async {
    setState(() => _comprando = true);
    try {
      final compra = await _api.comprar(
        Sesion.instancia.usuario!.id,
        widget.moto.id!,
        _metodo,
      );
      if (!mounted) {
        return;
      }
      // Se reemplaza esta pantalla por el recibo, para no regresar a pagar otra vez.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PantallaRecibo(compra: compra)),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _comprando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final moto = widget.moto;
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar compra')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    height: 62,
                    child: ImagenMoto(
                      imagen: moto.imagen,
                      radio: 12,
                      tamanoIcono: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          moto.nombreCompleto,
                          style: textos.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text('${moto.anio} · ${moto.cilindrada} cc'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Método de pago',
            style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          for (final entrada in _metodos.entries)
            OpcionPago(
              icono: entrada.value.$1,
              titulo: entrada.key,
              descripcion: entrada.value.$2,
              seleccionada: _metodo == entrada.key,
              alTocar: () => setState(() => _metodo = entrada.key),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Compra simulada: no se hace ningún cargo real.'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('Total', style: textos.titleMedium),
                  const Spacer(),
                  TextoPrecio(precio: moto.precio, tamano: 22),
                ],
              ),
              const SizedBox(height: 12),
              BotonPrincipal(
                texto: 'Confirmar compra',
                icono: Icons.check_circle_outline,
                cargando: _comprando,
                alPresionar: _confirmar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
