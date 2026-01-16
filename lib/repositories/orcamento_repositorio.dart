import '../models/orcamento.dart';
import '../models/orcamento_com_gasto.dart';

abstract class OrcamentoRepositorio {
  Future<int> upsert({
    required int categoriaId,
    required int mes,
    required int ano,
    required double valorLimite,
  });

  Future<int> deletarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  });

  Future<Orcamento?> buscarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  });

  Future<List<OrcamentoComGasto>> listarComGasto({
    required int mes,
    required int ano,
  });
}
