import '../models/despesa_por_categoria.dart';
import '../models/ponto_saldo_diario.dart';

abstract class RelatorioRepositorio {
  Future<List<DespesaPorCategoria>> despesasPorCategoria({
    required int mes,
    required int ano,
  });

  Future<List<DespesaPorCategoria>> receitasPorCategoria({
    required int mes,
    required int ano,
  });

  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  });
}
