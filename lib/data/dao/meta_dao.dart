import 'package:sqflite/sqflite.dart';

import '../db/banco_local.dart';
import '../db/schema.dart';
import '../../models/meta.dart';

class MetaDao {
  final BancoLocal _banco;
  MetaDao(this._banco);

  Future<int> inserir(Meta m) async {
    final db = await _banco.database;
    return db.insert(
      Schema.tabelaMetas,
      m.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> atualizar(Meta m) async {
    if (m.id == null) throw Exception('Meta sem id para atualizar.');
    final db = await _banco.database;

    return db.update(
      Schema.tabelaMetas,
      m.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [m.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> deletar(int id) async {
    final db = await _banco.database;
    return db.delete(
      Schema.tabelaMetas,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Meta?> buscarPorId(int id) async {
    final db = await _banco.database;
    final rows = await db.query(
      Schema.tabelaMetas,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Meta.fromMap(rows.first);
  }

  Future<List<Meta>> listar({bool somenteAtivas = true}) async {
    final db = await _banco.database;

    final rows = await db.query(
      Schema.tabelaMetas,
      where: somenteAtivas ? 'ativa = 1' : null,
      orderBy: 'data_alvo ASC, id DESC',
    );

    return rows.map(Meta.fromMap).toList();
  }

  Future<int> marcarConcluida(int id) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaMetas,
      {'ativa': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> atualizarValorAtual(int id, double valorAtual) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaMetas,
      {'valor_atual': valorAtual},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Opcional: alternar ativa/inativa (útil pra pausar meta sem excluir).
  Future<int> setAtiva(int id, bool ativa) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaMetas,
      {'ativa': ativa ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
