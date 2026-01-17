import '../models/resumo_mes.dart';
import '../models/transacao.dart';

abstract class TransacaoRepositorio {
  Future<int> criar(Transacao transacao);
  Future<void> editar(Transacao transacao);
  Future<void> deletar(int id);
  Future<Transacao?> buscarPorId(int id);

  Future<List<TransacaoComCategoria>> listarPorMes({
    required int mes,
    required int ano,
    int? categoriaId,
    String? tipo,
  });

  // MVP5: intervalo de datas (inclusivo)
  Future<List<TransacaoComCategoria>> listarPorPeriodo({
    required DateTime inicio,
    required DateTime fim,
    int? categoriaId,
    String? tipo,
  });

  Future<ResumoMes> resumoMes({required int mes, required int ano});
}
