import 'package:sqflite/sqflite.dart';

import '../../models/recorrencia.dart';
import '../db/banco_local.dart';
import '../db/schema.dart';

class RecorrenciaDao {
  final BancoLocal _banco;
  RecorrenciaDao(this._banco);

  Future<int> inserir(Recorrencia r) async {
    final db = await _banco.database;
    return db.insert(Schema.tabelaRecorrencias, r.toMap());
  }

  Future<int> atualizar(Recorrencia r) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaRecorrencias,
      r.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  Future<int> deletar(int id) async {
    final db = await _banco.database;
    return db.delete(
      Schema.tabelaRecorrencias,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Recorrencia?> buscarPorId(int id) async {
    final db = await _banco.database;
    final rows = await db.query(
      Schema.tabelaRecorrencias,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Recorrencia.fromMap(rows.first);
  }

  Future<List<Recorrencia>> listar({bool? ativas}) async {
    final db = await _banco.database;

    String? where;
    List<Object?>? args;

    if (ativas != null) {
      where = 'ativa = ?';
      args = [ativas ? 1 : 0];
    }

    final rows = await db.query(
      Schema.tabelaRecorrencias,
      where: where,
      whereArgs: args,
      orderBy: 'proximaexecucao ASC',
    );

    return rows.map((m) => Recorrencia.fromMap(m)).toList();
  }

  /// Recorrências vencidas até uma data (fora de transação).
  Future<List<Recorrencia>> vencidasAte(DateTime agora) async {
    final db = await _banco.database;

    final rows = await db.query(
      Schema.tabelaRecorrencias,
      where:
      'ativa = 1 AND proximaexecucao <= ? AND (datafim IS NULL OR datafim >= ?)',
      whereArgs: [agora.toIso8601String(), agora.toIso8601String()],
      orderBy: 'proximaexecucao ASC',
    );

    return rows.map((m) => Recorrencia.fromMap(m)).toList();
  }

  /// Recorrências vencidas até uma data (DENTRO de transação).
  ///
  /// Importante para evitar "database locked": se estiver dentro de
  /// db.transaction(...), use este método (txn.query) e não o vencidasAte()
  /// (que usa db.query). [file:1]
  Future<List<Recorrencia>> vencidasAteNaTransacao(
      Transaction txn,
      DateTime agora,
      ) async {
    final rows = await txn.query(
      Schema.tabelaRecorrencias,
      where:
      'ativa = 1 AND proximaexecucao <= ? AND (datafim IS NULL OR datafim >= ?)',
      whereArgs: [agora.toIso8601String(), agora.toIso8601String()],
      orderBy: 'proximaexecucao ASC',
    );

    return rows.map((m) => Recorrencia.fromMap(m)).toList();
  }

  /// Atualiza proximaexecucao (e qualquer outro campo) usando a mesma transação.
  Future<void> atualizarNaTransacao(Transaction txn, Recorrencia r) async {
    await txn.update(
      Schema.tabelaRecorrencias,
      r.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  /// Deleta usando a mesma transação (opcional, mas útil em rotinas ACID).
  Future<void> deletarNaTransacao(Transaction txn, int id) async {
    await txn.delete(
      Schema.tabelaRecorrencias,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
