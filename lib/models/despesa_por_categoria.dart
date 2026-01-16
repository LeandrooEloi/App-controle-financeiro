class DespesaPorCategoria {
  final int categoriaId;
  final String categoriaNome;
  final int categoriaCor; // ARGB int
  final double total;

  const DespesaPorCategoria({
    required this.categoriaId,
    required this.categoriaNome,
    required this.categoriaCor,
    required this.total,
  });
}
