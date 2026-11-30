import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../modelos/compra.dart';
import '../modelos/marca.dart';
import '../modelos/moto.dart';
import '../modelos/usuario.dart';

class ApiServicio {
  // Dirección de la API. Al compilar el APK se puede indicar con
  // --dart-define=API_URL=http://<ip-de-la-laptop>:8080
  static const String _urlApi = String.fromEnvironment('API_URL');

  // Si no se indicó, el emulador de Android ve a la laptop como 10.0.2.2
  // y en Linux la API está en localhost.
  static final String urlBase = _urlApi.isNotEmpty
      ? '$_urlApi/api'
      : Platform.isAndroid
      ? 'http://10.0.2.2:8080/api'
      : 'http://localhost:8080/api';

  static const Map<String, String> encabezados = {
    'Content-Type': 'application/json',
  };

  Future<List<Marca>> obtenerMarcas() async {
    final respuesta = await http.get(Uri.parse('$urlBase/marcas'));
    if (respuesta.statusCode != 200) {
      throw Exception('No se pudieron cargar las marcas');
    }
    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as List;
    return datos
        .map((elemento) => Marca.fromJson(elemento as Map<String, dynamic>))
        .toList();
  }

  Future<List<Moto>> obtenerMotos() async {
    final respuesta = await http.get(Uri.parse('$urlBase/motos'));
    if (respuesta.statusCode != 200) {
      throw Exception('No se pudieron cargar las motos');
    }
    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as List;
    return datos
        .map((elemento) => Moto.fromJson(elemento as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardarMoto(Moto moto) async {
    final cuerpo = jsonEncode(moto.toJson());
    final respuesta = moto.id == null
        ? await http.post(
            Uri.parse('$urlBase/motos'),
            headers: encabezados,
            body: cuerpo,
          )
        : await http.put(
            Uri.parse('$urlBase/motos/${moto.id}'),
            headers: encabezados,
            body: cuerpo,
          );
    if (respuesta.statusCode != 200 && respuesta.statusCode != 201) {
      throw Exception('No se pudo guardar la moto');
    }
  }

  Future<void> eliminarMoto(int id) async {
    final respuesta = await http.delete(Uri.parse('$urlBase/motos/$id'));
    if (respuesta.statusCode == 409) {
      throw Exception('No se puede eliminar una moto que ya se vendió');
    }
    if (respuesta.statusCode != 204) {
      throw Exception('No se pudo eliminar la moto');
    }
  }

  // ---------- Usuarios ----------

  /// Devuelve el usuario si el correo y la contraseña son correctos.
  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    final respuesta = await http.post(
      Uri.parse('$urlBase/usuarios/login'),
      headers: encabezados,
      body: jsonEncode({'correo': correo, 'contrasena': contrasena}),
    );
    if (respuesta.statusCode == 401) {
      throw Exception('Correo o contraseña incorrectos');
    }
    if (respuesta.statusCode != 200) {
      throw Exception('No se pudo iniciar sesión');
    }
    return Usuario.fromJson(_leer(respuesta) as Map<String, dynamic>);
  }

  Future<Usuario> registrar(
    String nombre,
    String correo,
    String contrasena,
  ) async {
    final respuesta = await http.post(
      Uri.parse('$urlBase/usuarios/registro'),
      headers: encabezados,
      body: jsonEncode({
        'nombre': nombre,
        'correo': correo,
        'contrasena': contrasena,
      }),
    );
    if (respuesta.statusCode == 409) {
      throw Exception('Ese correo ya está registrado');
    }
    if (respuesta.statusCode != 201) {
      throw Exception('No se pudo crear la cuenta');
    }
    return Usuario.fromJson(_leer(respuesta) as Map<String, dynamic>);
  }

  // ---------- Favoritos ----------

  Future<List<Moto>> obtenerFavoritos(int usuarioId) async {
    final respuesta = await http.get(
      Uri.parse('$urlBase/usuarios/$usuarioId/favoritos'),
    );
    if (respuesta.statusCode != 200) {
      throw Exception('No se pudieron cargar los favoritos');
    }
    return (_leer(respuesta) as List)
        .map((elemento) => Moto.fromJson(elemento as Map<String, dynamic>))
        .toList();
  }

  Future<void> agregarFavorito(int usuarioId, int motoId) async {
    final respuesta = await http.post(
      Uri.parse('$urlBase/usuarios/$usuarioId/favoritos/$motoId'),
    );
    if (respuesta.statusCode != 201) {
      throw Exception('No se pudo guardar el favorito');
    }
  }

  Future<void> quitarFavorito(int usuarioId, int motoId) async {
    final respuesta = await http.delete(
      Uri.parse('$urlBase/usuarios/$usuarioId/favoritos/$motoId'),
    );
    if (respuesta.statusCode != 204) {
      throw Exception('No se pudo quitar el favorito');
    }
  }

  // ---------- Compras ----------

  /// Compra simulada: la API registra la compra y baja el stock en 1.
  Future<Compra> comprar(int usuarioId, int motoId, String metodoPago) async {
    final respuesta = await http.post(
      Uri.parse('$urlBase/compras'),
      headers: encabezados,
      body: jsonEncode({
        'usuarioId': usuarioId,
        'motoId': motoId,
        'metodoPago': metodoPago,
      }),
    );
    if (respuesta.statusCode == 409) {
      throw Exception('Esta moto ya no tiene unidades disponibles');
    }
    if (respuesta.statusCode != 201) {
      throw Exception('No se pudo completar la compra');
    }
    return Compra.fromJson(_leer(respuesta) as Map<String, dynamic>);
  }

  Future<List<Compra>> obtenerCompras(int usuarioId) async {
    final respuesta = await http.get(
      Uri.parse('$urlBase/usuarios/$usuarioId/compras'),
    );
    if (respuesta.statusCode != 200) {
      throw Exception('No se pudieron cargar las compras');
    }
    return (_leer(respuesta) as List)
        .map((elemento) => Compra.fromJson(elemento as Map<String, dynamic>))
        .toList();
  }

  /// Convierte el cuerpo de la respuesta (con acentos) en datos de Dart.
  dynamic _leer(http.Response respuesta) =>
      jsonDecode(utf8.decode(respuesta.bodyBytes));
}
