import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
import '../widgets/tarjeta_moto.dart';
import '../widgets/vista_mensaje.dart';
import 'pantalla_formulario_moto.dart';

class PantallaMotos extends StatefulWidget {
  const PantallaMotos({super.key});

  @override
  State<PantallaMotos> createState() => _PantallaMotosState();
}

class _PantallaMotosState extends State<PantallaMotos> {
  final ApiServicio _api = ApiServicio();
  late Future<List<Moto>> _motos;

  @override
  void initState() {
    super.initState();
    _motos = _api.obtenerMotos();
  }

  void _recargar() {
    setState(() {
      _motos = _api.obtenerMotos();
    });
  }

  Future<void> _abrirFormulario(Moto? moto) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PantallaFormularioMoto(moto: moto)),
    );
    if (guardado == true) {
      _recargar();
    }
  }

  Future<void> _eliminar(Moto moto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Eliminar moto'),
        content: Text('¿Eliminar ${moto.marca.nombre} ${moto.modelo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) {
      return;
    }
    try {
      await _api.eliminarMoto(moto.id!);
      _recargar();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(onPressed: _recargar, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Moto>>(
        future: _motos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return VistaMensaje(
              icono: Icons.wifi_off,
              mensaje: 'No se pudo conectar con la API',
              textoBoton: 'Reintentar',
              alPresionar: _recargar,
            );
          }
          final motos = snapshot.data ?? [];
          if (motos.isEmpty) {
            return const VistaMensaje(
              icono: Icons.two_wheeler,
              mensaje: 'No hay motos registradas',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: motos.length,
            itemBuilder: (context, indice) {
              final moto = motos[indice];
              return TarjetaMoto(
                moto: moto,
                alTocar: () => _abrirFormulario(moto),
                alEliminar: () => _eliminar(moto),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
