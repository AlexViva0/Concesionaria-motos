import 'package:flutter/material.dart';

import '../modelos/compra.dart';
import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../utilidades/formato.dart';
import '../widgets/imagen_moto.dart';
import '../widgets/vista_mensaje.dart';
import 'pantalla_recibo.dart';

/// Historial de compras del usuario.
class PantallaCompras extends StatefulWidget {
  const PantallaCompras({super.key});

  @override
  State<PantallaCompras> createState() => _PantallaComprasState();
}

class _PantallaComprasState extends State<PantallaCompras> {
  final ApiServicio _api = ApiServicio();
  late Future<List<Compra>> _compras;

  @override
  void initState() {
    super.initState();
    _compras = _api.obtenerCompras(Sesion.instancia.usuario!.id);
  }

  void _recargar() {
    setState(() {
      _compras = _api.obtenerCompras(Sesion.instancia.usuario!.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis compras')),
      body: FutureBuilder<List<Compra>>(
        future: _compras,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return VistaMensaje(
              icono: Icons.wifi_off,
              mensaje: 'No se pudieron cargar tus compras',
              textoBoton: 'Reintentar',
              alPresionar: _recargar,
            );
          }
          final compras = snapshot.data ?? [];
          if (compras.isEmpty) {
            return const VistaMensaje(
              icono: Icons.receipt_long_outlined,
              mensaje: 'Todavía no has comprado ninguna moto',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: compras.length,
            itemBuilder: (context, indice) {
              final compra = compras[indice];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: SizedBox(
                    width: 80,
                    height: 50,
                    child: ImagenMoto(
                      imagen: compra.moto.imagen,
                      radio: 10,
                      tamanoIcono: 28,
                    ),
                  ),
                  title: Text(
                    compra.moto.nombreCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${compra.folio} · ${formatoFecha(compra.fecha)}',
                  ),
                  trailing: Text(
                    formatoPrecio(compra.precio),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PantallaRecibo(
                        compra: compra,
                        conFelicitacion: false,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
