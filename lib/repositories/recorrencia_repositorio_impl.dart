import '../data/dao/recorrencia_dao.dart';
import '../models/recorrencia.dart';
import '../services/recorrencia_servico.dart';
import 'recorrencia_repositorio.dart';

class RecorrenciaRepositorioImpl implements RecorrenciaRepositorio {
  final RecorrenciaDao dao;
  final RecorrenciaServico servico;

  RecorrenciaRepositorioImpl(this.dao, this.servico);

  @override
  Future<void> criar(Recorrencia r) async => dao.inserir(r);

  @override
  Future<void> atualizar(Recorrencia r) async => dao.atualizar(r);

  @override
  Future<void> deletar(int id) async => dao.deletar(id);

  @override
  Future<List<Recorrencia>> listar({bool? ativas}) => dao.listar(ativas: ativas);

  @override
  Future<void> gerarPendentes() => servico.gerarTransacoesPendentes();
}
