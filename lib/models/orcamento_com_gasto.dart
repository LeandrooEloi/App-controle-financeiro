class OrcamentoComGasto {
  final int categoriaId;
  final String categoriaNome;
  final int categoriaCor;

  final double limite; // 0 se não configurado
  final double gasto;  // soma de despesas do mês

  const OrcamentoComGasto({
    required this.categoriaId,
    required this.categoriaNome,
    required this.categoriaCor,
    required this.limite,
    required this.gasto,
  });

  double get percentual {
    if (limite <= 0) return 0;
    return (gasto / limite) * 100.0;
  }
}
