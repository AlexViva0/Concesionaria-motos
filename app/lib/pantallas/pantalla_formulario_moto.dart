import 'package:flutter/material.dart';

import '../modelos/marca.dart';
import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';

class PantallaFormularioMoto extends StatefulWidget {
  final Moto? moto;

  const PantallaFormularioMoto({super.key, this.moto});

  @override
  State<PantallaFormularioMoto> createState() => _PantallaFormularioMotoState();
}

class _PantallaFormularioMotoState extends State<PantallaFormularioMoto> {
  final ApiServicio _api = ApiServicio();
  final _formulario = GlobalKey<FormState>();
  final _modelo = TextEditingController();
  final _anio = TextEditingController();
  final _cilindrada = TextEditingController();
  final _precio = TextEditingController();
  final _stock = TextEditingController();

  List<Marca> _marcas = [];
  int? _marcaId;
  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final moto = widget.moto;
    if (moto != null) {
      _modelo.text = moto.modelo;
      _anio.text = moto.anio.toString();
      _cilindrada.text = moto.cilindrada.toString();
      _precio.text = moto.precio.toStringAsFixed(0);
      _stock.text = moto.stock.toString();
      _marcaId = moto.marca.id;
    }
    _cargarMarcas();
  }

  @override
  void dispose() {
    _modelo.dispose();
    _anio.dispose();
    _cilindrada.dispose();
    _precio.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _cargarMarcas() async {
    try {
      final marcas = await _api.obtenerMarcas();
      setState(() {
        _marcas = marcas;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudieron cargar las marcas';
        _cargando = false;
      });
    }
  }

  String? _validarNumero(String? valor) {
    if (valor == null || num.tryParse(valor) == null) {
      return 'Escribe un número';
    }
    return null;
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) {
      return;
    }
    final moto = Moto(
      id: widget.moto?.id,
      modelo: _modelo.text.trim(),
      anio: int.parse(_anio.text),
      cilindrada: int.parse(_cilindrada.text),
      precio: double.parse(_precio.text),
      stock: int.parse(_stock.text),
      marca: _marcas.firstWhere((marca) => marca.id == _marcaId),
    );
    setState(() => _guardando = true);
    try {
      await _api.guardarMoto(moto);
      if (!mounted) {
        return;
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la moto')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.moto != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar moto' : 'Nueva moto')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _marcas.isEmpty
          ? const Center(child: Text('Primero registra una marca en la API'))
          : Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _marcaId,
                    decoration: const InputDecoration(labelText: 'Marca'),
                    items: _marcas
                        .map(
                          (marca) => DropdownMenuItem(
                            value: marca.id,
                            child: Text(marca.nombre),
                          ),
                        )
                        .toList(),
                    onChanged: (valor) => setState(() => _marcaId = valor),
                    validator: (valor) =>
                        valor == null ? 'Elige una marca' : null,
                  ),
                  TextFormField(
                    controller: _modelo,
                    decoration: const InputDecoration(labelText: 'Modelo'),
                    validator: (valor) =>
                        valor == null || valor.trim().isEmpty
                        ? 'Escribe el modelo'
                        : null,
                  ),
                  TextFormField(
                    controller: _anio,
                    decoration: const InputDecoration(labelText: 'Año'),
                    keyboardType: TextInputType.number,
                    validator: _validarNumero,
                  ),
                  TextFormField(
                    controller: _cilindrada,
                    decoration: const InputDecoration(
                      labelText: 'Cilindrada (cc)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: _validarNumero,
                  ),
                  TextFormField(
                    controller: _precio,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType: TextInputType.number,
                    validator: _validarNumero,
                  ),
                  TextFormField(
                    controller: _stock,
                    decoration: const InputDecoration(labelText: 'Stock'),
                    keyboardType: TextInputType.number,
                    validator: _validarNumero,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _guardando ? null : _guardar,
                    child: Text(_guardando ? 'Guardando...' : 'Guardar'),
                  ),
                ],
              ),
            ),
    );
  }
}
