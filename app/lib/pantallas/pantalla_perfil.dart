import 'package:flutter/material.dart';

import '../servicios/sesion.dart';

class PantallaPerfil extends StatelessWidget {
  const PantallaPerfil({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await Sesion.instancia.cerrar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = Sesion.instancia;
    final usuario = sesion.usuario!;
    final colores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final iniciales = usuario.nombre
        .split(' ')
        .where((parte) => parte.length > 2)
        .take(2)
        .map((parte) => parte[0].toUpperCase())
        .join();
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListenableBuilder(
        listenable: sesion,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: colores.primary,
                child: Text(
                  iniciales,
                  style: TextStyle(
                    fontSize: 32,
                    color: colores.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              usuario.nombre,
              textAlign: TextAlign.center,
              style: textos.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              usuario.correo,
              textAlign: TextAlign.center,
              style: textos.bodyMedium?.copyWith(
                color: colores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(
                avatar: Icon(
                  usuario.esAdmin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.person_outline,
                  size: 18,
                ),
                label: Text(usuario.esAdmin ? 'Administrador' : 'Cliente'),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      sesion.modoOscuro ? Icons.dark_mode : Icons.light_mode,
                    ),
                    title: const Text('Modo oscuro'),
                    value: sesion.modoOscuro,
                    onChanged: sesion.cambiarTema,
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite_outline),
                    title: const Text('Motos favoritas'),
                    trailing: Text('${sesion.favoritos.length}'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _cerrarSesion(context),
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: colores.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
