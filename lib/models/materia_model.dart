class Materia {
  int? id;
  String nombre;
  String colorHex;

  Materia({this.id, required this.nombre, required this.colorHex});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'colorHex': colorHex,
    };
  }

  factory Materia.fromMap(Map<String, dynamic> map) {
    return Materia(
      id: map['id'],
      nombre: map['nombre'],
      colorHex: map['colorHex'],
    );
  }
}
