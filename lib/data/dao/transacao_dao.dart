import 'package:sqflite/sqflite.dart';

import '../db/banco_local.dart';
import '../db/schema.dart';
import '../../models/resumo_mes.dart';
import '../../models/transacao.dart';

class TransacaoComCategoria {
  final Transacao transacao;
  final String nomeCategoria;
  final String iconeCategoria;
  final int corCategoria;

  TransacaoComCategoria({
    required this.transacao,
    required this.nomeCategoria,
    required this.iconeCategoria,
    required this.corCategoria,
  });
}

class TransacaoDao {
  final BancoLocal _banco;
  TransacaoDao(this._banco);

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  int _parseCor(Object? raw) {
    // No seu schema "cor" é TEXT e você salva cor.toString().
    // Mesmo assim, esse parse aguenta int/num/hex caso mude depois.
    if (raw == null) return 0xFF9E9E9E;

    if (raw is int) return raw;
    if (raw is num) return raw.toInt();

    final s = raw.toString().trim();
    if (s.isEmpty) return 0xFF9E9E9E;

    // tenta "123456"
    final n = int.tryParse(s);
    if (n != null) return n;

    // tenta "0xff4caf50" / "ff4caf50"
    final hex = s.toLowerCase().replaceFirst('0x', '');
    final hexNum = int.tryParse(hex, radix: 16);
    if (hexNum != null) {
      // se vier sem alpha (6 bytes), adiciona FF
      if (hex.length <= 6) return 0xFF000000 | hexNum;
      return hexNum;
    }

    return 0xFF9E9E9E;
  }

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
  ///
  /// Importante: usa JOIN com categorias para não somar transações
  /// de categorias deletadas (quando FK/cascade não estava ativo).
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
    if (tipo != null && tipo.trim().isNotEmpty) {
      where.add('t.tipo = ?');
      args.add(tipo.trim());
    }

    final rows = await db.rawQuery('''
SELECT 
  t.*,
  c.nome AS nomeCategoria,
  c.icone AS iconeCategoria,
  c.cor AS corCategoria
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE ${where.join(' AND ')}
ORDER BY t.data DESC, t.id DESC
''', args);

    return rows.map((m) {
      final transacao = Transacao.fromMap(m);
      return TransacaoComCategoria(
        transacao: transacao,
        nomeCategoria: (m['nomeCategoria'] as String),
        iconeCategoria: (m['iconeCategoria'] as String),
        corCategoria: _parseCor(m['corCategoria']),
      );
    }).toList();
  }
}
