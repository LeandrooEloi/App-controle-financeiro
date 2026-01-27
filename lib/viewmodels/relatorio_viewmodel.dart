import 'package:flutter/foundation.dart';

import '../models/despesa_por_categoria.dart';
import '../models/ponto_saldo_diario.dart';
import '../repositories/relatorio_repositorio.dart';
import 'estado_ui.dart';

class RelatorioViewModel extends ChangeNotifier {
  final RelatorioRepositorio repo;
  RelatorioViewModel(this.repo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  int mes = DateTime.now().month;
  int ano = DateTime.now().year;

  String tipoCategoria = 'despesa'; // 'despesa' | 'receita'

  List<DespesaPorCategoria> porCategoria = [];
  List<PontoSaldoDiario> linhaSaldo = []; // agora é "linha do tipo selecionado" (acumulada)

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      final porCatFuture = (tipoCategoria == 'despesa')
          ? repo.despesasPorCategoria(mes: mes, ano: ano)
          : repo.receitasPorCategoria(mes: mes, ano: ano);

      // CORREÇÃO: a linha precisa depender do tipo selecionado.
      // saldoDiarioAcumulado é (receitas - despesas), então ficava igual em ambos os modos. [file:2]
      final linhaFuture = repo.serieDiariaPorTipoAcumulada(
        mes: mes,
        ano: ano,
        tipo: tipoCategoria, // 'despesa' | 'receita'
      );

      final results = await Future.wait([
        porCatFuture,
        linhaFuture,
      ]);

      porCategoria = results[0] as List<DespesaPorCategoria>;
      linhaSaldo = results[1] as List<PontoSaldoDiario>;

      final semDados = porCategoria.isEmpty && linhaSaldo.isEmpty;
      estado = semDados ? EstadoUi.vazio : EstadoUi.conteudo;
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

  Future<void> setTipoCategoria(String novoTipo) async {
    final t = novoTipo.trim().toLowerCase();
    if (t != 'despesa' && t != 'receita') return;
    if (t == tipoCategoria) return;

    tipoCategoria = t;
    await carregar();
  }

  String get tituloPorCategoria =>
      tipoCategoria == 'despesa' ? 'Despesas por categoria' : 'Receitas por categoria';

  // Opcional: se você quiser mudar também o título da aba Linha (fica mais coerente no UI)
  String get tituloLinha =>
      tipoCategoria == 'despesa' ? 'Despesas no mês' : 'Receitas no mês';

  // Opcional: total atual exibido no card da linha
  double get totalLinhaAtual => linhaSaldo.isEmpty ? 0.0 : linhaSaldo.last.saldoAcumulado;
}
