import 'marca.dart';

class Moto {
  final int? id;
  final String modelo;
  final int anio;
  final int cilindrada;
  final double precio;
  final int stock;
  final Marca marca;
  final String? tipo;
  final int? potencia;
  final String? descripcion;
  final String? imagen;

  const Moto({
    this.id,
    required this.modelo,
    required this.anio,
    required this.cilindrada,
    required this.precio,
    required this.stock,
    required this.marca,
    this.tipo,
    this.potencia,
    this.descripcion,
    this.imagen,
  });

  String get nombreCompleto => '${marca.nombre} $modelo';

  bool get disponible => stock > 0;

  factory Moto.fromJson(Map<String, dynamic> json) {
    return Moto(
      id: json['id'] as int,
      modelo: json['modelo'] as String,
      anio: json['anio'] as int,
      cilindrada: json['cilindrada'] as int,
      precio: (json['precio'] as num).toDouble(),
      stock: json['stock'] as int,
      marca: Marca.fromJson(json['marca'] as Map<String, dynamic>),
      tipo: json['tipo'] as String?,
      potencia: json['potencia'] as int?,
      descripcion: json['descripcion'] as String?,
      imagen: json['imagen'] as String?,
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
      'tipo': tipo,
      'potencia': potencia,
      'descripcion': descripcion,
      'imagen': imagen,
    };
  }
}
