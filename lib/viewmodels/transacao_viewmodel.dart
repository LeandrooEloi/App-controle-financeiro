import 'package:flutter/foundation.dart';

import '../data/dao/transacao_dao.dart';
import '../models/transacao.dart';
import '../repositories/transacao_repositorio.dart';
import 'estado_ui.dart';
import 'home_viewmodel.dart';

class TransacaoViewModel extends ChangeNotifier {
  final TransacaoRepositorio repo;

  // NÃO pode ser final quando você usa ProxyProvider e quer reaproveitar "previous".
  HomeViewModel homeVm;

  TransacaoViewModel(this.repo, this.homeVm);

  void atualizarHomeVm(HomeViewModel novo) {
    homeVm = novo;
  }

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  int mes = DateTime.now().month;
  int ano = DateTime.now().year;

  int? filtroCategoriaId;
  String? filtroTipo; // 'receita' | 'despesa' | null

  List<TransacaoComCategoria> itens = [];

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      itens = await repo.listarPorMes(
        mes: mes,
        ano: ano,
        categoriaId: filtroCategoriaId,
        tipo: filtroTipo,
      );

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

  Future<void> setFiltroCategoria(int? categoriaId) async {
    filtroCategoriaId = categoriaId;
    await carregar();
  }

  Future<void> setFiltroTipo(String? tipo) async {
    final t = tipo?.trim().toLowerCase();

    if (t == null || t.isEmpty || t == 'todos') {
      filtroTipo = null;
    } else if (t == 'receita' || t == 'despesa') {
      filtroTipo = t;
    } else {
      filtroTipo = null;
    }

    await carregar();
  }

  Future<void> limparFiltros() async {
    filtroCategoriaId = null;
    filtroTipo = null;
    await carregar();
  }

  Future<void> salvar(Transacao t) async {
    t.validar();

    if (t.id == null) {
      await repo.criar(t);
    } else {
      await repo.editar(t);
    }

    await carregar();
    await homeVm.refresh();
  }

  Future<void> remover(int id) async {
    await repo.deletar(id);
    await carregar();
    await homeVm.refresh();
  }

  String get periodoLabel => '${mes.toString().padLeft(2, '0')}/$ano';
  String get periodoKey => _mesAno(mes, ano);
}
