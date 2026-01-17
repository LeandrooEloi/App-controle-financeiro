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

  /// Importante: chaves aqui devem bater com as colunas do SQLite. [file:57]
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
    final tipo = (map['tipo'] as String?)?.trim().toLowerCase() ?? '';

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

    final dataStr = (map['data'] as String?) ?? DateTime.now().toIso8601String();
    final dataCriacaoStr =
        (map['dataCriacao'] as String?) ?? DateTime.now().toIso8601String();

    // Aceita camelCase e snake_case na leitura. [file:57][file:76]
    final formaPagamento = (map['formaPagamento'] as String?) ??
        (map['forma_pagamento'] as String?);

    return Transacao(
      id: map['id'] as int?,
      tipo: tipo,
      valor: valor,
      data: DateTime.parse(dataStr),
      categoriaId: categoriaId,
      descricao: map['descricao'] as String?,
      formaPagamento: formaPagamento,
      observacoes: map['observacoes'] as String?,
      dataCriacao: DateTime.parse(dataCriacaoStr),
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

/// View-model de leitura (JOIN com categoria) para lista/relatórios/exportação.
/// É o tipo que seu repositório já usa: List<TransacaoComCategoria>. [file:76]
class TransacaoComCategoria extends Transacao {
  final String? nomeCategoria;
  final String? iconeCategoria;
  final int? corCategoria; // ARGB (como no model Categoria). [file:57]

  const TransacaoComCategoria({
    super.id,
    required super.tipo,
    required super.valor,
    required super.data,
    required super.categoriaId,
    super.descricao,
    super.formaPagamento,
    super.observacoes,
    required super.dataCriacao,
    this.nomeCategoria,
    this.iconeCategoria,
    this.corCategoria,
  });

  TransacaoComCategoria copyWith({
    int? id,
    String? tipo,
    double? valor,
    DateTime? data,
    int? categoriaId,
    String? descricao,
    String? formaPagamento,
    String? observacoes,
    DateTime? dataCriacao,
    String? nomeCategoria,
    String? iconeCategoria,
    int? corCategoria,
  }) {
    return TransacaoComCategoria(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      categoriaId: categoriaId ?? this.categoriaId,
      descricao: descricao ?? this.descricao,
      formaPagamento: formaPagamento ?? this.formaPagamento,
      observacoes: observacoes ?? this.observacoes,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      nomeCategoria: nomeCategoria ?? this.nomeCategoria,
      iconeCategoria: iconeCategoria ?? this.iconeCategoria,
      corCategoria: corCategoria ?? this.corCategoria,
    );
  }

  /// Espera um map vindo de:
  /// SELECT t.*, c.nome as categoria_nome, c.icone as categoria_icone, c.cor as categoria_cor ...
  factory TransacaoComCategoria.fromMap(Map<String, Object?> map) {
    final base = Transacao.fromMap(map);

    // Alguns drivers retornam alias em maiúsculo/minúsculo; manter simples.
    final nomeCat = (map['categoria_nome'] as String?) ?? (map['nome_categoria'] as String?);
    final iconeCat = (map['categoria_icone'] as String?) ?? (map['icone_categoria'] as String?);

    final corRaw = map['categoria_cor'] ?? map['cor_categoria'];
    final int? corCategoria = switch (corRaw) {
      int v => v,
      num v => v.toInt(),
      String s => int.tryParse(s),
      _ => null,
    };

    return TransacaoComCategoria(
      id: base.id,
      tipo: base.tipo,
      valor: base.valor,
      data: base.data,
      categoriaId: base.categoriaId,
      descricao: base.descricao,
      formaPagamento: base.formaPagamento,
      observacoes: base.observacoes,
      dataCriacao: base.dataCriacao,
      nomeCategoria: nomeCat,
      iconeCategoria: iconeCat,
      corCategoria: corCategoria,
    );
  }

  /// Se precisar salvar essa entidade, normalmente salva como Transacao (sem campos da categoria).
  Transacao toTransacao() => Transacao(
    id: id,
    tipo: tipo,
    valor: valor,
    data: data,
    categoriaId: categoriaId,
    descricao: descricao,
    formaPagamento: formaPagamento,
    observacoes: observacoes,
    dataCriacao: dataCriacao,
  );
}
