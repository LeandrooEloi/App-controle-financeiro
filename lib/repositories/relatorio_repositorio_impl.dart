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
  }) =>
      dao.porCategoria(mes: mes, ano: ano, tipo: 'despesa');

  @override
  Future<List<DespesaPorCategoria>> receitasPorCategoria({
    required int mes,
    required int ano,
  }) =>
      dao.porCategoria(mes: mes, ano: ano, tipo: 'receita');

  @override
  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  }) =>
      dao.saldoDiarioAcumulado(mes: mes, ano: ano);
}
