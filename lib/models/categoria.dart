import '../data/db/schema.dart';

class Categoria {
  final int? id;
  final String nome;
  final int cor; // ARGB int (ex: 0xFFFF5733)
  final String icone; // nome do ícone (string)
  final String tipoPermitido; // 'receita' | 'despesa' | 'ambos'
  final bool ehFixa; // NOVO
  final bool ativa;
  final DateTime dataCriacao;

  Categoria({
    this.id,
    required this.nome,
    required this.cor,
    required this.icone,
    required this.tipoPermitido,
    required this.ehFixa,
    required this.ativa,
    required this.dataCriacao,
  });

  Categoria copyWith({
    int? id,
    String? nome,
    int? cor,
    String? icone,
    String? tipoPermitido,
    bool? ehFixa,
    bool? ativa,
    DateTime? dataCriacao,
  }) {
    return Categoria(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      cor: cor ?? this.cor,
      icone: icone ?? this.icone,
      tipoPermitido: tipoPermitido ?? this.tipoPermitido,
      ehFixa: ehFixa ?? this.ehFixa,
      ativa: ativa ?? this.ativa,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    // Mantém seu formato atual (TEXT) para bater com Schema cor TEXT
    'cor': cor.toString(),
    'icone': icone,
    'tipoPermitido': tipoPermitido,
    Schema.colCategoriaEhFixa: ehFixa ? 1 : 0,
    'ativa': ativa ? 1 : 0,
    'dataCriacao': dataCriacao.toIso8601String(),
  };

  factory Categoria.fromMap(Map<String, Object?> map) {
    final corRaw = map['cor'];
    final int cor = switch (corRaw) {
      int v => v,
      num v => v.toInt(),
      String s => int.tryParse(s) ?? 0xFF9E9E9E,
      _ => 0xFF9E9E9E,
    };

    final ehFixaRaw = map[Schema.colCategoriaEhFixa];
    final bool ehFixa = switch (ehFixaRaw) {
      int v => v == 1,
      num v => v.toInt() == 1,
      String s => (int.tryParse(s) ?? 0) == 1,
      _ => false,
    };

    return Categoria(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      cor: cor,
      icone: map['icone'] as String,
      tipoPermitido: map['tipoPermitido'] as String,
      ehFixa: ehFixa,
      ativa: ((map['ativa'] as num?) ?? 0).toInt() == 1,
      dataCriacao: DateTime.parse(map['dataCriacao'] as String),
    );
  }
}
