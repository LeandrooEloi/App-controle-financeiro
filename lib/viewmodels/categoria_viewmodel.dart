import 'package:flutter/foundation.dart';

import '../models/categoria.dart';
import '../repositories/categoria_repositorio.dart';
import 'estado_ui.dart';

class CategoriaViewModel extends ChangeNotifier {
  final CategoriaRepositorio repo;
  CategoriaViewModel(this.repo);

  EstadoUi estado = EstadoUi.carregando;
  String? erro;
  List<Categoria> categorias = [];

  String? _ultimoTipoFiltro;

  Future<void> carregar({String? tipoFiltro}) async {
    _ultimoTipoFiltro = tipoFiltro;

    estado = EstadoUi.carregando;
    erro = null;
    notifyListeners();

    try {
      categorias = await repo.listar(tipoFiltro: tipoFiltro);
      estado = categorias.isEmpty ? EstadoUi.vazio : EstadoUi.conteudo;
    } catch (e) {
      erro = e.toString();
      estado = EstadoUi.erro;
    }

    notifyListeners();
  }

  Future<void> salvar(Categoria c) async {
    final nome = c.nome.trim();
    if (nome.isEmpty) throw Exception('Nome da categoria é obrigatório.');

    // Regra opcional: receita não deve ser fixa (evita confusão com orçamento)
    final Categoria ajustada =
    (c.tipoPermitido == 'receita' && c.ehFixa) ? c.copyWith(ehFixa: false) : c;

    if (ajustada.id == null) {
      await repo.criar(ajustada);
    } else {
      await repo.editar(ajustada);
    }

    await carregar(tipoFiltro: _ultimoTipoFiltro);
  }

  Future<void> remover(int id) async {
    await repo.deletar(id);
    await carregar(tipoFiltro: _ultimoTipoFiltro);
  }
}
