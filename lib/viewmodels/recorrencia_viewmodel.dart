import 'package:flutter/foundation.dart';

import '../models/recorrencia.dart';
import '../repositories/recorrencia_repositorio.dart';
import 'estado_ui.dart';

class RecorrenciaViewModel extends ChangeNotifier {
  final RecorrenciaRepositorio repo;
  RecorrenciaViewModel(this.repo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  List<Recorrencia> recorrencias = [];
  bool filtroAtivas = true;

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      recorrencias = await repo.listar(ativas: filtroAtivas);
      estado = recorrencias.isEmpty ? EstadoUi.vazio : EstadoUi.conteudo;
    } catch (e) {
      erro = e.toString();
      estado = EstadoUi.erro;
    }

    notifyListeners();
  }

  void setFiltroAtivas(bool v) {
    filtroAtivas = v;
    carregar();
  }

  Future<void> salvar(Recorrencia r) async {
    if (r.id == null) {
      await repo.criar(r);
    } else {
      await repo.atualizar(r);
    }
    await carregar();
  }

  Future<void> excluir(int id) async {
    await repo.deletar(id);
    await carregar();
  }

  Future<void> toggleAtiva(Recorrencia r, bool ativa) async {
    await repo.atualizar(r.copyWith(ativa: ativa));
    await carregar();
  }

  Future<void> gerarPendentes() async {
    try {
      await repo.gerarPendentes();
    } catch (e) {
      // opcional: guardar erro, mas não precisa travar a home por causa disso
      // erro = e.toString();
      // notifyListeners();
    }
  }

}
