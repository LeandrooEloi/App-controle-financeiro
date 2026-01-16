class Orcamento {
  final int? id;
  final int categoriaId;
  final String mesAno; // formato: 'YYYY-MM'
  final double valorLimite;
  final DateTime dataCriacao;

  const Orcamento({
    required this.id,
    required this.categoriaId,
    required this.mesAno,
    required this.valorLimite,
    required this.dataCriacao,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'categoriaId': categoriaId,
      'mesano': mesAno,
      'valorlimite': valorLimite,
      'datacriacao': dataCriacao.toIso8601String(),
    };
  }

  factory Orcamento.fromMap(Map<String, Object?> map) {
    return Orcamento(
      id: map['id'] as int?,
      categoriaId: map['categoriaId'] as int,
      mesAno: map['mesano'] as String,
      valorLimite: (map['valorlimite'] as num).toDouble(),
      dataCriacao: DateTime.parse(map['datacriacao'] as String),
    );
  }

  Orcamento copyWith({
    int? id,
    int? categoriaId,
    String? mesAno,
    double? valorLimite,
    DateTime? dataCriacao,
  }) {
    return Orcamento(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      mesAno: mesAno ?? this.mesAno,
      valorLimite: valorLimite ?? this.valorLimite,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }
}
