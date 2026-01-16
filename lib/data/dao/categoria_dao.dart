import 'package:sqflite/sqflite.dart';

import '../db/banco_local.dart';
import '../db/schema.dart';
import '../../models/categoria.dart';

class CategoriaDao {
  final BancoLocal _banco;
  CategoriaDao(this._banco);

  Future<int> inserir(Categoria c) async {
    final db = await _banco.database;
    return db.insert(
      Schema.tabelaCategorias,
      c.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> atualizar(Categoria c) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaCategorias,
      c.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<int> deletar(int id) async {
    final db = await _banco.database;
    return db.delete(
      Schema.tabelaCategorias,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Categoria>> listar({String? tipoFiltro}) async {
    final db = await _banco.database;

    String? where;
    List<Object?>? args;

    if (tipoFiltro != null) {
      // retorna tipo exato ou "ambos"
      where = '(tipoPermitido = ? OR tipoPermitido = ?)';
      args = [tipoFiltro, 'ambos'];
    }

    final rows = await db.query(
      Schema.tabelaCategorias,
      where: where,
      whereArgs: args,
      orderBy: 'nome COLLATE NOCASE ASC',
    );

    return rows.map(Categoria.fromMap).toList();
  }

  Future<Categoria?> buscarPorId(int id) async {
    final db = await _banco.database;

    final rows = await db.query(
      Schema.tabelaCategorias,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Categoria.fromMap(rows.first);
  }
}
