class Meta {
  final int? id;
  final String nome;
  final String? descricao;
  final double valorAlvo;
  final double valorAtual;
  final DateTime dataAlvo;
  final String tipo; // 'economia' | 'reducao_gastos'
  final bool ativa;
  final DateTime dataCriacao;

  const Meta({
    this.id,
    required this.nome,
    this.descricao,
    required this.valorAlvo,
    required this.valorAtual,
    required this.dataAlvo,
    required this.tipo,
    required this.ativa,
    required this.dataCriacao,
  });

  double get progresso => valorAlvo <= 0 ? 0 : (valorAtual / valorAlvo).clamp(0, 1);

  Meta copyWith({
    int? id,
    String? nome,
    String? descricao,
    double? valorAlvo,
    double? valorAtual,
    DateTime? dataAlvo,
    String? tipo,
    bool? ativa,
    DateTime? dataCriacao,
  }) {
    return Meta(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      valorAlvo: valorAlvo ?? this.valorAlvo,
      valorAtual: valorAtual ?? this.valorAtual,
      dataAlvo: dataAlvo ?? this.dataAlvo,
      tipo: tipo ?? this.tipo,
      ativa: ativa ?? this.ativa,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }

  void validar() {
    if (nome.trim().isEmpty) throw Exception('Informe um nome.');
    if (valorAlvo <= 0) throw Exception('Valor-alvo deve ser maior que zero.');
    if (tipo != 'economia' && tipo != 'reducao_gastos') {
      throw Exception('Tipo inválido.');
    }
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'valor_alvo': valorAlvo,
    'valor_atual': valorAtual,
    'data_alvo': dataAlvo.toIso8601String(),
    'tipo': tipo,
    'ativa': ativa ? 1 : 0,
    'data_criacao': dataCriacao.toIso8601String(),
  };

  factory Meta.fromMap(Map<String, Object?> map) {
    return Meta(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      descricao: map['descricao'] as String?,
      valorAlvo: (map['valor_alvo'] as num).toDouble(),
      valorAtual: (map['valor_atual'] as num).toDouble(),
      dataAlvo: DateTime.parse(map['data_alvo'] as String),
      tipo: map['tipo'] as String,
      ativa: (map['ativa'] as int) == 1,
      dataCriacao: DateTime.parse(map['data_criacao'] as String),
    );
  }
}
