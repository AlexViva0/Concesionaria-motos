import 'moto.dart';

class Compra {
  final int id;
  final String folio;
  final Moto moto;
  final double precio;
  final String metodoPago;
  final DateTime fecha;

  const Compra({
    required this.id,
    required this.folio,
    required this.moto,
    required this.precio,
    required this.metodoPago,
    required this.fecha,
  });

  factory Compra.fromJson(Map<String, dynamic> json) {
    return Compra(
      id: json['id'] as int,
      folio: json['folio'] as String,
      moto: Moto.fromJson(json['moto'] as Map<String, dynamic>),
      precio: (json['precio'] as num).toDouble(),
      metodoPago: json['metodoPago'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
    );
  }
}
