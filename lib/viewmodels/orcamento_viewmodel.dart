import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/orcamento_com_gasto.dart';
import '../repositories/orcamento_repositorio.dart';
import 'estado_ui.dart';

class OrcamentoViewModel extends ChangeNotifier {
  final OrcamentoRepositorio repo;

  OrcamentoViewModel(this.repo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  int mes = DateTime.now().month;
  int ano = DateTime.now().year;

  List<OrcamentoComGasto> itens = [];

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      itens = await repo.listarComGasto(mes: mes, ano: ano);
      estado = itens.isEmpty ? EstadoUi.vazio : EstadoUi.conteudo;
    } catch (e) {
      erro = e.toString();
      estado = EstadoUi.erro;
    }

    notifyListeners();
  }

  Future<void> setMesAno(int novoMes, int novoAno) async {
    mes = novoMes;
    ano = novoAno;
    await carregar();
  }

  Future<void> definirLimite({
    required int categoriaId,
    required double valorLimite,
  }) async {
    await repo.upsert(
      categoriaId: categoriaId,
      mes: mes,
      ano: ano,
      valorLimite: valorLimite,
    );
    await carregar();
  }

  Future<void> removerLimite({
    required int categoriaId,
  }) async {
    await repo.deletarPorCategoriaEMes(
      categoriaId: categoriaId,
      mes: mes,
      ano: ano,
    );
    await carregar();
  }

  /// Cor do alerta: verde <80%, laranja >=80%, vermelho >=100%. [file:1]
  Color corAlerta(double percentual) {
    if (percentual >= 100) return Colors.red;
    if (percentual >= 80) return Colors.orange;
    return Colors.green;
  }
}
