import '../models/recorrencia.dart';

abstract class RecorrenciaRepositorio {
  Future<void> criar(Recorrencia r);
  Future<void> atualizar(Recorrencia r);
  Future<void> deletar(int id);
  Future<List<Recorrencia>> listar({bool? ativas});
  Future<void> gerarPendentes(); // chama o service
}
