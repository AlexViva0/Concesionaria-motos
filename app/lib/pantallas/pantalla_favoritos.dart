import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../widgets/tarjeta_catalogo.dart';
import '../widgets/vista_mensaje.dart';
import 'pantalla_detalle_moto.dart';

class PantallaFavoritos extends StatefulWidget {
  const PantallaFavoritos({super.key});

  @override
  State<PantallaFavoritos> createState() => _PantallaFavoritosState();
}

class _PantallaFavoritosState extends State<PantallaFavoritos> {
  final ApiServicio _api = ApiServicio();
  late Future<List<Moto>> _motos;

  @override
  void initState() {
    super.initState();
    _motos = _api.obtenerFavoritos(Sesion.instancia.usuario!.id);
  }

  void _recargar() {
    setState(() {
      _motos = _api.obtenerFavoritos(Sesion.instancia.usuario!.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: FutureBuilder<List<Moto>>(
        future: _motos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return VistaMensaje(
              icono: Icons.wifi_off,
              mensaje: 'No se pudieron cargar tus favoritos',
              textoBoton: 'Reintentar',
              alPresionar: _recargar,
            );
          }
          // Escucha la sesión: si se quita un corazón, la moto desaparece al instante.
          return ListenableBuilder(
            listenable: Sesion.instancia,
            builder: (context, _) {
              final motos = (snapshot.data ?? [])
                  .where(Sesion.instancia.esFavorito)
                  .toList();
              if (motos.isEmpty) {
                return const VistaMensaje(
                  icono: Icons.favorite_border,
                  mensaje: 'Aún no tienes favoritos.\nToca el corazón de una moto para guardarla aquí.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: motos.length,
                itemBuilder: (context, indice) => TarjetaCatalogo(
                  moto: motos[indice],
                  alTocar: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PantallaDetalleMoto(moto: motos[indice]),
                      ),
                    );
                    _recargar();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
