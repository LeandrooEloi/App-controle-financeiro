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

  /// Saldo acumulado do mês por dia (receitas - despesas).
  /// Útil para gráfico de "saldo". [file:2]
  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  });

  /// NOVO: série diária acumulada por tipo ('despesa' | 'receita').
  /// Use este método para a aba "Linha" mudar conforme o segmented. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipoAcumulada({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  });

  /// Opcional: série diária NÃO acumulada (valor do dia) por tipo. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipo({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  });
}
