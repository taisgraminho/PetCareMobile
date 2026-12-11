class RegistroPeso {
  final String id;
  final String petId;
  final double peso;
  final DateTime data;

  RegistroPeso({
    required this.id,
    required this.petId,
    required this.peso,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'peso': peso,
      'data': data.toIso8601String(),
    };
  }

  factory RegistroPeso.fromMap(Map<String, dynamic> map) {
    return RegistroPeso(
      id: map['id'] as String,
      petId: map['petId'] as String,
      peso: (map['peso'] as num).toDouble(),
      data: DateTime.parse(map['data'] as String),
    );
  }
}
