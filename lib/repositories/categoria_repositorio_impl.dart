import '../data/dao/categoria_dao.dart';
import '../models/categoria.dart';
import 'categoria_repositorio.dart';

class CategoriaRepositorioImpl implements CategoriaRepositorio {
  final CategoriaDao dao;
  CategoriaRepositorioImpl(this.dao);

  @override
  Future<int> criar(Categoria categoria) {
    return dao.inserir(categoria);
  }

  @override
  Future<void> editar(Categoria categoria) async {
    await dao.atualizar(categoria);
  }

  @override
  Future<void> deletar(int id) async {
    await dao.deletar(id);
  }

  @override
  Future<List<Categoria>> listar({String? tipoFiltro}) {
    final filtro = _normalizarTipoFiltro(tipoFiltro);
    return dao.listar(tipoFiltro: filtro);
  }

  @override
  Future<Categoria?> buscarPorId(int id) {
    return dao.buscarPorId(id);
  }

  String? _normalizarTipoFiltro(String? tipoFiltro) {
    final t = tipoFiltro?.trim().toLowerCase();
    if (t == null || t.isEmpty) return null;

    // Aceita só os valores previstos no app.
    if (t == 'despesa' || t == 'receita' || t == 'ambos') return t;

    // Se vier algo inesperado, melhor não filtrar do que filtrar errado.
    return null;
  }
}
