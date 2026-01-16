class ResumoMes {
  final double receitas;
  final double despesas;

  const ResumoMes({required this.receitas, required this.despesas});

  double get saldo => receitas - despesas;
}
