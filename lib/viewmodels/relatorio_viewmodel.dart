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
  List<PontoSaldoDiario> linhaSaldo = [];

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      final porCatFuture = (tipoCategoria == 'despesa')
          ? repo.despesasPorCategoria(mes: mes, ano: ano)
          : repo.receitasPorCategoria(mes: mes, ano: ano);

      final results = await Future.wait([
        porCatFuture,
        repo.saldoDiarioAcumulado(mes: mes, ano: ano),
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

  void setMesAno(int novoMes, int novoAno) {
    mes = novoMes;
    ano = novoAno;
    carregar();
  }

  void setTipoCategoria(String novoTipo) {
    if (novoTipo == tipoCategoria) return;
    tipoCategoria = novoTipo;
    carregar();
  }

  String get tituloPorCategoria =>
      tipoCategoria == 'despesa' ? 'Despesas por categoria' : 'Receitas por categoria';
}
