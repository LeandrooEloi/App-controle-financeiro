class Recorrencia {
  final int? id;
  final int categoriaId;
  final String tipo; // 'receita' | 'despesa'
  final double valor;
  final String? descricao;

  final String regra; // 'mensal'|'semanal'|'quinzenal'|'personalizado'
  final int? diasIntervalo; // regra=personalizado

  final DateTime proximaExecucao;
  final bool ativa;

  final DateTime dataInicio;
  final DateTime? dataFim;

  final DateTime dataCriacao;

  Recorrencia({
    this.id,
    required this.categoriaId,
    required this.tipo,
    required this.valor,
    this.descricao,
    required this.regra,
    this.diasIntervalo,
    required this.proximaExecucao,
    required this.ativa,
    required this.dataInicio,
    this.dataFim,
    required this.dataCriacao,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'categoriaId': categoriaId,
    'tipo': tipo,
    'valor': valor,
    'descricao': descricao,
    'regra': regra,
    'diasintervalo': diasIntervalo,
    'proximaexecucao': proximaExecucao.toIso8601String(),
    'ativa': ativa ? 1 : 0,
    'datainicio': dataInicio.toIso8601String(),
    'datafim': dataFim?.toIso8601String(),
    'datacriacao': dataCriacao.toIso8601String(),
  };

  static Recorrencia fromMap(Map<String, dynamic> m) => Recorrencia(
    id: m['id'] as int,
    categoriaId: m['categoriaId'] as int,
    tipo: m['tipo'] as String,
    valor: (m['valor'] as num).toDouble(),
    descricao: m['descricao'] as String?,
    regra: m['regra'] as String,
    diasIntervalo: m['diasintervalo'] as int?,
    proximaExecucao: DateTime.parse(m['proximaexecucao'] as String),
    ativa: (m['ativa'] as int) == 1,
    dataInicio: DateTime.parse(m['datainicio'] as String),
    dataFim: (m['datafim'] as String?) == null ? null : DateTime.parse(m['datafim'] as String),
    dataCriacao: DateTime.parse(m['datacriacao'] as String),
  );

  Recorrencia copyWith({
    int? id,
    int? categoriaId,
    String? tipo,
    double? valor,
    String? descricao,
    String? regra,
    int? diasIntervalo,
    DateTime? proximaExecucao,
    bool? ativa,
    DateTime? dataInicio,
    DateTime? dataFim,
    DateTime? dataCriacao,
  }) {
    return Recorrencia(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      tipo: tipo ?? this.tipo,
      valor: valor ?? this.valor,
      descricao: descricao ?? this.descricao,
      regra: regra ?? this.regra,
      diasIntervalo: diasIntervalo ?? this.diasIntervalo,
      proximaExecucao: proximaExecucao ?? this.proximaExecucao,
      ativa: ativa ?? this.ativa,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }
}
