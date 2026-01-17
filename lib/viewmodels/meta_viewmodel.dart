import 'package:flutter/foundation.dart';

import '../models/meta.dart';
import '../repositories/meta_repositorio.dart';
import 'estado_ui.dart';

class MetaViewModel extends ChangeNotifier {
  final MetaRepositorio repo;
  MetaViewModel(this.repo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;

  List<Meta> metas = [];

  int mes = DateTime.now().month;
  int ano = DateTime.now().year;

  Future<void> carregar() async {
    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      await repo.atualizarProgressoAutomatico(mes: mes, ano: ano);
      metas = await repo.listarAtivas();

      estado = metas.isEmpty ? EstadoUi.vazio : EstadoUi.conteudo;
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

  Future<void> salvar(Meta m) async {
    m.validar();

    try {
      if (m.id == null) {
        await repo.criar(m);
      } else {
        await repo.editar(m);
      }
      await carregar();
    } catch (e) {
      // mantém estado atual, mas expõe erro para UI
      erro = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> remover(int id) async {
    try {
      await repo.deletar(id);
      await carregar();
    } catch (e) {
      erro = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> concluir(int id) async {
    try {
      await repo.marcarConcluida(id);
      await carregar();
    } catch (e) {
      erro = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
