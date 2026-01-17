class TransacaoExportacaoLinha {
  final DateTime data;
  final String descricao;
  final String categoria;
  final String tipo; // 'receita' | 'despesa'
  final double valor;

  TransacaoExportacaoLinha({
    required this.data,
    required this.descricao,
    required this.categoria,
    required this.tipo,
    required this.valor,
  });
}
