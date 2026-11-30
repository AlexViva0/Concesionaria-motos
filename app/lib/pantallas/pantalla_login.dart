import 'package:flutter/material.dart';

import '../servicios/api_servicio.dart';
import '../servicios/sesion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_texto.dart';
import '../widgets/encabezado_marca.dart';
import 'pantalla_registro.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final ApiServicio _api = ApiServicio();
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) {
      return;
    }
    setState(() => _cargando = true);
    try {
      final usuario = await _api.iniciarSesion(
        _correo.text.trim(),
        _contrasena.text,
      );
      // Al guardar el usuario en la sesión, main.dart cambia a la pantalla principal.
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
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const EncabezadoMarca(
            titulo: 'Bienvenido',
            subtitulo: 'Inicia sesión para ver el catálogo',
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  const SizedBox(height: 8),
                  BotonPrincipal(
                    texto: 'Iniciar sesión',
                    icono: Icons.login,
                    cargando: _cargando,
                    alPresionar: _entrar,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('¿No tienes cuenta?', style: textos.bodyMedium),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PantallaRegistro(),
                          ),
                        ),
                        child: const Text('Regístrate'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Cuenta de prueba: cliente@motos.com / cliente123\n'
                    'Administrador: admin@motos.com / admin123',
                    textAlign: TextAlign.center,
                    style: textos.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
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
