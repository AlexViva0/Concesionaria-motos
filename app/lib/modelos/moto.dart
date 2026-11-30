import 'marca.dart';

class Moto {
  final int? id;
  final String modelo;
  final int anio;
  final int cilindrada;
  final double precio;
  final int stock;
  final Marca marca;

  const Moto({
    this.id,
    required this.modelo,
    required this.anio,
    required this.cilindrada,
    required this.precio,
    required this.stock,
    required this.marca,
  });

  factory Moto.fromJson(Map<String, dynamic> json) {
    return Moto(
      id: json['id'] as int,
      modelo: json['modelo'] as String,
      anio: json['anio'] as int,
      cilindrada: json['cilindrada'] as int,
      precio: (json['precio'] as num).toDouble(),
      stock: json['stock'] as int,
      marca: Marca.fromJson(json['marca'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'modelo': modelo,
      'anio': anio,
      'cilindrada': cilindrada,
      'precio': precio,
      'stock': stock,
      'marca': {'id': marca.id},
    };
  }
}
