import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'pantallas/pantalla_login.dart';
import 'pantallas/pantalla_principal.dart';
import 'servicios/sesion.dart';
import 'tema/tema_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fechas en español y la sesión guardada en el teléfono.
  await initializeDateFormatting('es_MX');
  await Sesion.instancia.cargar();
  // Espera a que se descargue la tipografía Poppins antes de dibujar,
  // para que los textos no cambien de tamaño al cargar.
  await GoogleFonts.pendingFonts([
    GoogleFonts.poppins(),
    GoogleFonts.poppins(fontWeight: FontWeight.w600),
    GoogleFonts.poppins(fontWeight: FontWeight.w700),
  ]);
  runApp(const ConcesionariaApp());
}

class ConcesionariaApp extends StatelessWidget {
  const ConcesionariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Escucha la sesión: si alguien inicia o cierra sesión, o cambia el tema,
    // la app se vuelve a dibujar sola.
    return ListenableBuilder(
      listenable: Sesion.instancia,
      builder: (context, _) {
        final sesion = Sesion.instancia;
        return MaterialApp(
          title: 'MotoTlaxiaco',
          debugShowCheckedModeBanner: false,
          theme: TemaApp.claro(),
          darkTheme: TemaApp.oscuro(),
          themeMode: sesion.modoOscuro ? ThemeMode.dark : ThemeMode.light,
          home: sesion.usuario == null
              ? const PantallaLogin()
              : PantallaPrincipal(key: ValueKey(sesion.usuario!.id)),
        );
      },
    );
  }
}
