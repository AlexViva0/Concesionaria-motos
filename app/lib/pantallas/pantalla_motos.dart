import 'package:flutter/material.dart';

import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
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
        const SnackBar(content: Text('No se pudo eliminar la moto')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Concesionaria de motos'),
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
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo conectar con la API'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _recargar,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          final motos = snapshot.data ?? [];
          if (motos.isEmpty) {
            return const Center(child: Text('No hay motos registradas'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: motos.length,
            itemBuilder: (context, indice) {
              final moto = motos[indice];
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
                    onPressed: () => _eliminar(moto),
                  ),
                  onTap: () => _abrirFormulario(moto),
                ),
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
