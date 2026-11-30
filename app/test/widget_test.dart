import 'package:flutter_test/flutter_test.dart';

import 'package:concesionaria/modelos/moto.dart';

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
}
