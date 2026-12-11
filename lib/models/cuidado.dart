
class Cuidado {
  final String id;
  final String petId;
  String titulo;
  String tipo;
  String descricao;
  DateTime data;
  DateTime? proximaData;

  Cuidado({
    required this.id,
    required this.petId,
    required this.titulo,
    required this.tipo,
    required this.descricao,
    required this.data,
    this.proximaData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'titulo': titulo,
      'tipo': tipo,
      'descricao': descricao,
      'data': data.toIso8601String(),
      'proximaData': proximaData?.toIso8601String(),
    };
  }

  factory Cuidado.fromMap(Map<String, dynamic> map) {
    return Cuidado(
      id: map['id'] as String,
      petId: map['petId'] as String,
      titulo: map['titulo'] as String,
      tipo: map['tipo'] as String,
      descricao: map['descricao'] as String? ?? '',
      data: DateTime.parse(map['data'] as String),
      proximaData: map['proximaData'] != null
          ? DateTime.parse(map['proximaData'] as String)
          : null,
    );
  }
}
