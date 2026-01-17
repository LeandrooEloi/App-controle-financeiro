import '../data/dao/meta_dao.dart';
import '../models/meta.dart';
import 'meta_repositorio.dart';
import 'transacao_repositorio.dart';

class MetaRepositorioImpl implements MetaRepositorio {
  final MetaDao dao;
  final TransacaoRepositorio transacaoRepo;

  MetaRepositorioImpl(this.dao, this.transacaoRepo);

  @override
  Future<void> criar(Meta meta) async {
    meta.validar();
    await dao.inserir(meta);
  }

  @override
  Future<void> editar(Meta meta) async {
    meta.validar();
    if (meta.id == null) throw Exception('Meta sem id.');
    await dao.atualizar(meta);
  }

  @override
  Future<void> deletar(int id) async {
    await dao.deletar(id);
  }

  @override
  Future<Meta?> buscarPorId(int id) async {
    return dao.buscarPorId(id);
  }

  @override
  Future<List<Meta>> listarAtivas() async {
    return dao.listar(somenteAtivas: true);
  }

  @override
  Future<void> marcarConcluida(int id) async {
    await dao.marcarConcluida(id);
  }

  @override
  Future<void> atualizarProgressoAutomatico({required int mes, required int ano}) async {
    // Regra do MVP4: se tipo == 'economia', valor_atual = saldo positivo do mês. [file:67]
    final metas = await dao.listar(somenteAtivas: true);

    // resumoMes deve retornar receitas e despesas (saldo = receitas - despesas)
    final resumo = await transacaoRepo.resumoMes(mes: mes, ano: ano);
    final saldo = (resumo.receitas - resumo.despesas);
    final economiaDoMes = saldo > 0 ? saldo : 0.0;

    for (final m in metas) {
      if (m.tipo == 'economia' && m.id != null) {
        await dao.atualizarValorAtual(m.id!, economiaDoMes);
      }
    }
  }
}
