import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../modelos/marca.dart';
import '../modelos/moto.dart';

class ApiServicio {
  static final String urlBase = Platform.isAndroid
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
    if (respuesta.statusCode != 204) {
      throw Exception('No se pudo eliminar la moto');
    }
  }
}
