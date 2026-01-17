import '../models/meta.dart';

abstract class MetaRepositorio {
  Future<void> criar(Meta meta);
  Future<void> editar(Meta meta);
  Future<void> deletar(int id);
  Future<Meta?> buscarPorId(int id);
  Future<List<Meta>> listarAtivas();
  Future<void> marcarConcluida(int id);

  /// MVP4: se tipo = 'economia', pode atualizar valor_atual automaticamente.
  Future<void> atualizarProgressoAutomatico({required int mes, required int ano});
}
