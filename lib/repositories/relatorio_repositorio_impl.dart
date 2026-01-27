import '../data/dao/relatorio_dao.dart';
import '../models/despesa_por_categoria.dart';
import '../models/ponto_saldo_diario.dart';
import 'relatorio_repositorio.dart';

class RelatorioRepositorioImpl implements RelatorioRepositorio {
  final RelatorioDao dao;
  RelatorioRepositorioImpl(this.dao);

  @override
  Future<List<DespesaPorCategoria>> despesasPorCategoria({
    required int mes,
    required int ano,
  }) {
    return dao.porCategoria(mes: mes, ano: ano, tipo: 'despesa');
  }

  @override
  Future<List<DespesaPorCategoria>> receitasPorCategoria({
    required int mes,
    required int ano,
  }) {
    return dao.porCategoria(mes: mes, ano: ano, tipo: 'receita');
  }

  @override
  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  }) {
    // Mantém o método original (saldo = receitas - despesas), útil para gráfico de saldo.
    return dao.saldoDiarioAcumulado(mes: mes, ano: ano);
  }

  // ---------------- NOVOS (para corrigir o gráfico Linha) ----------------
  //
  // Para o gráfico de LINHA alternar entre "Despesas" e "Receitas",
  // o ViewModel precisa chamar um método que busque a série do tipo selecionado,
  // não o saldo (que é sempre receitas - despesas). [file:2]

  /// Série diária ACUMULADA por tipo (despesa/receita).
  /// Ideal para um gráfico "tendência no mês" como no seu layout. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipoAcumulada({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  }) {
    return dao.serieDiariaPorTipoAcumulada(mes: mes, ano: ano, tipo: tipo);
  }

  /// Série diária NÃO acumulada (valor do dia), opcional. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipo({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  }) {
    return dao.serieDiariaPorTipo(mes: mes, ano: ano, tipo: tipo);
  }

  /// Atalhos (facilitam no ViewModel e evitam string solta).
  Future<List<PontoSaldoDiario>> despesasDiariasAcumuladas({
    required int mes,
    required int ano,
  }) {
    return dao.serieDiariaPorTipoAcumulada(mes: mes, ano: ano, tipo: 'despesa');
  }

  Future<List<PontoSaldoDiario>> receitasDiariasAcumuladas({
    required int mes,
    required int ano,
  }) {
    return dao.serieDiariaPorTipoAcumulada(mes: mes, ano: ano, tipo: 'receita');
  }
}
