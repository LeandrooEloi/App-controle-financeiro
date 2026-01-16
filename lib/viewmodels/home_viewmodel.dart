import 'package:flutter/foundation.dart';

import '../models/resumo_mes.dart';
import '../repositories/transacao_repositorio.dart';
import '../repositories/recorrencia_repositorio.dart';
import 'estado_ui.dart';

class HomeViewModel extends ChangeNotifier {
  final TransacaoRepositorio transacaoRepo;
  final RecorrenciaRepositorio recorrenciaRepo;

  HomeViewModel(this.transacaoRepo, this.recorrenciaRepo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  int mes = DateTime.now().month;
  int ano = DateTime.now().year;

  ResumoMes resumo = const ResumoMes(receitas: 0, despesas: 0);

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      // MVP3: ao abrir/retomar, gerar pendentes e depois calcular resumo.
      await recorrenciaRepo.gerarPendentes();

      resumo = await transacaoRepo.resumoMes(mes: mes, ano: ano);

      estado = EstadoUi.conteudo;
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

  /// Atalho opcional pra telas chamarem quando alterarem dados (criar/editar/deletar).
  Future<void> refresh() => carregar();
}
