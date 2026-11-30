class Marca {
  final int id;
  final String nombre;
  final String pais;

  const Marca({required this.id, required this.nombre, required this.pais});

  factory Marca.fromJson(Map<String, dynamic> json) {
    return Marca(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      pais: json['pais'] as String,
    );
  }
}
