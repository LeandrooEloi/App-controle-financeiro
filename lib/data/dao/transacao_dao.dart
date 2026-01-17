import 'package:sqflite/sqflite.dart';

import '../db/banco_local.dart';
import '../db/schema.dart';
import '../../models/resumo_mes.dart';
import '../../models/transacao.dart';

class TransacaoDao {
  final BancoLocal _banco;
  TransacaoDao(this._banco);

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  Future<int> inserir(Transacao t) async {
    final db = await _banco.database;
    return db.insert(
      Schema.tabelaTransacoes,
      t.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> atualizar(Transacao t) async {
    final db = await _banco.database;
    return db.update(
      Schema.tabelaTransacoes,
      t.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> deletar(int id) async {
    final db = await _banco.database;
    return db.delete(
      Schema.tabelaTransacoes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Transacao?> buscarPorId(int id) async {
    final db = await _banco.database;
    final rows = await db.query(
      Schema.tabelaTransacoes,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Transacao.fromMap(rows.first);
  }

  /// Resumo do mês (receitas e despesas).
  /// Usa JOIN com categorias para evitar lixo antigo caso já tenha existido sem FK. [file:57]
  Future<ResumoMes> resumoMes({required int mes, required int ano}) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  COALESCE(SUM(CASE WHEN t.tipo = 'receita' THEN t.valor ELSE 0 END), 0) AS receitas,
  COALESCE(SUM(CASE WHEN t.tipo = 'despesa' THEN t.valor ELSE 0 END), 0) AS despesas
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE c.ativa = 1
  AND strftime('%Y-%m', t.data) = ?
''', [mesAno]);

    final r = rows.first;
    return ResumoMes(
      receitas: ((r['receitas'] as num?) ?? 0).toDouble(),
      despesas: ((r['despesas'] as num?) ?? 0).toDouble(),
    );
  }

  Future<List<TransacaoComCategoria>> listarPorMes({
    required int mes,
    required int ano,
    int? categoriaId,
    String? tipo,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final where = <String>["strftime('%Y-%m', t.data) = ?"];
    final args = <Object?>[mesAno];

    if (categoriaId != null) {
      where.add('t.categoriaId = ?');
      args.add(categoriaId);
    }

    final tipoNorm = tipo?.trim().toLowerCase();
    if (tipoNorm != null && tipoNorm.isNotEmpty) {
      where.add('t.tipo = ?');
      args.add(tipoNorm);
    }

    final rows = await db.rawQuery('''
SELECT 
  t.*,
  c.nome AS categoria_nome,
  c.icone AS categoria_icone,
  c.cor AS categoria_cor
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE ${where.join(' AND ')}
ORDER BY t.data DESC, t.id DESC
''', args);

    return rows.map((m) => TransacaoComCategoria.fromMap(m)).toList();
  }

  /// MVP5: intervalo de datas (inclusive)
  Future<List<TransacaoComCategoria>> listarPorPeriodo({
    required DateTime inicio,
    required DateTime fim,
    int? categoriaId,
    String? tipo,
  }) async {
    final db = await _banco.database;

    final where = <String>[
      't.data >= ?',
      't.data <= ?',
    ];
    final args = <Object?>[
      inicio.toIso8601String(),
      fim.toIso8601String(),
    ];

    if (categoriaId != null) {
      where.add('t.categoriaId = ?');
      args.add(categoriaId);
    }

    final tipoNorm = tipo?.trim().toLowerCase();
    if (tipoNorm != null && tipoNorm.isNotEmpty) {
      where.add('t.tipo = ?');
      args.add(tipoNorm);
    }

    final rows = await db.rawQuery('''
SELECT 
  t.*,
  c.nome AS categoria_nome,
  c.icone AS categoria_icone,
  c.cor AS categoria_cor
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE ${where.join(' AND ')}
ORDER BY t.data DESC, t.id DESC
''', args);

    return rows.map((m) => TransacaoComCategoria.fromMap(m)).toList();
  }
}
