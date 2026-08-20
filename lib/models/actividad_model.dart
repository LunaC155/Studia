class Actividad {
  int? id;
  int materiaId;
  String titulo;
  DateTime fechaEntrega;
  bool estaCompletada;

  Actividad({
    this.id,
    required this.materiaId,
    required this.titulo,
    required this.fechaEntrega,
    this.estaCompletada = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'materiaId': materiaId,
      'titulo': titulo,
      'fechaEntrega': fechaEntrega.toIso8601String(),
      'estaCompletada': estaCompletada ? 1 : 0,
    };
  }

  factory Actividad.fromMap(Map<String, dynamic> map) {
    return Actividad(
      id: map['id'],
      materiaId: map['materiaId'],
      titulo: map['titulo'],
      fechaEntrega: DateTime.parse(map['fechaEntrega']),
      estaCompletada: map['estaCompletada'] == 1,
    );
  }
}
