import '../data/dao/transacao_dao.dart';
import '../models/resumo_mes.dart';
import '../models/transacao.dart';
import 'transacao_repositorio.dart';

class TransacaoRepositorioImpl implements TransacaoRepositorio {
  final TransacaoDao dao;
  TransacaoRepositorioImpl(this.dao);

  @override
  Future<int> criar(Transacao transacao) => dao.inserir(transacao);

  @override
  Future<void> editar(Transacao transacao) async {
    await dao.atualizar(transacao);
  }

  @override
  Future<void> deletar(int id) async {
    await dao.deletar(id);
  }

  @override
  Future<Transacao?> buscarPorId(int id) => dao.buscarPorId(id);

  @override
  Future<List<TransacaoComCategoria>> listarPorMes({
    required int mes,
    required int ano,
    int? categoriaId,
    String? tipo,
  }) {
    return dao.listarPorMes(
      mes: mes,
      ano: ano,
      categoriaId: categoriaId,
      tipo: tipo,
    );
  }

  /// MVP5: exportação por intervalo (data início/fim) [file:76]
  @override
  Future<List<TransacaoComCategoria>> listarPorPeriodo({
    required DateTime inicio,
    required DateTime fim,
    int? categoriaId,
    String? tipo,
  }) {
    return dao.listarPorPeriodo(
      inicio: inicio,
      fim: fim,
      categoriaId: categoriaId,
      tipo: tipo,
    );
  }

  @override
  Future<ResumoMes> resumoMes({required int mes, required int ano}) {
    return dao.resumoMes(mes: mes, ano: ano);
  }
}
