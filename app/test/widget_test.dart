import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:concesionaria/modelos/marca.dart';
import 'package:concesionaria/modelos/moto.dart';
import 'package:concesionaria/widgets/tarjeta_moto.dart';

void main() {
  test('Moto.fromJson lee la moto y su marca', () {
    final moto = Moto.fromJson({
      'id': 1,
      'modelo': 'MT-07',
      'anio': 2024,
      'cilindrada': 689,
      'precio': 179900,
      'stock': 3,
      'marca': {'id': 1, 'nombre': 'Yamaha', 'pais': 'Japón'},
    });

    expect(moto.marca.nombre, 'Yamaha');
    expect(moto.precio, 179900.0);
    expect(moto.toJson()['marca'], {'id': 1});
  });

  testWidgets('TarjetaMoto muestra la marca y el modelo', (tester) async {
    const moto = Moto(
      id: 1,
      modelo: 'MT-07',
      anio: 2024,
      cilindrada: 689,
      precio: 179900,
      stock: 3,
      marca: Marca(id: 1, nombre: 'Yamaha', pais: 'Japón'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TarjetaMoto(moto: moto, alTocar: () {}, alEliminar: () {}),
        ),
      ),
    );

    expect(find.text('Yamaha MT-07'), findsOneWidget);
  });
}
