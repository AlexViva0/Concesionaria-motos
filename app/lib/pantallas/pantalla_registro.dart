import 'package:flutter/material.dart';

import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_texto.dart';
import '../widgets/encabezado_marca.dart';

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final ApiServicio _api = ApiServicio();
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmar = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formulario.currentState!.validate()) {
      return;
    }
    if (_contrasena.text != _confirmar.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }
    setState(() => _cargando = true);
    try {
      final usuario = await _api.registrar(
        _nombre.text.trim(),
        _correo.text.trim(),
        _contrasena.text,
      );
      if (!mounted) {
        return;
      }
      // Se cierra esta pantalla y la sesión abre el catálogo.
      Navigator.popUntil(context, (ruta) => ruta.isFirst);
      await Sesion.instancia.iniciar(usuario);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const EncabezadoMarca(
            titulo: 'Crear cuenta',
            subtitulo: 'Regístrate para guardar favoritos y comprar',
            conRegresar: true,
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampoTexto(
                    controlador: _nombre,
                    etiqueta: 'Nombre completo',
                    icono: Icons.person_outline,
                  ),
                  CampoTexto(
                    controlador: _correo,
                    etiqueta: 'Correo',
                    icono: Icons.email_outlined,
                    esCorreo: true,
                  ),
                  CampoTexto(
                    controlador: _contrasena,
                    etiqueta: 'Contraseña',
                    icono: Icons.lock_outline,
                    esContrasena: true,
                  ),
                  CampoTexto(
                    controlador: _confirmar,
                    etiqueta: 'Confirmar contraseña',
                    icono: Icons.lock_reset,
                    esContrasena: true,
                  ),
                  const SizedBox(height: 8),
                  BotonPrincipal(
                    texto: 'Crear cuenta',
                    icono: Icons.person_add_alt_1,
                    cargando: _cargando,
                    alPresionar: _registrar,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
