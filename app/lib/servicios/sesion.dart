import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modelos/moto.dart';
import '../modelos/usuario.dart';
import 'api_servicio.dart';

/// Guarda el estado que comparte toda la app: el usuario que inició sesión,
/// sus favoritos y el tema (claro u oscuro).
///
/// Es un ChangeNotifier: cuando algo cambia llama a notifyListeners() y las
/// pantallas que lo escuchan se vuelven a dibujar.
/// Con shared_preferences los datos se guardan en el teléfono, así la sesión
/// sigue abierta aunque se cierre la app.
class Sesion extends ChangeNotifier {
  Sesion._();

  static final Sesion instancia = Sesion._();

  static const _claveUsuario = 'usuario';
  static const _claveFavoritos = 'favoritos';
  static const _claveModoOscuro = 'modo_oscuro';

  final ApiServicio _api = ApiServicio();
  late SharedPreferences _preferencias;

  Usuario? usuario;
  Set<int> favoritos = {};
  bool modoOscuro = false;

  /// Se llama una vez al abrir la app.
  Future<void> cargar() async {
    _preferencias = await SharedPreferences.getInstance();
    modoOscuro = _preferencias.getBool(_claveModoOscuro) ?? false;
    final texto = _preferencias.getString(_claveUsuario);
    if (texto != null) {
      usuario = Usuario.fromJson(jsonDecode(texto) as Map<String, dynamic>);
      favoritos = (_preferencias.getStringList(_claveFavoritos) ?? [])
          .map(int.parse)
          .toSet();
      _sincronizarFavoritos();
    }
  }

  Future<void> iniciar(Usuario nuevoUsuario) async {
    usuario = nuevoUsuario;
    await _preferencias.setString(_claveUsuario, jsonEncode(usuario!.toJson()));
    notifyListeners();
    await _sincronizarFavoritos();
  }

  Future<void> cerrar() async {
    usuario = null;
    favoritos = {};
    await _preferencias.remove(_claveUsuario);
    await _preferencias.remove(_claveFavoritos);
    notifyListeners();
  }

  bool esFavorito(Moto moto) => favoritos.contains(moto.id);

  /// Agrega o quita la moto de favoritos en la API y en el teléfono.
  Future<void> alternarFavorito(Moto moto) async {
    final id = moto.id!;
    final agregar = !favoritos.contains(id);
    agregar ? favoritos.add(id) : favoritos.remove(id);
    notifyListeners();
    try {
      agregar
          ? await _api.agregarFavorito(usuario!.id, id)
          : await _api.quitarFavorito(usuario!.id, id);
      await _guardarFavoritos();
    } catch (e) {
      // Si la API falla, se deshace el cambio.
      agregar ? favoritos.remove(id) : favoritos.add(id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> cambiarTema(bool oscuro) async {
    modoOscuro = oscuro;
    await _preferencias.setBool(_claveModoOscuro, oscuro);
    notifyListeners();
  }

  Future<void> _sincronizarFavoritos() async {
    try {
      final motos = await _api.obtenerFavoritos(usuario!.id);
      favoritos = motos.map((moto) => moto.id!).toSet();
      await _guardarFavoritos();
      notifyListeners();
    } catch (e) {
      // Sin conexión: se quedan los favoritos guardados en el teléfono.
    }
  }

  Future<void> _guardarFavoritos() => _preferencias.setStringList(
    _claveFavoritos,
    favoritos.map((id) => id.toString()).toList(),
  );
}
