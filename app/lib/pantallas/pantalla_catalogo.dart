import 'package:flutter/material.dart';

import '../modelos/marca.dart';
import '../modelos/moto.dart';
import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../widgets/filtro_marcas.dart';
import '../widgets/tarjeta_catalogo.dart';
import '../widgets/vista_mensaje.dart';
import 'pantalla_detalle_moto.dart';

class PantallaCatalogo extends StatefulWidget {
  const PantallaCatalogo({super.key});

  @override
  State<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends State<PantallaCatalogo> {
  final ApiServicio _api = ApiServicio();
  final _busqueda = TextEditingController();

  List<Moto> _motos = [];
  List<Marca> _marcas = [];
  int? _marcaId;
  bool _cargando = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = false;
    });
    try {
      // Las dos peticiones se hacen al mismo tiempo.
      final resultados = await Future.wait([
        _api.obtenerMotos(),
        _api.obtenerMarcas(),
      ]);
      final marcas = resultados[1] as List<Marca>;
      final motos = resultados[0] as List<Moto>;
      // Solo se muestran las marcas que tienen motos.
      final conMotos = motos.map((moto) => moto.marca.id).toSet();
      setState(() {
        _motos = motos;
        _marcas = marcas.where((m) => conMotos.contains(m.id)).toList();
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = true;
        _cargando = false;
      });
    }
  }

  /// Aplica el filtro de marca y el texto de búsqueda.
  List<Moto> get _filtradas {
    final texto = _busqueda.text.trim().toLowerCase();
    return _motos.where((moto) {
      final coincideMarca = _marcaId == null || moto.marca.id == _marcaId;
      final coincideTexto =
          texto.isEmpty ||
          moto.nombreCompleto.toLowerCase().contains(texto) ||
          (moto.tipo ?? '').toLowerCase().contains(texto);
      return coincideMarca && coincideTexto;
    }).toList();
  }

  Future<void> _abrirDetalle(Moto moto) async {
    // Se quita el foco del buscador para que no vuelva a abrir el teclado.
    FocusScope.of(context).unfocus();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PantallaDetalleMoto(moto: moto)),
    );
    // Al regresar se recarga, por si se compró una moto y cambió el stock.
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final nombre = Sesion.instancia.usuario?.nombre.split(' ').first ?? '';
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _cargar,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, $nombre 👋',
                        style: textos.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Encuentra tu próxima moto',
                        style: textos.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _busqueda,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Buscar por marca, modelo o tipo',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _busqueda.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () =>
                                      setState(() => _busqueda.clear()),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!_cargando && !_error)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FiltroMarcas(
                      marcas: _marcas,
                      seleccionada: _marcaId,
                      alCambiar: (id) => setState(() => _marcaId = id),
                    ),
                  ),
                ),
              ..._contenido(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _contenido() {
    if (_cargando) {
      return const [
        SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      ];
    }
    if (_error) {
      return [
        SliverFillRemaining(
          child: VistaMensaje(
            icono: Icons.wifi_off,
            mensaje: 'No se pudo conectar con la API',
            textoBoton: 'Reintentar',
            alPresionar: _cargar,
          ),
        ),
      ];
    }
    final motos = _filtradas;
    if (motos.isEmpty) {
      return const [
        SliverFillRemaining(
          child: VistaMensaje(
            icono: Icons.search_off,
            mensaje: 'No hay motos que coincidan con la búsqueda',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.builder(
          itemCount: motos.length,
          itemBuilder: (context, indice) => TarjetaCatalogo(
            moto: motos[indice],
            alTocar: () => _abrirDetalle(motos[indice]),
          ),
        ),
      ),
    ];
  }
}
