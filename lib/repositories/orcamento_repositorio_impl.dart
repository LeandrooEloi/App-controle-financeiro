import '../data/dao/orcamento_dao.dart';
import '../models/orcamento.dart';
import '../models/orcamento_com_gasto.dart';
import 'orcamento_repositorio.dart';

class OrcamentoRepositorioImpl implements OrcamentoRepositorio {
  final OrcamentoDao _dao;
  OrcamentoRepositorioImpl(this._dao);

  @override
  Future<int> upsert({
    required int categoriaId,
    required int mes,
    required int ano,
    required double valorLimite,
  }) {
    return _dao.upsert(
      categoriaId: categoriaId,
      mes: mes,
      ano: ano,
      valorLimite: valorLimite,
    );
  }

  @override
  Future<int> deletarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  }) {
    return _dao.deletarPorCategoriaEMes(
      categoriaId: categoriaId,
      mes: mes,
      ano: ano,
    );
  }

  @override
  Future<Orcamento?> buscarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  }) {
    return _dao.buscarPorCategoriaEMes(
      categoriaId: categoriaId,
      mes: mes,
      ano: ano,
    );
  }

  @override
  Future<List<OrcamentoComGasto>> listarComGasto({
    required int mes,
    required int ano,
  }) {
    return _dao.listarComGasto(mes: mes, ano: ano);
  }
}
