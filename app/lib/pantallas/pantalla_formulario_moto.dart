import 'package:flutter/material.dart';

import '../modelos/marca.dart';
import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_texto.dart';
import '../widgets/vista_mensaje.dart';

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
  final _tipo = TextEditingController();
  final _potencia = TextEditingController();
  final _descripcion = TextEditingController();
  final _imagen = TextEditingController();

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
      _tipo.text = moto.tipo ?? '';
      _potencia.text = moto.potencia?.toString() ?? '';
      _descripcion.text = moto.descripcion ?? '';
      _imagen.text = moto.imagen ?? '';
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
    _tipo.dispose();
    _potencia.dispose();
    _descripcion.dispose();
    _imagen.dispose();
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
      tipo: _textoOpcional(_tipo),
      potencia: int.tryParse(_potencia.text.trim()),
      descripcion: _textoOpcional(_descripcion),
      imagen: _textoOpcional(_imagen),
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

  String? _textoOpcional(TextEditingController controlador) {
    final texto = controlador.text.trim();
    return texto.isEmpty ? null : texto;
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.moto != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar moto' : 'Nueva moto')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? VistaMensaje(icono: Icons.wifi_off, mensaje: _error!)
          : _marcas.isEmpty
          ? const VistaMensaje(
              icono: Icons.info_outline,
              mensaje: 'Primero registra una marca en la API',
            )
          : Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _marcaId,
                    decoration: const InputDecoration(
                      labelText: 'Marca',
                      prefixIcon: Icon(Icons.sell_outlined),
                    ),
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
                  const SizedBox(height: 12),
                  CampoTexto(
                    controlador: _modelo,
                    etiqueta: 'Modelo',
                    icono: Icons.two_wheeler,
                  ),
                  CampoTexto(
                    controlador: _anio,
                    etiqueta: 'Año',
                    esNumero: true,
                    icono: Icons.calendar_month,
                  ),
                  CampoTexto(
                    controlador: _cilindrada,
                    etiqueta: 'Cilindrada (cc)',
                    esNumero: true,
                    icono: Icons.settings,
                  ),
                  CampoTexto(
                    controlador: _potencia,
                    etiqueta: 'Potencia (hp, opcional)',
                    esNumero: true,
                    obligatorio: false,
                    icono: Icons.speed,
                  ),
                  CampoTexto(
                    controlador: _tipo,
                    etiqueta: 'Tipo (Naked, Deportiva...)',
                    obligatorio: false,
                    icono: Icons.category_outlined,
                  ),
                  CampoTexto(
                    controlador: _precio,
                    etiqueta: 'Precio',
                    esNumero: true,
                    icono: Icons.attach_money,
                  ),
                  CampoTexto(
                    controlador: _stock,
                    etiqueta: 'Stock',
                    esNumero: true,
                    icono: Icons.inventory_2_outlined,
                  ),
                  CampoTexto(
                    controlador: _imagen,
                    etiqueta: 'Imagen (archivo en assets/motos)',
                    obligatorio: false,
                    icono: Icons.image_outlined,
                  ),
                  CampoTexto(
                    controlador: _descripcion,
                    etiqueta: 'Descripción (opcional)',
                    obligatorio: false,
                    lineas: 3,
                    icono: Icons.notes,
                  ),
                  const SizedBox(height: 12),
                  BotonPrincipal(
                    texto: 'Guardar',
                    icono: Icons.save_outlined,
                    cargando: _guardando,
                    alPresionar: _guardar,
                  ),
                ],
              ),
            ),
    );
  }
}
