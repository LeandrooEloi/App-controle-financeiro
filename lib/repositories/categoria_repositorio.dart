import '../models/categoria.dart';

abstract class CategoriaRepositorio {
  Future<int> criar(Categoria categoria);
  Future<void> editar(Categoria categoria);
  Future<void> deletar(int id);
  Future<List<Categoria>> listar({String? tipoFiltro});
  Future<Categoria?> buscarPorId(int id);
}
