
class Pet {
  final String id;
  String nome;
  String especie;
  String raca;
  DateTime nascimento;
  double peso;

  Pet({
    required this.id,
    required this.nome,
    required this.especie,
    required this.raca,
    required this.nascimento,
    required this.peso,
  });

  // maneira de converter o objeto em Map para salvar como JSON 
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'especie': especie,
      'raca': raca,
      'nascimento': nascimento.toIso8601String(),
      'peso': peso,
    };
  }

  // reconstroi objeto a partir dos dados salvos 
  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'] as String,
      nome: map['nome'] as String,
      especie: map['especie'] as String,
      raca: map['raca'] as String? ?? '',
      nascimento: DateTime.parse(map['nascimento'] as String),
      peso: (map['peso'] as num).toDouble(),
    );
  }
}
