import 'package:flutter/material.dart';

import '../servicios/sesion.dart';
import 'pantalla_catalogo.dart';
import 'pantalla_compras.dart';
import 'pantalla_favoritos.dart';
import 'pantalla_motos.dart';
import 'pantalla_perfil.dart';

/// Pantalla con la barra de navegación inferior.
/// El administrador ve además la pestaña "Inventario" (el CRUD de motos).
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final esAdmin = Sesion.instancia.usuario?.esAdmin ?? false;
    final secciones = <(Widget, NavigationDestination)>[
      (
        const PantallaCatalogo(),
        const NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Catálogo',
        ),
      ),
      (
        const PantallaFavoritos(),
        const NavigationDestination(
          icon: Icon(Icons.favorite_outline),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favoritos',
        ),
      ),
      (
        const PantallaCompras(),
        const NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Compras',
        ),
      ),
      if (esAdmin)
        (
          const PantallaMotos(),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
        ),
      (
        const PantallaPerfil(),
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ),
    ];
    return Scaffold(
      // Cada vez que se cambia de pestaña se crea la pantalla de nuevo,
      // así los favoritos y las compras siempre están actualizados.
      body: secciones[_indice].$1,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (indice) => setState(() => _indice = indice),
        destinations: [for (final seccion in secciones) seccion.$2],
      ),
    );
  }
}
