class ExportacaoPeriodo {
  final DateTime inicio;
  final DateTime fim;

  ExportacaoPeriodo({required this.inicio, required this.fim});

  void validar() {
    if (fim.isBefore(inicio)) {
      throw ArgumentError('Data final não pode ser anterior à data inicial.');
    }
  }
}
