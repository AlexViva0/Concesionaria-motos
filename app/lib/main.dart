import 'package:flutter/material.dart';

import 'pantallas/pantalla_motos.dart';

void main() {
  runApp(const ConcesionariaApp());
}

class ConcesionariaApp extends StatelessWidget {
  const ConcesionariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Concesionaria de motos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const PantallaMotos(),
    );
  }
}
