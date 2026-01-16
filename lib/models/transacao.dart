class Transacao {
  final int? id;
  final String tipo; // 'receita' | 'despesa'
  final double valor;
  final DateTime data;
  final int categoriaId;
  final String? descricao;
  final String? formaPagamento;
  final String? observacoes;
  final DateTime dataCriacao;

  const Transacao({
    this.id,
    required this.tipo,
    required this.valor,
    required this.data,
    required this.categoriaId,
    this.descricao,
    this.formaPagamento,
    this.observacoes,
    required this.dataCriacao,
  });

  bool get isReceita => tipo == 'receita';
  bool get isDespesa => tipo == 'despesa';

  Transacao copyWith({
    int? id,
    String? tipo,
    double? valor,
    DateTime? data,
    int? categoriaId,
    String? descricao,
    String? formaPagamento,
    String? observacoes,
    DateTime? dataCriacao,
  }) {
    return Transacao(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      categoriaId: categoriaId ?? this.categoriaId,
      descricao: descricao ?? this.descricao,
      formaPagamento: formaPagamento ?? this.formaPagamento,
      observacoes: observacoes ?? this.observacoes,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'tipo': tipo,
    'valor': valor,
    'data': data.toIso8601String(),
    'categoriaId': categoriaId,
    'descricao': descricao,
    'formaPagamento': formaPagamento,
    'observacoes': observacoes,
    'dataCriacao': dataCriacao.toIso8601String(),
  };

  factory Transacao.fromMap(Map<String, Object?> map) {
    final valorRaw = map['valor'];
    final double valor = switch (valorRaw) {
      num v => v.toDouble(),
      String s => double.tryParse(s) ?? 0.0,
      _ => 0.0,
    };

    final categoriaRaw = map['categoriaId'];
    final int categoriaId = switch (categoriaRaw) {
      int v => v,
      num v => v.toInt(),
      String s => int.tryParse(s) ?? 0,
      _ => 0,
    };

    return Transacao(
      id: map['id'] as int?,
      tipo: (map['tipo'] as String).trim().toLowerCase(),
      valor: valor,
      data: DateTime.parse(map['data'] as String),
      categoriaId: categoriaId,
      descricao: map['descricao'] as String?,
      formaPagamento: map['formaPagamento'] as String?,
      observacoes: map['observacoes'] as String?,
      dataCriacao: DateTime.parse(map['dataCriacao'] as String),
    );
  }

  /// Validação simples (útil pra ViewModel/Form).
  void validar() {
    if (tipo != 'receita' && tipo != 'despesa') {
      throw Exception('Tipo inválido: $tipo');
    }
    if (valor <= 0) {
      throw Exception('Valor deve ser maior que zero.');
    }
    if (categoriaId <= 0) {
      throw Exception('Categoria inválida.');
    }
  }
}
